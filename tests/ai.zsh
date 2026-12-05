#!/usr/bin/env zsh
# Run with: zsh -f tests/ai.zsh
emulate -R zsh
set -eu
setopt pipefail

repo_root=${0:A:h:h}
# Load the helper without the interactive shell and prompt configuration.
source <(sed -n '/^_my_zsh_ai_suggest() {$/,/^}$/p' "$repo_root/ai.zsh")

scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

# A fake claude that records its stdin and arguments and prints $FAKE_REPLY.
mkdir "$scratch/bin"
cat > "$scratch/bin/claude" <<'EOF'
#!/bin/sh
cat > "$FAKE_DIR/stdin"
printf '%s\n' "$@" > "$FAKE_DIR/args"
[ -n "${FAKE_SLEEP:-}" ] && exec sleep "$FAKE_SLEEP"
printf '%s' "$FAKE_REPLY"
exit "${FAKE_STATUS:-0}"
EOF
chmod +x "$scratch/bin/claude"
path=("$scratch/bin" $path)
rehash
export FAKE_DIR=$scratch FAKE_STATUS=0

expect() {
    local reply=$1 want=$2 got
    export FAKE_REPLY=$reply
    got=$(_my_zsh_ai_suggest 'some task' 2>/dev/null) || got='<rejected>'
    if [[ "$got" != "$want" ]]; then
        print -u2 -- "reply ${(qqq)reply}: expected ${(qqq)want}, got ${(qqq)got}"
        return 1
    fi
}

rejects() {
    export FAKE_REPLY=$1
    if _my_zsh_ai_suggest 'some task' >/dev/null 2>&1; then
        print -u2 -- "reply ${(qqq)1}: expected rejection"
        return 1
    fi
}

expect 'ls -la' 'ls -la'
expect $'  du -sh * | sort -h\n' 'du -sh * | sort -h'
expect 'echo word\ ' 'echo word\ '
expect $'NO_COMMAND \n' '<rejected>'
expect $'\n```zsh\nfind . -size +100M\n```\n' 'find . -size +100M'
expect $'git status\r\n' 'git status'

rejects 'NO_COMMAND'
rejects ''
rejects $'cd /tmp\nrm -rf x'
rejects $'echo \e[31mred'
rejects $'printf "a\tb"'
rejects $'echo a\\\t'
FAKE_STATUS=1 rejects 'ls'

# An empty request never reaches the backend.
rm -f "$scratch/stdin"
if _my_zsh_ai_suggest '   ' >/dev/null 2>&1 || [[ -e $scratch/stdin ]]; then
    print -u2 -- 'blank request should be refused without calling the backend'
    exit 1
fi

# The request goes to stdin, never as an argument, and tools stay disabled.
export FAKE_REPLY='true'
_my_zsh_ai_suggest '--help; rm -rf ~' >/dev/null
[[ $(<"$scratch/stdin") == '--help; rm -rf ~' ]]
args=("${(@f)$(<"$scratch/args")}")
if (( ${args[(I)*rm -rf*]} )); then
    print -u2 -- 'request leaked into the claude arguments'
    exit 1
fi
(( ${args[(Ie)--safe-mode]} ))
(( ${args[(Ie)--strict-mcp-config]} ))
i=${args[(Ie)--tools]}
(( i > 0 ))
[[ ${args[i+1]-unset} == '' ]]
[[ ${args[${args[(Ie)--model]}+1]} == haiku ]]
MY_ZSH_AI_MODEL=sonnet _my_zsh_ai_suggest 'x' >/dev/null
args=("${(@f)$(<"$scratch/args")}")
[[ ${args[${args[(Ie)--model]}+1]} == sonnet ]]

# A hung backend is cut off by the deadline.
SECONDS=0
if FAKE_SLEEP=10 MY_ZSH_AI_TIMEOUT=1 _my_zsh_ai_suggest 'x' >/dev/null 2>&1; then
    print -u2 -- 'a hung backend should fail'
    exit 1
fi
if (( SECONDS > 5 )); then
    print -u2 -- "deadline not enforced (took ${SECONDS}s)"
    exit 1
fi

print -- 'ai tests passed'
