-- Keymaps are automatically loaded on the VeryLazy event.
-- LazyVim defaults still apply; these restore the old Kickstart muscle memory.
local map = vim.keymap.set

-- Disable LazyVim's Space-u UI shortcuts for now; reserve it for Undotree.
-- Remove this block to restore the UI prefix, including lazy-loaded toggles.
local function disable_ui_prefix()
  local prefix = (vim.g.mapleader or "\\") .. "u"
  for _, mode in ipairs({ "n", "x" }) do
    for _, mapping in ipairs(vim.api.nvim_get_keymap(mode)) do
      if mapping.lhs:sub(1, #prefix) == prefix and #mapping.lhs > #prefix then
        vim.keymap.del(mode, mapping.lhs)
      end
    end
  end
end
disable_ui_prefix()
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("UndotreeUiPrefix", { clear = true }),
  pattern = "LazyLoad",
  callback = disable_ui_prefix,
})
map("n", "<leader>u", "<cmd>UndotreeToggle<CR>", { desc = "Toggle Undotree", nowait = true })

map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
map("n", "<C-q>", "<cmd>qa!<CR>", { desc = "Quit all" })

map("n", "<leader>wv", "<cmd>vsplit<CR>", { desc = "Vertical split" })
map("n", "<leader>wh", "<cmd>split<CR>", { desc = "Horizontal split" })
map("n", "<leader>wd", "<cmd>close<CR>", { desc = "Close window" })

map({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from system clipboard" })

map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Telescope muscle memory backed by Snacks.
map("n", "<leader><leader>", function()
  Snacks.picker.files()
end, { desc = "Find files" })

map("n", "<leader>,", function()
  Snacks.picker.grep({ icons = { ui = { live = "" } } })
end, { desc = "Grep" })

map("n", "<leader>.", function()
  Snacks.picker.recent()
end, { desc = "Recent files" })

map("n", "<leader>/", function()
  Snacks.picker.lines()
end, { desc = "Buffer lines" })

map("n", "<leader>sn", function()
  Snacks.picker.files({ cwd = vim.fn.stdpath("config") })
end, { desc = "Find config files" })

map("n", "<leader>ss", function()
  Snacks.picker.lsp_symbols()
end, { desc = "LSP symbols" })

map("n", "<leader>sW", function()
  Snacks.picker.lsp_workspace_symbols()
end, { desc = "LSP workspace symbols" })

-- vim-herdr-navigation (vendored from paulbkim-dev/vim-herdr-navigation
-- editor/nvim.lua): <C-h/j/k/l> moves between splits and across pane edges.
-- Herdr takes priority; outside Herdr, vim-tmux-navigator handles tmux.
local function herdr_nav(wincmd, dir)
  local prev = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. wincmd)
  if vim.api.nvim_get_current_win() ~= prev then
    return -- moved within Neovim
  end
  if vim.env.HERDR_PANE_ID and vim.env.HERDR_PANE_ID ~= "" then
    local herdr = vim.env.HERDR_BIN_PATH
    if herdr == nil or herdr == "" then
      herdr = "herdr"
    end
    vim.fn.system({ herdr, "pane", "focus", "--direction", dir, "--current" })
  end
end

for key, nav in pairs({
  ["<C-h>"] = { "h", "left", "TmuxNavigateLeft" },
  ["<C-j>"] = { "j", "down", "TmuxNavigateDown" },
  ["<C-k>"] = { "k", "up", "TmuxNavigateUp" },
  ["<C-l>"] = { "l", "right", "TmuxNavigateRight" },
}) do
  map("n", key, function()
    local in_herdr = vim.env.HERDR_PANE_ID and vim.env.HERDR_PANE_ID ~= ""
    if not in_herdr and vim.env.TMUX and vim.env.TMUX ~= "" then
      vim.cmd(nav[3])
    else
      herdr_nav(nav[1], nav[2])
    end
  end, { desc = "Navigate " .. nav[2] .. " (vim/herdr/tmux)" })
end
