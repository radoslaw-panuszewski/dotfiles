#!/bin/bash
set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

info() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

backup_and_link() {
  local src="$1"
  local dest="$2"
  if [ -L "$dest" ]; then
    rm "$dest"
  elif [ -f "$dest" ]; then
    warn "Backing up existing $dest to ${dest}.bak"
    mv "$dest" "${dest}.bak"
  fi
  ln -s "$src" "$dest"
  info "Linked $dest -> $src"
}

# ─────────────────────────────────────────────
# 1. Homebrew
# ─────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  info "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  info "Homebrew already installed"
fi

# ─────────────────────────────────────────────
# 2. Homebrew packages
# ─────────────────────────────────────────────
BREW_PACKAGES=(fzf go colima docker pack google-cloud-sdk opencode)
for pkg in "${BREW_PACKAGES[@]}"; do
  if brew list "$pkg" &>/dev/null; then
    info "$pkg already installed"
  else
    info "Installing $pkg..."
    brew install "$pkg"
  fi
done

# ─────────────────────────────────────────────
# 3. Homebrew casks
# ─────────────────────────────────────────────
BREW_CASKS=(font-meslo-lg-nerd-font jetbrains-toolbox obsidian iterm2 youtube-music spotify)
for cask in "${BREW_CASKS[@]}"; do
  if brew list --cask "$cask" &>/dev/null; then
    info "$cask already installed"
  else
    info "Installing $cask..."
    brew install --cask "$cask"
  fi
done

# ─────────────────────────────────────────────
# 4. SDKMAN
# ─────────────────────────────────────────────
if [ -d "$HOME/.sdkman" ]; then
  info "SDKMAN already installed"
else
  info "Installing SDKMAN..."
  curl -s "https://get.sdkman.io" | bash
fi

# Source SDKMAN so we can use it in subsequent steps
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]] && source "$SDKMAN_DIR/bin/sdkman-init.sh"

