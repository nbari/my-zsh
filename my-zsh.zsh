# ----------------------------------------------------------------------------
# variables
# ----------------------------------------------------------------------------
export CLICOLOR=1
export EDITOR=nvim
export PSQL_EDITOR=nvim
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export LESSCHARSET=utf-8
export LSCOLORS=Exfxcxdxbxegedabagacad
export PAGER='less -R'
export EZA_COLORS="*README*=33"

if [[ -e "$HOME/.1password/agent.sock" ]]; then
    export SSH_AUTH_SOCK=$HOME/.1password/agent.sock
fi

if [[ ! -o interactive ]]; then
    return 0 2>/dev/null || exit 0
fi

# ----------------------------------------------------------------------------
# Advanced Tab-completion
# ----------------------------------------------------------------------------
# Skip if the interactive rc already initialised completions (avoids a second,
# slower compinit run). Falls back to a full init when used standalone.
(( $+functions[compdef] )) || { autoload -Uz compinit && compinit }

# ----------------------------------------------------------------------------
# vim mode
# ----------------------------------------------------------------------------
bindkey -v
bindkey "^?" backward-delete-char

# ----------------------------------------------------------------------------
# csh history
# ----------------------------------------------------------------------------
autoload -U up-line-or-beginning-search
autoload -U down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey "^[[A" up-line-or-beginning-search # Up
bindkey "^[[B" down-line-or-beginning-search # Down
bindkey -M vicmd 'k' up-line-or-beginning-search # Up
bindkey -M vicmd 'j' down-line-or-beginning-search # Down

# ----------------------------------------------------------------------------
# magic-space
# ----------------------------------------------------------------------------
bindkey " " magic-space # do history expansion on space !XX<space>

# ----------------------------------------------------------------------------
# Edit command using vim - hit ESC and then v
# emacs mode:  Ctrl-x e -  bindkey '^Xe' edit-command-line
# ----------------------------------------------------------------------------
export KEYTIMEOUT=1
autoload edit-command-line
zle -N edit-command-line
bindkey -M vicmd v edit-command-line

# ----------------------------------------------------------------------------
# AI command suggestion (? on an empty prompt), see ai.zsh
# ----------------------------------------------------------------------------
source "${${(%):-%x}:A:h}/ai.zsh"

# ----------------------------------------------------------------------------
# shell options
# ----------------------------------------------------------------------------
setopt complete_aliases
setopt autocd
setopt autopushd
setopt pushdminus
setopt pushdsilent
setopt pushdtohome
setopt pushd_ignore_dups
setopt NUMERIC_GLOB_SORT

# ----------------------------------------------------------------------------
# Command history configuration
# ----------------------------------------------------------------------------
if [ -z "$HISTFILE" ]; then
    HISTFILE=$HOME/.zsh_history
fi

HISTSIZE=10000
SAVEHIST=10000

# Show history
case $HIST_STAMPS in
    "mm/dd/yyyy") alias history='fc -fl 1' ;;
    "dd.mm.yyyy") alias history='fc -El 1' ;;
    "yyyy-mm-dd") alias history='fc -il 1' ;;
    *) alias history='fc -l 1' ;;
esac

setopt append_history
setopt extended_history
setopt hist_expire_dups_first
setopt hist_ignore_dups # ignore duplication command history list
setopt hist_ignore_space
setopt hist_verify
setopt inc_append_history
setopt share_history # share command history data

