#!/usr/bin/env zsh
# Run with: zsh -f tests/gsync.zsh
emulate -R zsh
set -eu
setopt pipefail

repo_root=${0:A:h:h}
# Load the helper without the interactive shell and prompt configuration.
source <(sed -n '/^gsync() {$/,/^}$/p' "$repo_root/my-zsh.zsh")

scratch=$(mktemp -d)
trap 'cd /; rm -rf -- "$scratch"' EXIT
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export GIT_AUTHOR_NAME='gsync test' GIT_AUTHOR_EMAIL='gsync@example.test'
export GIT_COMMITTER_NAME=$GIT_AUTHOR_NAME GIT_COMMITTER_EMAIL=$GIT_AUTHOR_EMAIL

sync_ok() {
    if ! gsync > "$scratch/output" 2>&1; then
        cat "$scratch/output"
        print -u2 -- 'Expected gsync to succeed.'
        return 1
    fi
}

sync_fails() {
    if gsync > "$scratch/output" 2>&1; then
        cat "$scratch/output"
        print -u2 -- 'Expected gsync to fail.'
        return 1
    fi
}

advance() {
    git -C "$scratch/other" switch -q "$1"
    print -r -- "$2" >> "$scratch/other/file"
    git -C "$scratch/other" commit -qam "$2"
    git -C "$scratch/other" push -q origin "$1"
}

cd "$scratch"
sync_fails
git init -q --bare --initial-branch=main remote.git
git init -q --initial-branch=main other
cd other
print -- initial > file
git add file
git commit -qm initial
git branch develop
git branch sandbox
git branch obsolete
git remote add origin "$scratch/remote.git"
git push -qu origin main develop sandbox obsolete
git clone -q "$scratch/remote.git" "$scratch/local"
cd "$scratch/local"
git branch -q --track develop origin/develop
git branch -q --track sandbox origin/sandbox
git branch -q --track obsolete origin/obsolete
git branch private

advance main 'main update'
advance develop 'develop update'
advance sandbox 'sandbox update'
git -C "$scratch/other" switch -qc remote-only
git -C "$scratch/other" push -q origin remote-only
git -C "$scratch/other" push -q origin --delete obsolete

# Prune stale remote refs, preserve local branches, and update all healthy branches
# even when another branch's upstream was deleted.
sync_fails
for branch in main develop sandbox; do
    [[ $(git rev-parse "$branch") == $(git rev-parse "origin/$branch") ]]
done
[[ $(git branch --show-current) == main ]]
[[ -z $(git status --porcelain) ]]
[[ $(<file) == $'initial\nmain update' ]]
! git show-ref --verify --quiet refs/remotes/origin/obsolete || exit 1
git show-ref --verify --quiet refs/heads/obsolete
git show-ref --verify --quiet refs/heads/private
git show-ref --verify --quiet refs/remotes/origin/remote-only
! git show-ref --verify --quiet refs/heads/remote-only || exit 1
git branch -qd obsolete
sync_ok

# Local commits are preserved, while divergence reports failure.
git switch -q develop
print -- local-develop >> file
git commit -qam local-develop
develop_tip=$(git rev-parse HEAD)
git switch -q sandbox
print -- local-sandbox >> file
git commit -qam local-sandbox
sandbox_tip=$(git rev-parse HEAD)
git switch -q main
sync_ok
[[ $(git rev-parse develop) == "$develop_tip" ]]
advance sandbox 'remote sandbox divergence'
advance main 'another main update'
sync_fails
[[ $(git rev-parse sandbox) == "$sandbox_tip" ]]
[[ $(git rev-parse develop) == "$develop_tip" ]]
[[ $(git rev-parse main) == $(git rev-parse origin/main) ]]
git branch -q --unset-upstream sandbox

# Never move a branch checked out in another worktree.
git branch -q --track linked origin/main
git worktree add -q "$scratch/linked tree" linked
linked_tip=$(git rev-parse linked)
advance main 'worktree main update'
sync_fails
[[ $(git rev-parse linked) == "$linked_tip" ]]
[[ $(git -C "$scratch/linked tree" rev-parse HEAD) == "$linked_tip" ]]
[[ -z $(git -C "$scratch/linked tree" status --porcelain) ]]
[[ $(git rev-parse main) == $(git rev-parse origin/main) ]]
git worktree remove "$scratch/linked tree"
sync_ok
[[ $(git rev-parse linked) == $(git rev-parse main) ]]

# Untracked, unstaged, and staged changes all stop synchronization before fetch.
main_tip=$(git rev-parse main)
advance main 'pending main update'
print -- untouched > untracked
sync_fails
[[ $(<untracked) == untouched ]]
rm untracked
print -- dirty >> file
sync_fails
git add file
sync_fails
[[ $(git rev-parse main) == "$main_tip" ]]
[[ $(git rev-parse origin/main) == "$main_tip" ]]
git restore --staged file
git restore file

# In-progress operations and failed fetches cannot advance local branches.
print -r -- "$main_tip" > "$(git rev-parse --git-path MERGE_HEAD)"
sync_fails
rm -- "$(git rev-parse --git-path MERGE_HEAD)"
git remote set-url origin "$scratch/missing.git"
sync_fails
[[ $(git rev-parse main) == "$main_tip" ]]
git remote set-url origin "$scratch/remote.git"

# Detached HEAD remains detached while local branches are synchronized.
git switch -q --detach
sync_ok
[[ $(git rev-parse HEAD) == "$main_tip" ]]
! git symbolic-ref -q HEAD || exit 1
[[ $(git rev-parse main) == $(git rev-parse origin/main) ]]
[[ $(git rev-parse linked) == $(git rev-parse origin/main) ]]

print -- 'gsync integration checks passed.'
