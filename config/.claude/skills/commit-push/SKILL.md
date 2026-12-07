---
name: commit-push
description: Commit and push the current changes, and create a PR if there is none
disable-model-invocation: true
---

Commit and push the current changes. Create a PR if the branch has none.

## Commit

- Stage only the files related to this work with `git add <files>`. Never use `git add .` or `git add -A`
- Follow Conventional Commits and the style of recent commits (`git log --oneline -5`)
- Write the description in Japanese, in one line, focused on the main change

## PR

If `gh pr view` finds no PR, create one with `gh pr create --assignee @me` and this body:

```markdown
## Why

- Background and problem. Always include the parent issue URL if there is one

## What

- Summary of the change. Nest bullets or add H3 headings for details if needed
```

- Write the body in Japanese and do not include an H1 title
- Focus on the why and what of the whole PR, not the history of changes within it
- Put purposes and background ("〜するため") in Why and what the change does in What
- Use full URLs (https://github.com/...) for issues and PRs, not `#<id>`
