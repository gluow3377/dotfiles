[[ $- != *i* ]] && return

export EDITOR="nvim"
export VISUAL="nvim"

alias ls='lsd'
alias tree='lsd --tree'
alias ip='ip --color=auto'
alias vi='nvim'
alias ff='fastfetch'

complete -F _root_command doas

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash)"
fi

if command -v fzf >/dev/null 2>&1; then
    export FZF_CTRL_R_OPTS='--height=~40% --min-height=10'
    eval "$(fzf --bash)"
fi

__gb_true=0
case "${COLORTERM:-}" in
    truecolor|24bit) __gb_true=1 ;;
esac
case "${TERM:-}" in
    *direct*|*kitty*|*alacritty*|*foot*) __gb_true=1 ;;
esac

declare -A __gb_rgb=(
    [bg0]='40;40;40'
    [bg1]='60;56;54'
    [bg2]='80;73;69'
    [fg]='235;219;178'
    [green]='152;151;26'
    [bright_green]='184;187;38'
    [yellow]='215;153;33'
    [red]='204;36;29'
    [bright_red]='251;73;52'
    [orange]='254;128;25'
    [gray]='146;131;116'
)

declare -A __gb_256=(
    [bg0]=235
    [bg1]=237
    [bg2]=239
    [fg]=223
    [green]=100
    [bright_green]=142
    [yellow]=172
    [red]=160
    [bright_red]=203
    [orange]=208
    [gray]=245
)

__gb_sgr_var() {
    local varname=$1 fg=$2 bg=$3 seq='' c
    if [ -n "$fg" ]; then
        if [ "$fg" = default ]; then
            seq+='39'
        elif (( __gb_true )); then
            c=${__gb_rgb[$fg]}
            seq+="38;2;$c"
        else
            seq+="38;${__gb_256[$fg]}"
        fi
    fi
    if [ -n "$bg" ]; then
        [ -n "$seq" ] && seq+=';'
        if [ "$bg" = default ]; then
            seq+='49'
        elif (( __gb_true )); then
            c=${__gb_rgb[$bg]}
            seq+="48;2;$c"
        else
            seq+="48;${__gb_256[$bg]}"
        fi
    fi
    printf -v "$varname" '\[\e[%sm\]' "$seq"
}

__gb_update_git() {
    __gb_in_git=0
    local branch status gitdir
    GIT_OPTIONAL_LOCKS=0 git rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 1

    branch=$(git symbolic-ref --short HEAD 2>/dev/null) || \
        branch=$(git rev-parse --short HEAD 2>/dev/null) || branch='?'
    status=$(GIT_OPTIONAL_LOCKS=0 git status --porcelain 2>/dev/null)
    gitdir=$(git rev-parse --git-dir 2>/dev/null)

    __gb_git_label=" $branch"
    __gb_git_bg='green'
    __gb_git_fg='bg0'

    if [ -d "$gitdir/rebase-merge" ] || [ -d "$gitdir/rebase-apply" ] || \
       [ -f "$gitdir/MERGE_HEAD" ] || [ -f "$gitdir/CHERRY_PICK_HEAD" ] || \
       [ -f "$gitdir/REVERT_HEAD" ] || [ -f "$gitdir/BISECT_LOG" ] || \
       printf '%s\n' "$status" | grep -q '^UU'; then
        __gb_git_bg='red'
        __gb_git_fg='fg'
        __gb_git_label+=" ⚡"
    elif [ -n "$status" ]; then
        __gb_git_bg='yellow'
        __gb_git_fg='bg0'
        __gb_git_label+=" ●"
    fi

    __gb_in_git=1
    return 0
}

__gb_prompt() {
    local exit_code=$?
    local sep=$'\ue0b0'
    local dir_open dir_sep git_open git_sep git_end char_sgr char_color
    local ps=''

    __gb_sgr_var dir_open 'fg' 'bg1'
    ps+="${dir_open} \\w "

    if __gb_update_git; then
        __gb_sgr_var dir_sep 'bg1' "$__gb_git_bg"
        __gb_sgr_var git_open "$__gb_git_fg" "$__gb_git_bg"
        __gb_sgr_var git_end "$__gb_git_bg" 'default'
        ps+="${dir_sep}${sep}${git_open} ${__gb_git_label} ${git_end}${sep}"
    else
        __gb_sgr_var dir_sep 'bg1' 'default'
        ps+="${dir_sep}${sep}"
    fi

    ps+=$'\n'

    if (( exit_code != 0 )); then
        char_color='bright_red'
    else
        char_color='bright_green'
    fi
    __gb_sgr_var char_sgr "$char_color" ''
    ps+="${char_sgr}❯\[\e[0m\] "

    PS1=$ps
}

PROMPT_COMMAND='__gb_prompt'
__gb_prompt
