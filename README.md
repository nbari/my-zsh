# my-zsh
my zsh dotfiles

`pyclean` recursively removes Python `__pycache__` directories under the current directory.

## Sync Git branches

Run `gsync` inside a repository to fetch all remotes and fast-forward every local
branch that has a configured upstream, including `main`, `develop`, and `sandbox`.
It keeps your current branch checked out and never pushes, rebases, or creates
merge commits. Commit and push on one computer, then run `gsync` on the other.

- Commit or stash uncommitted changes, including untracked files, before running it.
- Branches with local commits ahead of their upstream are preserved and reported.
- Diverged branches, missing upstream refs, and branches needing updates in another
  worktree are skipped and reported; the command returns a nonzero status.
  Other branches can still be updated, so check the output.
- Branches without an upstream are skipped. Set one with
  `git branch --set-upstream-to=origin/develop develop`, for example.
- Remote branches without a local branch are fetched; use `git switch --track
  origin/branch-name` to start working on one.

## Git history

- `gl`: local branch history with local branch and HEAD labels, from the last week.
- `gla`: history across all refs, including remote branches, tags, and stash, from the last week.
- Add `-a` to either command to remove the time limit: `gl -a` or `gla -a`.
- Other `git log` arguments pass through, for example `gl -a -n 30`.

`gl` includes `main`, `develop`, and `sandbox` when they exist locally, along with
any other local branches. To focus strictly on those three branches, use
`git log --graph --oneline --decorate main develop sandbox`.

## slick
`my-zsh` now only sets `SLICK_PROMPT_*` customizations. Load `slick` separately so the prompt integration stays synced with upstream.

Example with `zinit`:

```zsh
zinit load nbari/my-zsh
zinit light nbari/slick
```
