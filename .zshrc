export EDITOR="nvim"
export VISUAL="nvim"

HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000

setopt SHARE_HISTORY
setopt EXTENDED_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS

fpath=(/usr/share/zsh/site-functions $fpath)

autoload -Uz compinit
zmodload zsh/complist
compinit

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'

bindkey -e

alias ls='lsd'
alias tree='lsd --tree'
alias ip='ip --color=auto'
alias vi='nvim'
alias ff='fastfetch'

eval "$(zoxide init zsh)"

source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

eval "$(starship init zsh)"

FZF_CTRL_R_OPTS='--height=~40% --min-height=10'
source <(fzf --zsh)

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# pokemon-colorscripts -r --no-title
