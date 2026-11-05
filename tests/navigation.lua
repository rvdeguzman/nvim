-- Isolated routing tests: never send commands to a real multiplexer.
vim.env.TMUX = nil
vim.env.REX_SESSION = nil
local specs = dofile("lua/plugins/tmux.lua")
local lazy = vim.fn.stdpath("data") .. "/lazy/"
for _, spec in ipairs(specs) do
  spec.init()
  local name = spec[1]:match("[^/]+$")
  local dir = lazy .. name
  assert(vim.fn.isdirectory(dir) == 1, "Run make install-navigators first (" .. name .. ")")
  vim.opt.runtimepath:append(dir)
end
vim.cmd.runtime("plugin/tmux_navigator.vim")
vim.cmd.runtime("plugin/rex-navigator.lua")
assert(vim.fn.maparg("<C-h>", "n") == "", "Plugins must not install default mappings")
dofile("lua/config/keymaps.lua")

local function press(key)
  local mapping = vim.fn.maparg("<C-" .. key .. ">", "n", false, true)
  assert(type(mapping.callback) == "function")
  mapping.callback()
end

-- Plain Neovim goes through rex-navigator, which only moves between splits.
vim.cmd("vsplit")
vim.cmd("wincmd h")
local left = vim.api.nvim_get_current_win()
press("l")
assert(vim.api.nvim_get_current_win() ~= left)
press("h")
assert(vim.api.nvim_get_current_win() == left)

-- Stub both plugins' commands to observe which one each key routes to.
local routed = {}
for _, dir in ipairs({ "Left", "Down", "Up", "Right" }) do
  for _, prefix in ipairs({ "TmuxNavigate", "RexNavigate" }) do
    local command = prefix .. dir
    assert(vim.fn.exists(":" .. command) == 2, command .. " missing")
    vim.api.nvim_create_user_command(command, function()
      routed[#routed + 1] = command
    end, { force = true })
  end
end
local keys = { h = "Left", j = "Down", k = "Up", l = "Right" }
for key, dir in pairs(keys) do
  press(key)
  assert(routed[#routed] == "RexNavigate" .. dir, "outside tmux: " .. tostring(routed[#routed]))
end
vim.env.TMUX = "/test-only/socket,1,0"
vim.env.REX_SESSION = "session:test-only"
for key, dir in pairs(keys) do
  press(key)
  assert(routed[#routed] == "TmuxNavigate" .. dir, "tmux inside Rex: " .. tostring(routed[#routed]))
end
print("PASS: no default mappings, split movement, Rex routing, tmux priority")
