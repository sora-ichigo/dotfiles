rex.bind("ctrl+t>v", "pane.split.right")
rex.bind("ctrl+t>shift+\\", "pane.split.right")
rex.bind("ctrl+t>-", "pane.split.down")
rex.bind("ctrl+t>h", "pane.focus.left")
rex.bind("ctrl+t>j", "pane.focus.down")
rex.bind("ctrl+t>k", "pane.focus.up")
rex.bind("ctrl+t>l", "pane.focus.right")
rex.bind("ctrl+t>c", "client.tab.new")
rex.bind("ctrl+t>shift+l", "client.navigate.back")
rex.bind("ctrl+t>z", "pane.zoom")
rex.bind("ctrl+t>[", "pane.copy_mode.enter")

local home = os.getenv("HOME")
local path = "/opt/homebrew/bin:/usr/local/bin:" .. home .. "/.local/share/aquaproj-aqua/bin:/usr/bin:/bin"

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
    local session = find_session(label)
    if session == nil then
      local created = rex.call("session.create", {
        label = label,
        initial_windows = {
          { layout = rex.layout.block{ flavor = "com.superlogical.terminal.shell", options = { cwd = dir } } },
        },
      })
      session = created.session_id
    end
    rex.client.queue("session.select", { session_id = session })
  end,
}
rex.bind("ctrl+t>shift+t", "open_repo")