# ----------------------------------------------------------------------------
# zstyle
# ----------------------------------------------------------------------------
zstyle ':completion::complete:*' use-cache 1
zstyle ':completion::complete:*' cache-path "$HOME/.zcache"
zstyle ':completion:*' use-ip true
zstyle ':completion:*:matches' group 'yes'
zstyle ':completion:*:options' description 'yes'
zstyle ':completion:*:options' auto-description '%d'
zstyle ':completion:*:corrections' format ' %F{green}-- %d (errors: %e) --%f'
zstyle ':completion:*:descriptions' format ' %F{yellow}-- %d --%f'
zstyle ':completion:*:messages' format ' %F{purple} -- %d --%f'
zstyle ':completion:*:warnings' format ' %F{red}-- no matches found --%f'
zstyle ':completion:*:default' list-prompt '%S%M matches%s'
zstyle ':completion:*' format ' %F{yellow}-- %d --%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose yes
zstyle ':completion:*' file-sort modification
# Don't prompt for a huge list, page it!
zstyle ':completion:*:default' list-prompt '%S%M matches%s'
# kill
zstyle ':completion:*:kill:*' force-list always
zstyle ':completion:*:kill:*' menu yes select
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)[ 0-9:]#([^ ]#)*=01;38=01;31=01;30'
# Rehash when completing commands
zstyle ":completion:*:commands" rehash 1
# ls colors
zstyle ':completion:*' list-colors 'di=94:ln=35:so=32:pi=33:ex=31:bd=46;34:cd=43;34:su=41;30:sg=46;30:tw=42;30:ow=43;30'

# ----------------------------------------------------------------------------
# Aliases
# ----------------------------------------------------------------------------
alias -g ...='../..'
alias -g ....='../../..'
alias -g .....='../../../..'
alias -g ......='../../../../..'
alias 1='cd -'
alias 2='cd -2'
alias 3='cd -3'
alias 4='cd -4'
alias 5='cd -5'
alias 6='cd -6'
alias 7='cd -7'
alias 8='cd -8'
alias 9='cd -9'
alias active='grep -Ev "^($|#)"'
if (( ${+commands[upower]} )); then
    alias b="upower -i /org/freedesktop/UPower/devices/battery_BAT0 | awk '\$1 ~ /^state/{s=\$2} \$1 ~ /^percentage/{p=\$2} END{printf \"%s %s\", p, s}'; [ -r /sys/class/power_supply/BAT0/charge_control_end_threshold ] && printf ' (limit %s%%)' \"\$(< /sys/class/power_supply/BAT0/charge_control_end_threshold)\"; echo"
elif (( ${+commands[pmset]} )); then
    alias b='pmset -g batt'
fi
alias c='clear'
alias connected='lsof -i | grep -E "(LISTEN|ESTABLISHED)"'
alias cp='cp -i'
alias cpr='rsync --delete --archive --numeric-ids --human-readable --verbose --info=progress2'
alias d='dirs -v | head -10'
alias dev='git checkout develop'
alias sand='git checkout sandbox'
alias gd="echo main diff:; git diff --name-status main develop"
alias h='history'
alias less='less -FSRX'
alias listen='lsof -iTCP -sTCP:LISTEN -n -P'
alias main='git checkout main'
alias master='git checkout master'
alias mv='mv -i'
alias myip="dig @ns1.google.com -t txt o-o.myaddr.l.google.com +short"
alias path='echo -e ${PATH//:/\\n}'
alias pro='cd ~/projects'
if (( ${+commands[powerprofilesctl]} )); then
    alias profile='powerprofilesctl get; echo performance balanced power-saver'
elif [[ -r /sys/firmware/acpi/platform_profile ]]; then
    alias profile='cat /sys/firmware/acpi/platform_profile; echo fn + h,m,l'
fi
alias pyclean='find . -type d -name __pycache__ -prune -exec rm -rf -- {} +'
alias rand='LC_ALL=C cat /dev/urandom | tr -dc a-zA-Z0-9 | fold -w 16 | head -n 1'
alias rm='rm -i'
alias ssh-tunnel='echo "ssh -C2qTnN -D 8080 (proxy) or -T -N -f -L 3307:db.tld:3307 host.tld"'
# alias ssh="TERM=xterm-256color ssh"
alias t="tmux -u attach -d || tmux -u new"
compdef t=tmux
alias tl='tmux list-sessions'
alias tmp='cd ~/tmp'
alias up='git add -A && git commit -m "sync $(date)" && git push'
alias yk='gpg --card-status > /dev/null'
alias clip='cargo clippy --all -- -W clippy::all -W clippy::pedantic -W clippy::nursery -D warnings'

# nvim
alias vi="nvim"
alias vim="nvim"
alias view="nvim -R"
alias vimdiff="nvim -d"

