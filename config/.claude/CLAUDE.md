# CLAUDE.md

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

## Google Workspace

- Use the `gws` command for Google Workspace (Gmail, Google Calendar, etc.), not the claude.ai connectors

## Development

- Prefer existing solutions (code in the repository, library and framework APIs) over writing your own
- Follow TDD by default:
  1. Write only the tests first, based on the expected inputs and outputs, run them, and confirm they fail
  2. Commit once the tests are confirmed correct
  3. Implement until all tests pass, without changing the tests
