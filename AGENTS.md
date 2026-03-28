# Agents

## Project description

Dotfiles repo for bootstrapping a new macOS machine. Clone to `~/dotfiles` and run `./install.sh` to configure everything — Homebrew packages, casks, SDKMAN, JDKs, Oh My Zsh with plugins and Powerlevel10k, shell config, Git identity, OpenCode with MCP servers, iTerm2 settings, and helper scripts. All config files are symlinked from `~` back into the repo so edits are automatically tracked. Run `./uninstall.sh` to revert all changes.

## Directory structure

```
dotfiles/
├── AGENTS.md              # Agent rules and project description
├── install.sh             # Main setup script
├── uninstall.sh           # Reverts all changes made by install.sh
├── .gitignore             # Repo-level gitignore (.DS_Store, .idea)
├── bin/                   # Scripts symlinked to ~/bin
│   ├── iterm              # Open new iTerm tab in current directory
│   ├── jdk                # Install latest Temurin patch for a JDK major via SDKMAN and set as current
│   └── oc                 # Open new iTerm tab and launch opencode
├── git/
│   ├── .gitconfig         # Git config (aliases, core settings, includes .gitconfig.local)
│   └── .gitignore_global  # Global gitignore (.idea, .gradle, .kotlin, .DS_Store)
├── iterm/
│   └── com.googlecode.iterm2.plist  # Full iTerm2 settings export (XML)
├── opencode/
│   └── opencode.json      # OpenCode config (context7 + GitHub MCP servers)
├── scripts/
│   └── ToggleDarkMode.applescript  # macOS dark mode toggle, compiled to .app during install
└── zsh/
    ├── .zshrc             # Main zsh config
    ├── .zprofile          # Login shell config (JetBrains Toolbox PATH)
    ├── .p10k.zsh          # Powerlevel10k config (normal terminal)
    └── .p10k-intellij.zsh # Powerlevel10k config (IntelliJ terminal, compact)
```

## Rules

- After making any changes to `install.sh` or adding/removing dotfiles, ensure that `uninstall.sh` is updated to reflect those changes. Every action in `install.sh` must have a corresponding reversal in `uninstall.sh`.
- After modifying the project structure (adding, removing, or renaming files/directories), update the directory structure section in this file.
- After making changes to dotfiles (adding/removing packages, casks, scripts, or features), update `README.md` if the change affects the "What's included" section or usage instructions.
