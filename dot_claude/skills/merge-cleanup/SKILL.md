---
name: merge-cleanup
description: After a pull request has merged, sync the default branch, delete merged local and remote branches (squash merges included), prune worktrees, and watch CI on the default branch. Use when the user says a PR is merged and asks to clean up branches, sync main or watch e2e.
argument-hint: '[PR number or branch]'
---

Clean up after a merged PR. Arguments: `$ARGUMENTS` (a PR number or branch; default is the current branch's PR, or all branches with merged PRs).

## 1. Confirm the merge

`gh pr view <n|branch> --json state,mergedAt,headRefName,baseRefName`. Stop if the state is not `MERGED`, and say so. Never merge anything yourself.

## 2. Sync the default branch

If a worktree or the current checkout has uncommitted changes, stop and ask. Otherwise:

```sh
git fetch --prune origin
git switch <default>        # develop or main, whichever the PR targeted / the repo uses
git pull --rebase
```

## 3. Delete merged branches

Squash merges leave branches that `git branch --merged` doesn't catch, so ask GitHub:

- For each local branch other than the default: `gh pr list --state merged --head <branch> --json number --limit 1`. Merged PR found: delete it locally with `git branch -D <branch>`, and on origin with `git push origin --delete <branch>` if `git ls-remote --heads origin <branch>` still shows it.
- A branch with no merged PR (open PR, no PR, or unpushed commits) is **never** deleted. List those in the report and leave them.
- Never delete `main`, `develop` or the current branch.

## 4. Worktrees

`git worktree list`. For a worktree on a merged branch, remove it with `git worktree remove <path>` (ask first if it is dirty, never `--force` without asking), then `git worktree prune`. Leave worktrees on unmerged branches alone, since another session may be using them.

## 5. Watch CI on the default branch

`gh run list --branch <default> --limit 5`. For anything in progress, `gh run watch <id>` (with a 20 minute cap). Report e2e and deploy results; for a failure show `gh run view <id> --log-failed` output.

## 6. Report

List branches and worktrees deleted, branches kept and why, the default branch's new head, and the CI result.
