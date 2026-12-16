.PHONY: nix
nix:
	./install.sh

.PHONY: brew
brew:
	brew bundle --file=Brewfile

.PHONY: obsidian
obsidian:
	./obsidian.sh

.PHONY: test
test:
	bash bootstrap_test.sh
	bash obsidian_test.sh
	bash tests/config_test.sh
	bash config/.claude/statusline_test.sh
	bash config/.claude/notify_test.sh
	bash config/.config/sketchybar/plugins/aerospace_test.sh
	bash config/.config/sketchybar/plugins/chip_test.sh
	bash config/.config/aerospace/arrange_test.sh
	bash config/.config/aerospace/place_slack_test.sh

CLAUDE_SETTINGS := config/.claude/settings.json
CLAUDE_MCP := config/.claude/mcp.json
SECRETS_CONFIG := config/secrets.json

# secrets.json の 1Password 参照パスから実際の値を取得し、~/.secrets に環境変数として書き出す
# .zshrc から source されるため、すべてのディレクトリで有効になる
.PHONY: secrets
secrets:
	@echo "Fetching secrets from 1Password..."
	@jq -r 'to_entries[] | "export \(.key)=\"$$(op read \"\(.value)\")\"" ' $(SECRETS_CONFIG) | while read line; do \
		eval "echo $$line"; \
	done > ~/.secrets
	@echo "Secrets written to ~/.secrets"

# settings.json と mcp.json の定義に基づき、Claude Code のプラグインと MCP サーバーをセットアップする
# 注意: claude mcp add は同名の MCP が既に登録されているとスキップされる
#       mcp.json の設定を変更した場合は、先に `claude mcp remove <name>` で削除してから再実行すること
.PHONY: claude-code
claude-code:
	@jq -r '.extraKnownMarketplaces | to_entries[] | .value.source.repo' $(CLAUDE_SETTINGS) | while read repo; do \
		claude plugin marketplace add "$$repo" 2>/dev/null || true; \
	done
	@jq -r '.enabledPlugins | to_entries[] | select(.value == true) | .key' $(CLAUDE_SETTINGS) | while read plugin; do \
		claude plugin install "$$plugin" 2>/dev/null || true; \
	done
	@jq -r '.mcpServers | to_entries[] | select(.value | has("command")) | "\(.key) \(.value.command) \(.value.args | join(" "))"' $(CLAUDE_MCP) | while read name cmd args; do \
		claude mcp add "$$name" --scope user -- $$cmd $$args 2>/dev/null || true; \
	done
	@jq -r '.mcpServers | to_entries[] | select(.value.type == "http") | "\(.key) \(.value.url) \(.value.headers // {} | to_entries | map("-H \"\(.key): \(.value)\"") | join(" "))"' $(CLAUDE_MCP) | while read name url headers; do \
		eval claude mcp add "$$name" --transport http --scope user "$$url" $$headers 2>/dev/null || true; \
	done
