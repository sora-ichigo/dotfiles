local function load_config(sessions)
  local actions, bindings, created, selected, settings = {}, {}, {}, {}, {}
  _G.rex = {
    set = function(key, value) settings[key] = value end,
    bind = function(key, name) bindings[key] = name end,
    action = function(action) actions[action.name] = action end,
    exec = function() return { ok = true, stdout = "/repos/foo\n/repos/foo-worktrees/bar\n" } end,
    call = function(method, args)
      if method == "session.list" then
        return { sessions = sessions }
      end
      assert(method == "session.create", method)
      table.insert(created, args)
      return { session_id = "session:new" }
    end,
    client = {
      queue = function(name, args)
        assert(name == "session.select", name)
        table.insert(selected, args.session_id)
      end,
    },
    ui = {
      pick = function(options)
        assert(#options.items == 1)
        return options.items[1].id
      end,
    },
    layout = {
      block = function(block) return { block = block } end,
      horizontal = function(ratio, a, b) return { direction = "horizontal", ratio = ratio, a, b } end,
      vertical = function(ratio, a, b) return { direction = "vertical", ratio = ratio, a, b } end,
    },
  }
  dofile((arg[0]:gsub("init_test%.lua$", "init.lua")))
  return actions, bindings, created, selected, settings
end

local function equal(actual, expected)
  assert(actual == expected, ("expected %s, got %s"):format(tostring(expected), tostring(actual)))
end

local function command(node)
  return table.concat(node.block.options.command, " ")
end

local actions, bindings, created, selected, settings = load_config({})
equal(bindings["ctrl+t>shift+d"], "open_dashboard")
actions.open_dashboard.run({})
equal(#created, 1)
equal(created[1].label, "dashboard")
local layout = created[1].initial_windows[1].layout
equal(layout.direction, "vertical")
equal(command(layout[1]), "claude agents")
equal(layout[1].block.options.cwd, os.getenv("HOME") .. "/ghq/github.com/sora-ichigo/dotfiles")
equal(layout[2].direction, "horizontal")
equal(command(layout[2][1]), "gh-dash")
equal(command(layout[2][2]), "btop")
equal(selected[1], "session:new")

local resumed = {}
for _, rule in pairs(settings) do
  if rule.detect then
    resumed[table.concat(rule.command, " ")] = true
  end
end
for _, node in ipairs({ layout[1], layout[2][1], layout[2][2] }) do
  assert(resumed[command(node)], command(node) .. " does not resume")
end

actions, bindings, created, selected = load_config({ { label = "dashboard", session_id = "session:old" } })
actions.open_dashboard.run({})
equal(#created, 0)
equal(selected[1], "session:old")

actions, bindings, created, selected = load_config({})
actions.open_repo.run({})
equal(created[1].label, "foo")
equal(created[1].initial_windows[1].layout.block.options.cwd, "/repos/foo")
equal(selected[1], "session:new")

actions, bindings, created, selected = load_config({ { label = "foo", session_id = "session:foo" } })
actions.open_repo.run({})
equal(#created, 0)
equal(selected[1], "session:foo")

print("ok - rex init.lua")
