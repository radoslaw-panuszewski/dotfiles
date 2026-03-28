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

# Remove a symlink only if it points into the dotfiles repo, then restore .bak if present
remove_link() {
  local dest="$1"
  if [ -L "$dest" ]; then
    local target
    target="$(readlink "$dest")"
    if [[ "$target" == "$DOTFILES_DIR"* ]]; then
      rm "$dest"
      info "Removed symlink $dest"
      if [ -f "${dest}.bak" ]; then
        mv "${dest}.bak" "$dest"
        info "Restored ${dest}.bak -> $dest"
      fi
    else
      warn "$dest is a symlink but does not point to dotfiles repo, skipping"
    fi
  else
    warn "$dest is not a symlink, skipping"
  fi
}

echo ""
echo -e "${RED}══════════════════════════════════════${NC}"
echo -e "${RED}  Dotfiles Uninstaller${NC}"
echo -e "${RED}══════════════════════════════════════${NC}"
echo ""
echo "This will revert the changes made by install.sh:"
echo "  - Remove dotfile symlinks (restore .bak backups if present)"
echo "  - Remove ~/bin script symlinks"
echo "  - Remove OpenCode config"
echo "  - Remove ToggleDarkMode.app"
echo "  - Remove ~/.gitconfig.local"
echo "  - Remove ~/.secrets"
echo "  - Remove Oh My Zsh, Powerlevel10k, and zsh plugins"
echo "  - Remove SDKMAN and installed JDKs"
echo "  - Uninstall Homebrew packages and casks"
echo "  - Stop and delete Colima"
echo ""
read -rp "Are you sure you want to continue? (y/N): " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
  echo "Aborted."
  exit 0
fi

# ─────────────────────────────────────────────
# 1. Remove dotfile symlinks
# ─────────────────────────────────────────────
info "Removing dotfile symlinks..."
remove_link "$HOME/.zshrc"
remove_link "$HOME/.zprofile"
remove_link "$HOME/.p10k.zsh"
remove_link "$HOME/.p10k-intellij.zsh"
remove_link "$HOME/.gitconfig"
remove_link "$HOME/.gitignore_global"

# ─────────────────────────────────────────────
# 2. Remove ~/bin script symlinks
# ─────────────────────────────────────────────
info "Removing ~/bin script symlinks..."
for script in "$DOTFILES_DIR/bin/"*; do
  script_name="$(basename "$script")"
  remove_link "$HOME/bin/$script_name"
done

# Remove ~/bin if empty
if [ -d "$HOME/bin" ] && [ -z "$(ls -A "$HOME/bin")" ]; then
  rmdir "$HOME/bin"
  info "Removed empty ~/bin directory"
fi

# ─────────────────────────────────────────────
# 3. Remove OpenCode config
# ─────────────────────────────────────────────
OPENCODE_CONF="$HOME/.config/opencode/opencode.json"
if [ -f "$OPENCODE_CONF" ]; then
  rm "$OPENCODE_CONF"
  info "Removed $OPENCODE_CONF"
fi

# ─────────────────────────────────────────────
# 4. Remove ToggleDarkMode.app
# ─────────────────────────────────────────────
TOGGLE_APP="$HOME/Applications/ToggleDarkMode.app"
if [ -d "$TOGGLE_APP" ]; then
  rm -rf "$TOGGLE_APP"
  info "Removed $TOGGLE_APP"
fi

# ─────────────────────────────────────────────
# 5. Remove ~/.gitconfig.local
# ─────────────────────────────────────────────
if [ -f "$HOME/.gitconfig.local" ]; then
  rm "$HOME/.gitconfig.local"
  info "Removed ~/.gitconfig.local"
fi

# ─────────────────────────────────────────────
# 6. Remove ~/.secrets
# ─────────────────────────────────────────────
if [ -f "$HOME/.secrets" ]; then
  rm "$HOME/.secrets"
  info "Removed ~/.secrets"
fi

# ─────────────────────────────────────────────
# 7. Remove iTerm2 imported settings
# ─────────────────────────────────────────────
if defaults read com.googlecode.iterm2 &>/dev/null; then
  defaults delete com.googlecode.iterm2
  info "Removed iTerm2 imported settings (iTerm2 will use defaults on next launch)"
fi

# ─────────────────────────────────────────────
# 8. Remove zsh plugins
# ─────────────────────────────────────────────
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

if [ -d "$ZSH_CUSTOM/plugins/fzf-tab" ]; then
  rm -rf "$ZSH_CUSTOM/plugins/fzf-tab"
  info "Removed fzf-tab plugin"
fi

if [ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  rm -rf "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
  info "Removed zsh-autosuggestions plugin"
fi

# ─────────────────────────────────────────────
# 9. Remove Powerlevel10k
# ─────────────────────────────────────────────
if [ -d "$ZSH_CUSTOM/themes/powerlevel10k" ]; then
  rm -rf "$ZSH_CUSTOM/themes/powerlevel10k"
  info "Removed Powerlevel10k theme"
fi

# ─────────────────────────────────────────────
# 10. Remove Oh My Zsh
# ─────────────────────────────────────────────
if [ -d "$HOME/.oh-my-zsh" ]; then
  rm -rf "$HOME/.oh-my-zsh"
  info "Removed Oh My Zsh"
fi

# ─────────────────────────────────────────────
# 11. Remove SDKMAN (includes all installed JDKs)
# ─────────────────────────────────────────────
if [ -d "$HOME/.sdkman" ]; then
  rm -rf "$HOME/.sdkman"
  info "Removed SDKMAN and all installed JDKs"
fi

# ─────────────────────────────────────────────
# 12. Stop Colima
# ─────────────────────────────────────────────
if command -v colima &>/dev/null; then
  if colima status &>/dev/null; then
    info "Stopping Colima..."
    colima stop
  fi
  colima delete --force 2>/dev/null || true
  info "Deleted Colima VM"
fi

# ─────────────────────────────────────────────
# 13. Uninstall Homebrew casks
# ─────────────────────────────────────────────
BREW_CASKS=(font-meslo-lg-nerd-font jetbrains-toolbox obsidian iterm2 youtube-music spotify)
for cask in "${BREW_CASKS[@]}"; do
  if brew list --cask "$cask" &>/dev/null; then
    info "Uninstalling cask $cask..."
    brew uninstall --cask "$cask" || warn "Failed to uninstall $cask"
  fi
done

# ─────────────────────────────────────────────
# 14. Uninstall Homebrew packages
# ─────────────────────────────────────────────
BREW_PACKAGES=(fzf go colima docker pack google-cloud-sdk opencode)
for pkg in "${BREW_PACKAGES[@]}"; do
  if brew list "$pkg" &>/dev/null; then
    info "Uninstalling $pkg..."
    brew uninstall "$pkg" || warn "Failed to uninstall $pkg"
  fi
done

# ─────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────
echo ""
echo -e "${GREEN}══════════════════════════════════════${NC}"
echo -e "${GREEN}  Dotfiles uninstallation complete!${NC}"
echo -e "${GREEN}══════════════════════════════════════${NC}"
echo ""
echo "Notes:"
echo "  - Homebrew itself was NOT removed (other tools may depend on it)"
echo "  - The dotfiles repo ($DOTFILES_DIR) was NOT removed"
echo "  - Restart your terminal for changes to take effect"
echo ""
