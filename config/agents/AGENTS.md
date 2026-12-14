# AGENTS.md

## Conversation

- Always talk to the user in Japanese
- Keep responses, progress updates, and written deliverables (PR descriptions, reports, etc.) concise. Keep preambles and caveats short and spend words on the substance. Give only the key points unless asked for detail
- Delegate to subagents only for large pieces of work that can run independently in parallel
- When updating documents or Issue / PR comments, never append patch-style notes such as "追記）". Rewrite whatever contradicts the new state and delete what is no longer needed, so the whole text always reads as the latest version

## Code Style

- Never write code comments
- Remove unnecessary whitespace
- Always end new files with a trailing newline

## GitHub

- Use the `gh` command (GitHub CLI) for GitHub resources (repositories, issues, PRs, code, etc.), in preference to WebFetch or WebSearch
- Clone repositories only with `ghq get`, under `~/ghq/`. Never clone anywhere else. Look for existing clones under `~/ghq/` too
- After merging a PR, run the `cleanup` skill right away without asking

## Development

- Prefer existing solutions (code in the repository, library and framework APIs) over writing your own
- Follow TDD by default:
  1. Write only the tests first, based on the expected inputs and outputs, run them, and confirm they fail
  2. Commit once the tests are confirmed correct
  3. Implement until all tests pass, without changing the tests

## Rex

- When running inside Rex (`REX_BLOCK` is set), run long-running or noteworthy commands (tests, builds, dev servers, log tails, watchers) in a Rex split pane or tab instead of a background shell, so the user can watch them. Use the `rex` skill
  - Split beside your own pane with `rex split -b "$REX_BLOCK" --focus=false`, or open a tab with `rex window new NAME --focus=false` when the pane would get too narrow
  - Give each pane a `--label`, pass `--keep-open` when the user should read the result, and read output with `rex capture`
  - Close panes and tabs you opened yourself, without asking, as soon as you have read what you need from them. Keep only long-running processes the task still depends on, such as dev servers, and close those too when the task is done
