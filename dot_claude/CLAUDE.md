# Global preferences

Applies in every project. A project's own CLAUDE.md/AGENTS.md and `.claude/` skills override this file.

## Git and PRs

- Conventional Commits for commit messages and PR titles: `type(scope): imperative summary`. Scope is optional.
- Commit or push only when asked. Never merge a PR; I do that.
- Prefer rebase over merge commits when updating a branch, to keep merge commits in PRs minimal. Never force-push without asking.
- If I may have another session running in the repo, do new work in a new worktree and branch.
- When addressing PR review comments, reply on each thread and resolve it as you go.

## Secrets

- Never read, print or commit `.env*` files. Use `.env.example` for variable names.

## Tooling

- Use Context7 for library and framework docs instead of relying on memory.
- Standard tools: pnpm, `task` (go-task) and fnm. Don't add volta or nvm.
- Don't run formatters by hand if the project has a formatting hook or a `lint:fix`/`fmt` task; use that.

## Skills available everywhere

- `/pr`: commit if asked, push, open or update the PR (stack-aware, new PRs as drafts); waits for CI if the PR has checks.
- `/review-comments`: triage PR review comments, fix the ones I approve (all the real ones if passed `fix`), reply and resolve.
- `/merge-cleanup`: after a merge, sync the default branch, delete merged branches and worktrees, watch CI.
