---
name: cleanup
description: Clean up after a PR is merged by updating the default branch, deleting the merged branch, and removing the worktree
---

Clean up after the current branch's PR has been merged.

## Steps

1. Confirm the PR is merged with `gh pr view --json state,headRefName`. If it is not merged, stop and tell the user
2. If this session is in a worktree created by `EnterWorktree`, leave it with `ExitWorktree` using `action: "remove"` and `discard_changes: true`. For any other worktree, run `git worktree remove <path>`
3. Switch to the default branch and pull the latest changes
4. Delete the merged local branch with `git branch -D`, and delete the remote branch if it still exists

## Notes

- Never discard unmerged work. If the worktree has uncommitted changes or commits not included in the merged PR, use `action: "keep"` and ask the user
