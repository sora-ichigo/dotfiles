---
name: open-pr
description: Open the current branch's PR in the browser
allowed-tools: Bash(gh pr view:*)
disable-model-invocation: true
---

Opened the PR for the current branch in the browser.

Result: !`gh pr view --web 2>&1`

Report the result above in one line. If there is no PR, just say so and do not create one.
