# dotfiles

Dotfiles for bootstrapping a new macOS machine.

## Usage

```bash
git clone https://github.com/<your-username>/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

To revert all changes:

```bash
./uninstall.sh
```

## What's included

- **Homebrew** packages (fzf, go, colima, docker, pack, google-cloud-sdk, opencode) and casks (iTerm2, JetBrains Toolbox, Obsidian, Spotify, YouTube Music, MesloLGS Nerd Font)
- **SDKMAN** with Temurin JDKs (LTS 8, 11, 17, 21, 25 + latest non-LTS)
- **Oh My Zsh** with Powerlevel10k, fzf-tab, and zsh-autosuggestions
- **Git** config with 50+ aliases, global gitignore, and prompted identity setup
- **OpenCode** config with Context7 and GitHub MCP servers
- **iTerm2** full settings import (Dark/Light profiles, MesloLGS NF 18pt)
- **Helper scripts** in `~/bin` — `iterm`, `jdk`, `oc`
- **ToggleDarkMode.app** compiled from AppleScript

All config files are symlinked from `~` back into the repo so edits are automatically tracked.