# no sleep
# check with systemd-inhibit --list
if (( ${+commands[systemd-inhibit]} )); then
    alias nosleep='systemd-inhibit --what=sleep --why="manual nosleep" bash'
elif (( ${+commands[caffeinate]} )); then
    alias nosleep='caffeinate -dimsu'
fi


if (( ${+commands[exa]} )); then
    LS_COMMAND='exa'
elif (( ${+commands[eza]} )); then
    LS_COMMAND='eza'
else
    LS_COMMAND='ls'
fi

if [[ $LS_COMMAND == 'ls' ]]; then
    alias l='ls -lah'
    alias ll='ls -alF'
    alias la='ls -A'
else
    alias ls="$LS_COMMAND"
    alias l="$LS_COMMAND -l --all --group-directories-first --git"
    alias ll="$LS_COMMAND -l --all --all --group-directories-first --git"
    alias lt="$LS_COMMAND --icons -T --git-ignore --level=2 --group-directories-first"
    alias llt="$LS_COMMAND --icons -lT --git-ignore --level=2 --group-directories-first"
    alias lT="$LS_COMMAND --icons -T --git-ignore --level=4 --group-directories-first"
    alias llm="$LS_COMMAND -lbGF --git --sort=modified"  # long list, modified date sort
    alias la="$LS_COMMAND -lbhHigUmuSa --time-style=long-iso --git --color-scale"  # all list
    alias lx="$LS_COMMAND -lbhHigUmuSa@ --time-style=long-iso --git --color-scale" # all + extended list
fi

