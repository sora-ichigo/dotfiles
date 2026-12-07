---
name: fix-ci
description: Check that CI and Devin Review pass on the current PR, and keep fixing and pushing until they do
---

Check CI and Devin Review on the current branch's PR. If either fails, find the cause, fix it, push, and check again.

## Steps

1. Check CI with `gh pr checks` and Devin Review comments (see below)
2. If CI passes and Devin Review has no Red findings, report success and stop
3. Otherwise, repeat up to 5 times:
   1. Find the cause. For CI, read `gh run view <run-id> --log-failed`
   2. Make the smallest fix for that cause
   3. Commit and push following the `commit-push` skill
   4. Wait for CI with `gh pr checks --watch --fail-fast` (5 minute timeout) and for Devin to re-review (5–10 minutes after the push)
   5. Report briefly what failed and what you fixed
4. If it still fails after 5 attempts, report the situation and ask the user

## Devin Review

Devin Review posts as `devin-ai-integration[bot]`.

```bash
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner)
PR_NUM=$(gh pr view --json number -q .number)
gh api "repos/${REPO}/pulls/${PR_NUM}/comments" | jq '[.[] | select(.user.login == "devin-ai-integration[bot]")] | .[] | {path: .path, line: .line, body: .body}'
gh api "repos/${REPO}/issues/${PR_NUM}/comments" | jq '[.[] | select(.user.login == "devin-ai-integration[bot]")] | .[] | {body: .body}'
```

Severity is shown by emoji:

- 🔴 Red: likely bug. Must fix
- 🟡 Yellow: potential risk. Fix only when it is clearly a bug or serious problem, and skip style or preference issues
- ⚪ Gray: FYI. Ignore

Skip findings that are clearly wrong, such as false positives from missing context.
