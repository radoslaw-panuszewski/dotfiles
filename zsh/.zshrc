# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load
ZSH_THEME="powerlevel10k/powerlevel10k"

# Plugins
plugins=(git fzf-tab zsh-autosuggestions)

source $ZSH/oh-my-zsh.sh

# Homebrew
PATH=/opt/homebrew/bin:$PATH

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
if [[ $TERMINAL_EMULATOR == "JetBrains-JediTerm" ]]; then
    source ~/.p10k-intellij.zsh
else
    source ~/.p10k.zsh
fi

export LANG="en_US.UTF-8"

PATH=$HOME/.rbenv/versions/3.1.0/bin:$PATH
PATH=$HOME/bin:$PATH
PATH=$GOPATH/bin:$PATH

. $(pack completion --shell zsh)

# Source secrets (tokens, API keys) — not tracked in dotfiles
[[ -f "$HOME/.secrets" ]] && source "$HOME/.secrets"

#THIS MUST BE AT THE END OF THE FILE FOR SDKMAN TO WORK!!!
export SDKMAN_DIR="$HOME/.sdkman"
[[ -s "$HOME/.sdkman/bin/sdkman-init.sh" ]] && source "$HOME/.sdkman/bin/sdkman-init.sh"
export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# The next line updates PATH for the Google Cloud SDK.
if [ -f "$HOME/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/google-cloud-sdk/path.zsh.inc"; fi

# The next line enables shell command completion for gcloud.
if [ -f "$HOME/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/google-cloud-sdk/completion.zsh.inc"; fi

export GOBIN=${GOBIN:-$(go env GOPATH)/bin}

. "$HOME/.local/bin/env"