# ----------------------------------------------------------------------------
# git helpers
# ----------------------------------------------------------------------------
gsync() {
    emulate -L zsh

    if (( $# )); then
        print -u2 -- 'Usage: gsync'
        return 2
    fi

    if [[ $(git rev-parse --is-inside-work-tree 2>/dev/null) != true ]]; then
        print -u2 -- 'gsync: run inside a Git working tree.'
        return 1
    fi

    local changes marker
    changes=$(git status --porcelain --untracked-files=normal) || return 1
    if [[ -n "$changes" ]]; then
        print -u2 -- 'gsync: commit or stash your changes (including untracked files) first.'
        return 1
    fi
    for marker in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD BISECT_START rebase-merge rebase-apply sequencer; do
        if [[ -e $(git rev-parse --git-path "$marker") ]]; then
            print -u2 -- 'gsync: finish the Git operation already in progress first.'
            return 1
        fi
    done

    git fetch --all --prune || return 1

    local current refs ref old upstream branch target worktree
    local result=0
    current=$(git symbolic-ref -q HEAD)
    refs=$(git for-each-ref --format='%(refname) %(objectname) %(upstream)' refs/heads/) || return 1
    while IFS=' ' read -r ref old upstream; do
        [[ -n "$ref" ]] || continue
        branch=${ref#refs/heads/}
        if [[ -z "$upstream" ]]; then
            print -- "gsync: $branch skipped (no upstream)."
            continue
        fi
        if ! target=$(git rev-parse --verify "$upstream" 2>/dev/null); then
            print -u2 -- "gsync: $branch skipped (upstream $upstream is missing)."
            result=1
            continue
        fi
        if [[ "$old" == "$target" ]]; then
            print -- "gsync: $branch is up to date."
            continue
        fi
        if git merge-base --is-ancestor "$target" "$old"; then
            print -- "gsync: $branch has local commits ahead of its upstream; push them to share."
            continue
        fi
        if ! git merge-base --is-ancestor "$old" "$target"; then
            print -u2 -- "gsync: $branch skipped (diverged from upstream; merge or rebase manually)."
            result=1
            continue
        fi

        if [[ "$ref" == "$current" ]]; then
            # Let Git update the checked-out branch, index, and working tree together.
            git -c merge.autostash=false merge --ff-only "$target" || { result=1; continue; }
        else
            worktree=$(git for-each-ref --format='%(worktreepath)' "$ref") || return 1
            if [[ -n "$worktree" ]]; then
                print -u2 -- "gsync: $branch skipped (checked out in $worktree)."
                result=1
                continue
            fi
            # The expected old value prevents overwriting a concurrent ref update.
            git update-ref -m "gsync: fast-forward from $upstream" "$ref" "$target" "$old" || { result=1; continue; }
        fi
        print -- "gsync: $branch fast-forwarded."
    done <<< "$refs"

    return $result
}

gl() {
    local -a args
    local all_history=0 parsing_options=1
    local arg

    for arg in "$@"; do
        if (( parsing_options )) && [[ "$arg" == -- ]]; then
            parsing_options=0
            args+=("$arg")
        elif (( parsing_options )) && [[ "$arg" == -a ]]; then
            all_history=1
        else
            args+=("$arg")
        fi
    done

    (( all_history )) || args=(--since='1 week ago' "${args[@]}")
    git log --decorate --decorate-refs=HEAD --decorate-refs=refs/heads/ --graph --oneline --branches --date=short --pretty=format:'%C(bold blue)%ad%Creset %C(yellow)%h%Creset%C(auto)%d%Creset %s %C(dim magenta)<%an>%Creset %C(dim green)(%ar)%Creset' "${args[@]}"
}

gla() {
    gl --all --clear-decorations "$@"
}

# ----------------------------------------------------------------------------
# use OS time
# ----------------------------------------------------------------------------
# disable -r time

# ----------------------------------------------------------------------------
# prompt slick
# ----------------------------------------------------------------------------
# export SLICK_PROMPT_GIT_REMOTE_BEHIND=
# export SLICK_PROMPT_GIT_REMOTE_AHEAD=
# export SLICK_PROMPT_GIT_AUTH_SYMBOL=
# Load slick separately, for example via: zinit light nbari/slick


# ----------------------------------------------------------------------------
# custom
# ----------------------------------------------------------------------------

# get PID/PGID/PPID/SID to certain process or pid:
pgid() {
    if ps -ejf >/dev/null 2>&1; then
        ps -ejf | egrep "STIME | $1" | grep -v egrep
    else
        ps -Ao pid,pgid,ppid,sess,command | awk -v pattern="$1" 'NR == 1 || $0 ~ pattern'
    fi
}

get_headers_GET() {
    curl -i -L -s -H "Accept-Encoding: gzip,deflate" -A "$(hostname) - [$(date -u '+%FT%T')]" -D - $1 -o /dev/null
}

get_headers() {
    curl -I -L -H "Accept-Encoding: gzip,deflate" -H "Origin: http://example.com" -H "Access-Control-Request-Method: GET" $1
}

get_options() {
    curl -I -L -X OPTIONS -H "Origin: http://example.com" -H "Access-Control-Request-Method: GET" -H "Access-Control-Request-Headers: X-Requested-With" $1
}

get_akamai() {
    curl -I -L -H "Pragma: akamai-x-cache-on, akamai-x-cache-remote-on, akamai-x-check-cacheable, akamai-x-get-cache-key, akamai-x-get-extracted-values, akamai-x-get-nonces, akamai-x-get-ssl-client-session-id, akamai-x-get-true-cache-key, akamai-x-serial-no, akamai-x-get-request-id, akamai-x-request-trace, akamai-x--meta-trace, akama-xi-get-extracted-values" $1
}

curl_time() {
    curl -o /dev/null -Ls -w " \
        time_namelookup:  %{time_namelookup}\n \
        time_connect:  %{time_connect}\n \
        time_appconnect:  %{time_appconnect}\n \
        time_pretransfer:  %{time_pretransfer}\n \
        time_redirect:  %{time_redirect}\n \
        time_starttransfer:  %{time_starttransfer}\n \
        ----------\n \
        time_total:  %{time_total}\n" "$1"
}

# ----------------------------------------------------------------------------
# Kill all process that match $1
# ----------------------------------------------------------------------------
kill9() {
    pkill -9 -f "$1" && echo "Killed $(pgrep -f "$1")"
}

# ----------------------------------------------------------------------------
# ssh+tmux
# ----------------------------------------------------------------------------
export AUTOSSH_GATETIME=0
export AUTOSSH_POLL=10
export AUTOSSH_PORT=0

s() {
    # Check if host argument is provided
    if [[ -z "$1" ]]; then
        echo "Error: hostname required" >&2
        echo "Usage: s <hostname> [additional ssh options]" >&2
        return 1
    fi

    local host="$1"
    shift  # Remove the first argument (host), keep the rest

    # Copy local .tmux.conf if remote doesn't exist and local does
    if [[ -f ~/.tmux.conf ]]; then
        if ! ssh -o ConnectTimeout=5 "$host" "$@" 'test -f ~/.tmux.conf' 2>/dev/null; then
            echo "Copying .tmux.conf to remote host..."
            scp ~/.tmux.conf "$host":~/.tmux.conf
        fi
    fi

    autossh -M 0 -t "$host" "$@" 'tmux -u new -ADs $USER'
}

compdef s=ssh

m() {
    [[ ! -z $1 ]] && mosh $@ -- tmux -2 new -ADs $USER
}

ips() {
    [[ -n "$1" ]] || return 1

    if command -v dig >/dev/null 2>&1; then
        { dig +short "$1" A; dig +short "$1" AAAA; } 2>/dev/null | awk '/^[0-9A-Fa-f:.]+$/'
    else
        host "$1" 2>/dev/null | awk '/ has address /{print $NF} / has IPv6 address /{print $NF}'
    fi
}

# multiple tmux windows
ms() {
    [[ -n "$1" ]] || { echo "Usage: ms <hostname> [autossh options]" >&2; return 1; }

    local target="$1"
    shift
    local -a hosts ssh_args
    local window_id pane_id host cmd
    ssh_args=("$@")

    hosts=(${(f)"$(ips "$target")"})
    typeset -U hosts
    (( ${#hosts} )) || { echo "Error: no addresses found for ${target}" >&2; return 1; }

    window_id=$(tmux new-window -d -P -F "#{window_id}" -n "ms:${target}") || return
    pane_id=$(tmux display-message -p -t "$window_id" "#{pane_id}") || return

    for host in "${hosts[@]}"; do
        cmd="autossh -M 0 ${(j: :)${(@q)ssh_args}} ${(q)host}"
        tmux send-keys -t "$pane_id" "$cmd" C-m || return
        pane_id=$(tmux split-window -d -P -F "#{pane_id}" -t "$window_id" -h) || return
        tmux select-layout -t "$window_id" tiled >/dev/null
    done

    tmux kill-pane -t "$pane_id" >/dev/null 2>&1
    tmux select-window -t "$window_id"
}

# ----------------------------------------------------------------------------
# tmux
# ----------------------------------------------------------------------------
# if command -v tmux &> /dev/null; then
#     if [ -z "$TMUX" ]; then
#         tmux -2 new
#     elif [[ $(who am i) =~ '\([-a-zA-Z0-9\.]+\)$' ]] || [ ! -z "$SSH_CONNECTION" ] || [ ! -z "$REMOTEHOST" ]; then
#         tmux set-option -g status-right '#[fg=colour003][ #H - #[fg=colour111]#(uname) #[fg=colour003]]#[fg=colour231]#(uptime | grep -o "...user.*")' > /dev/null
#         tmux set-option -g status-position bottom > /dev/null
#         tmux set-option -g window-status-current-bg colour071 > /dev/null
#         tmux has-session || tmux -2 new
#     fi
# fi

# ----------------------------------------------------------------------------
# --files: List files that would be searched but do not search
# --no-ignore: Do not respect .gitignore, etc...
# --hidden: Search hidden files and folders
# --follow: Follow symlinks
# --glob: Additional conditions for search (in this case ignore everything in the .git/ folder)
# ----------------------------------------------------------------------------
export FZF_DEFAULT_COMMAND='rg --files --no-ignore --hidden --follow --glob "!.git/*"'
export FZF_TMUX=1

# ----------------------------------------------------------------------------
# command history
# ----------------------------------------------------------------------------
fh() {
    print -z $( ([ -n "$ZSH_NAME" ] && fc -l 1 || history) | fzf +s --tac | sed 's/ *[0-9]* *//')
}