# ─────────────────────────────────────────────
# 5. JDK Temurin (all LTS + latest non-LTS)
# ─────────────────────────────────────────────
if command -v sdk &>/dev/null; then
  LTS_MAJORS=(8 11 17 21 25)

  for major in "${LTS_MAJORS[@]}"; do
    "$DOTFILES_DIR/bin/jdk" "$major" || true
  done

  # Install latest non-LTS
  TEMURIN_VERSIONS=$(sdk list java 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+-tem' | sort -t. -k1,1n -k2,2n -k3,3n)
  LATEST_NON_LTS_MAJOR=$(echo "$TEMURIN_VERSIONS" | cut -d. -f1 | sort -un | while read -r major; do
    is_lts=false
    for lts in "${LTS_MAJORS[@]}"; do
      [ "$major" = "$lts" ] && is_lts=true
    done
    $is_lts || echo "$major"
  done | tail -1)

  if [ -n "$LATEST_NON_LTS_MAJOR" ]; then
    "$DOTFILES_DIR/bin/jdk" "$LATEST_NON_LTS_MAJOR" || true
  fi

  # Set latest LTS as default and current
  LATEST_LTS_MAJOR="${LTS_MAJORS[${#LTS_MAJORS[@]}-1]}"
  DEFAULT_JDK=$(echo "$TEMURIN_VERSIONS" | grep "^${LATEST_LTS_MAJOR}\." | tail -1)
  if [ -n "$DEFAULT_JDK" ]; then
    info "Setting JDK $DEFAULT_JDK as default and current..."
    sdk default java "$DEFAULT_JDK" < /dev/null
    sdk use java "$DEFAULT_JDK" < /dev/null
  fi
else
  warn "SDKMAN not available, skipping JDK installation"
fi

# ─────────────────────────────────────────────
# 5. Oh My Zsh
# ─────────────────────────────────────────────
if [ -d "$HOME/.oh-my-zsh" ]; then
  info "Oh My Zsh already installed"
else
  info "Installing Oh My Zsh..."
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

# ─────────────────────────────────────────────
# 6. Powerlevel10k theme
# ─────────────────────────────────────────────
P10K_DIR="$ZSH_CUSTOM/themes/powerlevel10k"
if [ -d "$P10K_DIR" ]; then
  info "Powerlevel10k already installed"
else
  info "Installing Powerlevel10k..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
fi

# ─────────────────────────────────────────────
# 7. Zsh plugins
# ─────────────────────────────────────────────
# fzf-tab
FZF_TAB_DIR="$ZSH_CUSTOM/plugins/fzf-tab"
if [ -d "$FZF_TAB_DIR" ]; then
  info "fzf-tab already installed"
else
  info "Installing fzf-tab..."
  git clone https://github.com/Aloxaf/fzf-tab "$FZF_TAB_DIR"
fi

# zsh-autosuggestions
ZSH_AUTOSUG_DIR="$ZSH_CUSTOM/plugins/zsh-autosuggestions"
if [ -d "$ZSH_AUTOSUG_DIR" ]; then
  info "zsh-autosuggestions already installed"
else
  info "Installing zsh-autosuggestions..."
  git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_AUTOSUG_DIR"
fi

# ─────────────────────────────────────────────
# 8. Git identity
# ─────────────────────────────────────────────
GITCONFIG_LOCAL="$HOME/.gitconfig.local"
if [ -f "$GITCONFIG_LOCAL" ]; then
  info "~/.gitconfig.local already exists, skipping git identity setup"
else
  echo ""
  echo -e "${GREEN}── Git Identity Setup ──${NC}"
  read -rp "  Git user.name: " GIT_NAME
  read -rp "  Git user.email: " GIT_EMAIL
  cat > "$GITCONFIG_LOCAL" <<EOF
[user]
  name = $GIT_NAME
  email = $GIT_EMAIL
EOF
  info "Created ~/.gitconfig.local with your identity"
fi

# ─────────────────────────────────────────────
# 8b. GitHub token (for OpenCode GitHub MCP)
# ─────────────────────────────────────────────
SECRETS_FILE="$HOME/.secrets"
if [ -f "$SECRETS_FILE" ] && grep -q "GITHUB_TOKEN" "$SECRETS_FILE"; then
  info "GITHUB_TOKEN already set in ~/.secrets, skipping"
else
  echo ""
  echo -e "${GREEN}── GitHub Token Setup ──${NC}"
  echo "  A GitHub Personal Access Token is needed for the GitHub MCP server in OpenCode."
  echo "  Create one at: https://github.com/settings/personal-access-tokens/new"
  read -rp "  GitHub PAT (leave empty to skip): " GH_TOKEN
  if [ -n "$GH_TOKEN" ]; then
    echo "export GITHUB_TOKEN=\"$GH_TOKEN\"" >> "$SECRETS_FILE"
    chmod 600 "$SECRETS_FILE"
    info "Saved GITHUB_TOKEN to ~/.secrets"
  else
    warn "Skipped GitHub token — OpenCode GitHub MCP will not work until GITHUB_TOKEN is set in ~/.secrets"
  fi
fi

# ─────────────────────────────────────────────
# 9. Symlink dotfiles
# ─────────────────────────────────────────────
info "Linking dotfiles..."

# Zsh
backup_and_link "$DOTFILES_DIR/zsh/.zshrc"           "$HOME/.zshrc"
backup_and_link "$DOTFILES_DIR/zsh/.zprofile"         "$HOME/.zprofile"
backup_and_link "$DOTFILES_DIR/zsh/.p10k.zsh"         "$HOME/.p10k.zsh"
backup_and_link "$DOTFILES_DIR/zsh/.p10k-intellij.zsh" "$HOME/.p10k-intellij.zsh"

# Git
backup_and_link "$DOTFILES_DIR/git/.gitconfig"        "$HOME/.gitconfig"
backup_and_link "$DOTFILES_DIR/git/.gitignore_global" "$HOME/.gitignore_global"

# ─────────────────────────────────────────────
# 10. ~/bin scripts
# ─────────────────────────────────────────────
info "Linking ~/bin scripts..."
mkdir -p "$HOME/bin"
for script in "$DOTFILES_DIR/bin/"*; do
  script_name="$(basename "$script")"
  backup_and_link "$script" "$HOME/bin/$script_name"
done

# ─────────────────────────────────────────────
# 11. iTerm2 settings
# ─────────────────────────────────────────────
if [ -d "/Applications/iTerm.app" ] || [ -d "$HOME/Applications/iTerm.app" ]; then
  info "Importing iTerm2 settings..."
  defaults import com.googlecode.iterm2 "$DOTFILES_DIR/iterm/com.googlecode.iterm2.plist"
  info "iTerm2 settings imported (restart iTerm2 to apply)"
else
  warn "iTerm2 not found. Install it first, then re-run this script to import settings."
fi

# ─────────────────────────────────────────────
# 12. OpenCode config
# ─────────────────────────────────────────────
OPENCODE_DIR="$HOME/.config/opencode"
OPENCODE_CONF="$OPENCODE_DIR/opencode.json"
if [ -f "$OPENCODE_CONF" ]; then
  info "OpenCode config already exists at $OPENCODE_CONF, skipping"
else
  info "Setting up OpenCode config..."
  mkdir -p "$OPENCODE_DIR"
  cp "$DOTFILES_DIR/opencode/opencode.json" "$OPENCODE_CONF"
  info "OpenCode config written to $OPENCODE_CONF"
fi

# ─────────────────────────────────────────────
# 13. ToggleDarkMode app
# ─────────────────────────────────────────────
TOGGLE_APP="$HOME/Applications/ToggleDarkMode.app"
if [ -d "$TOGGLE_APP" ]; then
  info "ToggleDarkMode.app already exists"
else
  info "Compiling ToggleDarkMode.app..."
  mkdir -p "$HOME/Applications"
  osacompile -o "$TOGGLE_APP" "$DOTFILES_DIR/scripts/ToggleDarkMode.applescript"
  info "ToggleDarkMode.app installed to ~/Applications/"
fi

# ─────────────────────────────────────────────
# 14. Start Colima (optional)
# ─────────────────────────────────────────────
if command -v colima &>/dev/null; then
  if colima status &>/dev/null; then
    info "Colima is already running"
  else
    echo ""
    read -rp "Start Colima now? (y/N): " START_COLIMA
    if [[ "$START_COLIMA" =~ ^[Yy]$ ]]; then
      info "Starting Colima..."
      colima start
    fi
  fi
fi

# ─────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────
echo ""
echo -e "${GREEN}══════════════════════════════════════${NC}"
echo -e "${GREEN}  Dotfiles installation complete!${NC}"
echo -e "${GREEN}══════════════════════════════════════${NC}"
echo ""
echo "Next steps:"
echo "  1. Restart your terminal (or run: source ~/.zshrc)"
echo "  2. Restart iTerm2 to pick up imported settings"
echo "  3. If Colima isn't started, run: colima start"
echo "  4. Verify Docker works: docker ps"
echo ""
