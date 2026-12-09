# Set up the prompt

autoload -Uz promptinit
promptinit
prompt adam1

setopt histignorealldups sharehistory
setopt AUTO_CD

# Use emacs keybindings even if our EDITOR is set to vi
bindkey -e

# Keep 1000 lines of history within the shell and save it to ~/.zsh_history:
HISTSIZE=1000
SAVEHIST=1000
HISTFILE=~/.zsh_history

# Use modern completion system
autoload -Uz compinit
compinit

zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' menu select=2
eval "$(dircolors -b)"
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=* l:|=*'
zstyle ':completion:*' menu select=long
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true

zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

# -----------------------------
# History
# -----------------------------

HISTSIZE=100000
HISTFILE=~/.zsh_history
SAVEHIST=200000

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE


# -----------------------------
# PATH
# -----------------------------

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.npm-global/bin:$PATH"
export PATH="$HOME/.opencode/bin:$PATH"
export EDITOR=nvim
export VISUAL=nvim

# Cargo
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"


# -----------------------------
# Aliases
# -----------------------------

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

alias cls='clear'
alias reload='source ~/.zshrc'

alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

alias gs='git status'
alias gl='git log --oneline'
alias gd='git diff'
alias gds='git diff --staged'
alias gap='git add -p'

# alias cat='batcat'
alias vim='nvim'

alias cpy='xclip -selection clipboard'

# Ubuntu calls fd "fdfind"
alias fd='fdfind'

# Ctrl + Left / Right
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word

# Alternative sequences
bindkey '^[[5D' backward-word
bindkey '^[[5C' forward-word

# -----------------------------
# Zoxide
# -----------------------------

eval "$(zoxide init zsh)"


# -----------------------------
# Plugins
# -----------------------------

source ~/.zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
source ~/.zsh/plugins/fzf-tab/fzf-tab.plugin.zsh
source ~/.zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

ptrace-toggle() {
    local current=$(cat /proc/sys/kernel/yama/ptrace_scope)

    if [[ "$current" == "0" ]]; then
        sudo sysctl -w kernel.yama.ptrace_scope=1
        echo "ptrace_scope: 1 (restricted)"
    else
        sudo sysctl -w kernel.yama.ptrace_scope=0
        echo "ptrace_scope: 0 (debugging enabled)"
    fi
}

# -----------------------------
# Starship
# -----------------------------

eval "$(starship init zsh)"
alias config='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
