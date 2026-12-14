---
name: pr
description: Commit finished work if asked, push the current branch, open or update its pull request (stacked automatically with gh stack or on a parent PR), wait for CI, and report whether checks passed. Use only after the user has asked to open, make or push a PR, or to commit and ship. Runs in a sub-agent.
argument-hint: '[commit subject? + notes: what changed, what was tested, Fixes #n]'
context: fork
agent: general-purpose
model: sonnet
allowed-tools:
  - Bash(git status *)
  - Bash(git fetch *)
  - Bash(git log *)
  - Bash(git diff *)
  - Bash(git add *)
  - Bash(git commit *)
  - Bash(git branch *)
  - Bash(git merge-base *)
  - Bash(git rev-list *)
  - Bash(git push -u origin *)
  - Bash(gh pr list *)
  - Bash(gh pr view *)
  - Bash(gh pr create *)
  - Bash(gh pr edit *)
  - Bash(gh pr checks *)
  - Bash(gh stack *)
  - Bash(gh run view *)
  - Bash(gh repo view *)
  - Bash(task check*)
  - Bash(pnpm check)
  - Bash(cargo clippy*)
  - Bash(cargo test*)
---

Ship the current branch as a pull request and report its CI result to the agent that called you. You can't see that agent's conversation. Everything you know comes from git, GitHub, the repo's docs and these notes:

<notes>$ARGUMENTS</notes>

## Limits

Never merge (`gh pr merge`, `gh stack merge`), never force-push, never edit source or fix failing checks, never rewrite published commits. If a rebase, sync or push reports a conflict or rejection, stop and report it.

## 1. Repo rules first

Read `CLAUDE.md` and `AGENTS.md` (and what they import) for the base branch, the check command, branch naming, PR template and stack rules. Anything they say overrides the defaults below.

## 2. Preflight

- `git status -sb`. Stop if on the default branch (`main`/`develop`) or a detached HEAD.
- `git fetch origin`. Find the default base: `develop` if `origin/develop` exists, else the repo default (`gh repo view --json defaultBranchRef`).
- `git log --oneline origin/<base>..HEAD`. Stop if there are no commits and the notes don't ask for a commit.

## 3. Commit (only if the notes ask for it)

Review `git status` and `git diff`. Stage only files that belong to this change, never `.env*` or `.claude/settings.local.json`. Stop and report if the diff holds secrets or files that clearly don't belong. Commit with a Conventional Commit (`type(scope): imperative lower-case summary`, 72 characters at most) and end the message with the attribution line your instructions give for commits. Uncommitted changes that weren't asked for don't ship; list them in the report.

## 4. Check

Run the repo's gate: the one named in CLAUDE.md/AGENTS.md, else `task check` if a Taskfile exists, else `pnpm check`, else `cargo clippy --workspace --all-targets -- -D warnings` and `cargo test --workspace`. If it fails, stop and report the failing output.

## 5. Base and stack

- If `gh stack view --json` succeeds, the branch is in a stack: `gh stack submit --auto --open` pushes every branch and creates missing PRs. Then continue at step 6 for any new PR.
- Otherwise find a **parent PR**: `gh pr list --state open --limit 50 --json number,headRefName,baseRefName,url`. A PR is a parent if `git merge-base --is-ancestor origin/<headRefName> HEAD` succeeds and `git rev-list --count origin/<base>..origin/<headRefName>` is above 0. With several, take the one with the fewest commits in `origin/<headRefName>..HEAD`. The PR base is the parent's branch; with no parent it is the default base.
- If an open PR's branch shares commits with yours but is not an ancestor, stop and report that the branch needs a rebase.

## 6. Push and open the PR

`git push -u origin <branch>`. If this branch already has an open PR, keep its title and body, except to add a missing `Fixes #<n>` line (`gh pr edit <n> --body-file <file>`). Otherwise write the body to a temp file and run `gh pr create --base <base> --head <branch> --title <title> --body-file <file>`. If the repo has a PR template, follow it.

- **Title:** Conventional Commits, `type(scope): imperative summary`, 72 characters at most. For a squash-merged repo it becomes the commit message.
- **Body:** from `git log` and `git diff origin/<base>...HEAD`, so a stacked PR describes only its own layer. Sections: `## Changes`, `## Testing`, and `## Check before merging` only for a real risk or manual step. A stacked PR starts with `Stacked on #<parent>.`
- **Issues:** if the notes or commits say the PR fixes an issue, put `Fixes #<n>` on its own line, one per issue. Use `Refs #<n>` for related ones.
- **Testing:** list only what the notes or commits say was run, else "Not run locally; see CI."
- End the body with the attribution line your instructions give for pull requests.

On a GitHub 5xx error, check `gh pr list --head <branch>` before retrying so you don't create a duplicate.

## 7. Wait for checks

`gh pr checks <number> --watch --interval 20` with a 600000 ms timeout.

- "no checks reported" just after pushing means they haven't registered yet. Retry for up to 2 minutes.
- Some jobs (e2e) start late, for example after a deployment. When the watch exits, run `gh pr checks <number>` once more and watch again if anything is pending.
- Skipped is not a failure.
- Stop waiting after 20 minutes and report PENDING.

For each failed check, get the cause with `gh run view <run-id> --log-failed`.

## 8. Report

Your final message goes to the calling agent:

```
RESULT: PASSED | FAILED | PENDING | BLOCKED
PR: <url> (base: <branch>, stacked on #<n> if so)
CHECKS: <passed> passed, <failed> failed, <skipped> skipped, <pending> pending
COMMIT: <hash and subject, if you made one>
FAILURES: <check name: the relevant error lines, run URL>
NOTES: <uncommitted files, blockers, anything the caller must act on>
```

Omit `COMMIT`, `FAILURES` and `NOTES` when empty. Report PASSED only if every check finished and none failed.
