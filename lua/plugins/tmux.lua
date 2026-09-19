return {
  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
    init = function()
      -- config/keymaps.lua owns the shared Herdr/tmux navigation keys.
      vim.g.tmux_navigator_no_mappings = 1
    end,
  },
}
