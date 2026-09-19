-- Isolated routing tests: never send commands to a real multiplexer.
vim.env.TMUX = nil
vim.env.HERDR_PANE_ID = nil
local spec = dofile("lua/plugins/tmux.lua")[1]
spec.init()
assert(vim.g.tmux_navigator_no_mappings == 1)
local plugin = vim.fn.stdpath("data") .. "/lazy/vim-tmux-navigator/plugin/tmux_navigator.vim"
assert(vim.fn.filereadable(plugin) == 1, "Run make install-tmux-navigator first")
vim.cmd.source(plugin)
assert(vim.fn.maparg("<C-h>", "n") == "", "Plugin must not install default mappings")
dofile("lua/config/keymaps.lua")

local directions = {
  h = { "Left", "left" },
  j = { "Down", "down" },
  k = { "Up", "up" },
  l = { "Right", "right" },
}
local calls = {}
vim.fn.system = function(argv)
  calls[#calls + 1] = argv
  return ""
end
local function press(key)
  local mapping = vim.fn.maparg("<C-" .. key .. ">", "n", false, true)
  assert(type(mapping.callback) == "function")
  mapping.callback()
end

-- Plain Neovim: move between splits; at an edge do not call a multiplexer.
vim.cmd("vsplit")
vim.cmd("wincmd h")
local left = vim.api.nvim_get_current_win()
press("l")
assert(vim.api.nvim_get_current_win() ~= left)
press("h")
assert(vim.api.nvim_get_current_win() == left)
vim.cmd("only")
for key in pairs(directions) do
  press(key)
end
assert(#calls == 0)

-- Confirm real plugin commands exist, then stub only their external routing.
local tmux_calls = {}
for _, dir in pairs(directions) do
  local command = "TmuxNavigate" .. dir[1]
  assert(vim.fn.exists(":" .. command) == 2, command .. " missing")
  vim.api.nvim_create_user_command(command, function()
    tmux_calls[#tmux_calls + 1] = command
  end, { force = true })
end
vim.env.TMUX = "/test-only/socket,1,0"
for key, dir in pairs(directions) do
  press(key)
  assert(tmux_calls[#tmux_calls] == "TmuxNavigate" .. dir[1])
end
assert(#tmux_calls == 4 and #calls == 0)

-- Even when both environment variables exist, Herdr has priority.
vim.env.HERDR_PANE_ID = "test-only-pane"
vim.env.HERDR_BIN_PATH = "/test-only/herdr"
for key, dir in pairs(directions) do
  press(key)
  assert(vim.deep_equal(calls[#calls], {
    "/test-only/herdr", "pane", "focus", "--direction", dir[2], "--current",
  }))
end
assert(#calls == 4 and #tmux_calls == 4)
vim.cmd("vsplit")
vim.cmd("wincmd h")
left = vim.api.nvim_get_current_win()
press("l")
assert(vim.api.nvim_get_current_win() ~= left)
assert(#calls == 4, "Internal split movement must not call Herdr")
print("PASS: plugin commands, plain Neovim, tmux routing, Herdr priority, split movement")
