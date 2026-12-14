rex.bind("ctrl+t>v", "pane.split.right")
rex.bind("ctrl+t>shift+\\", "pane.split.right")
rex.bind("ctrl+t>-", "pane.split.down")
rex.bind("ctrl+t>h", "pane.focus.left")
rex.bind("ctrl+t>j", "pane.focus.down")
rex.bind("ctrl+t>k", "pane.focus.up")
rex.bind("ctrl+t>l", "pane.focus.right")

rex.action{
  name = "open_repo",
  title = "Open Repository…",
  run = function(ctx)
    return rex.session.new_layer{
      session_id = ctx.session_id,
      bounds = { 0.2, 0.15, 0.6, 0.7 },
      focus = true,
      layout = rex.layout.block{
        flavor = "com.superlogical.terminal.shell",
        options = {
          command = { "sh", "-c", 'exec "$HOME/.config/rex/open_repo.sh"' },
          interactive = true,
          env = { REX_CLIENT = ctx.client_id },
        },
      },
    }
  end,
}
rex.bind("ctrl+t>shift+t", "open_repo")
