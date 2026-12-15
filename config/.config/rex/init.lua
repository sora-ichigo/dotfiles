rex.bind("ctrl+t>v", "pane.split.right")
rex.bind("ctrl+t>shift+\\", "pane.split.right")
rex.bind("ctrl+t>-", "pane.split.down")
rex.bind("ctrl+t>h", "pane.focus.left")
rex.bind("ctrl+t>j", "pane.focus.down")
rex.bind("ctrl+t>k", "pane.focus.up")
rex.bind("ctrl+t>l", "pane.focus.right")
rex.bind("ctrl+t>c", "client.tab.new")
rex.bind("ctrl+t>shift+l", "client.navigate.back")
rex.bind("ctrl+t>[", "pane.copy_mode.enter")

local home = os.getenv("HOME")
local path = home .. "/.local/share/aquaproj-aqua/bin:/opt/homebrew/bin:/usr/bin:/bin"

local function repositories()
  local result = rex.exec({ "ghq", "list", "-p" }, { env = { PATH = path } })
  local items = {}
  if result == nil or not result.ok then
    return items
  end
  for dir in result.stdout:gmatch("[^\n]+") do
    if not dir:find("-worktrees/", 1, true) then
      table.insert(items, {
        id = dir,
        title = dir:match("([^/]+)$"),
        subtitle = "~" .. dir:sub(#home + 1),
        icon = "folder",
      })
    end
  end
  return items
end

local function find_session(label)
  local result = rex.call("session.list")
  for _, session in ipairs(result and result.sessions or {}) do
    if session.label == label then
      return session.session_id
    end
  end
end

local function open_session(label, layout)
  local session = find_session(label)
  if session == nil then
    local created = rex.call("session.create", {
      label = label,
      initial_windows = { { layout = layout } },
    })
    session = created.session_id
  end
  rex.client.queue("session.select", { session_id = session })
end

rex.action{
  name = "open_repo",
  title = "Open Repository…",
  run = function(ctx)
    local dir = rex.ui.pick{
      title = "Open Repository",
      placeholder = "Filter repositories",
      items = repositories(),
    }
    if dir == nil then
      return
    end
    local label = dir:match("([^/]+)$")
    open_session(label, rex.layout.block{
      flavor = "com.superlogical.terminal.shell",
      options = { cwd = dir },
    })
  end,
}
rex.bind("ctrl+t>shift+t", "open_repo")

local dotfiles = home .. "/ghq/github.com/sora-ichigo/dotfiles"

local function dashboard_pane(cwd, ...)
  return rex.layout.block{
    flavor = "com.superlogical.terminal.shell",
    options = {
      command = { ... },
      cwd = cwd,
      path_prepend = { home .. "/.local/bin", home .. "/.nix-profile/bin" },
    },
  }
end

rex.action{
  name = "open_dashboard",
  title = "Open Dashboard",
  run = function()
    open_session("dashboard", rex.layout.vertical(0.3,
      dashboard_pane(dotfiles, "claude", "agents"),
      rex.layout.horizontal(0.5, dashboard_pane(home, "gh-dash"), dashboard_pane(home, "btop"))
    ))
  end,
}
rex.bind("ctrl+t>shift+d", "open_dashboard")

rex.set("resume.trust.claude_agents", { command = { "claude", "agents" }, detect = true })
rex.set("resume.trust.gh_dash", { command = { "gh-dash" }, detect = true })
rex.set("resume.trust.btop", { command = { "btop" }, detect = true })
