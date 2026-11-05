-- config/keymaps.lua owns <C-h/j/k/l> and routes to one of these.
return {
  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
    end,
  },
  {
    "rvdeguzman/rex-navigator.nvim",
    lazy = false,
    init = function()
      vim.g.rex_navigator_no_mappings = 1
    end,
  },
}
