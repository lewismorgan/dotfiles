---
name: review-comments
description: Triage the unresolved review comments on a pull request (Copilot or human), decide which are real issues, fix the ones the user approves, then reply on each thread and resolve it. Use when asked to check, address or look at PR review or Copilot comments.
argument-hint: '[PR number] [fix]'
---

Address review comments on a PR. Arguments: `$ARGUMENTS` (a PR number, defaulting to the current branch's PR; the word `fix` means fix the real ones without asking first).

## 1. Find the PR and its open threads

- `gh pr view [<number>] --json number,url,headRefName,body`. Stop if there is no PR.
- Get unresolved threads (covers Copilot and humans):

```sh
gh api graphql -f query='
query($owner:String!,$repo:String!,$n:Int!){
  repository(owner:$owner,name:$repo){
    pullRequest(number:$n){
      reviewThreads(first:100){
        nodes{ id isResolved isOutdated path line
          comments(first:20){ nodes{ databaseId author{login} body } } }
      }
    }
  }
}' -F owner=<owner> -F repo=<repo> -F n=<number>
```

Keep only `isResolved: false`. Use `gh repo view --json owner,name` for owner and repo.

## 2. Classify each thread

Read the code each thread points at (and the current diff, since the thread may be outdated). Classify:

- **Real**: a genuine bug, risk or convention break.
- **False positive**: the reviewer is wrong or missed context. Say why in one line.
- **Nit / preference**: valid but optional; note whether it fits the repo's conventions in CLAUDE.md/AGENTS.md.

Present a table: thread, file:line, reviewer, classification, one-line reason, proposed action.

## 3. Decide

Unless the arguments include `fix`, stop here and ask which threads to fix. Never act on a comment just because a reviewer wrote it; the user decides, and their stated preferences beat the reviewer's.

## 4. Fix

Make the smallest change for each approved thread. Run the repo's check (the command in CLAUDE.md/AGENTS.md, else `task check` or `pnpm check`). Commit with a Conventional Commit and push to the PR branch, only if the user has asked to commit and push (the `fix` argument or an earlier instruction counts). Prefer rebase over merge commits when updating the branch.

## 5. Reply and resolve

For every thread you handled, including the ones you declined:

1. Reply on the thread with what changed (and the commit), or why it was left as is:
   `gh api repos/<owner>/<repo>/pulls/<n>/comments/<first-comment-databaseId>/replies -f body='...'`
2. Resolve it:
   `gh api graphql -f query='mutation($id:ID!){resolveReviewThread(input:{threadId:$id}){thread{isResolved}}}' -f id=<thread id>`

Never resolve a thread without a reply. Leave threads the user hasn't decided on open.

## 6. PR checklist

If the PR body has a test or verification checklist and the work you did covers an item, tick it (`gh pr edit <n> --body-file <file>`, editing a copy of the current body). Tick only what was actually run.

## 7. Report

Say how many threads were fixed, declined and left open, and the commit and CI state if you pushed.
