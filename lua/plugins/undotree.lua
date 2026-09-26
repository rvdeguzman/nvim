return {
  {
    "mbbill/undotree",
    cmd = "UndotreeToggle",
  },
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      -- Space-u is an action now, not LazyVim's UI group.
      opts.spec = vim.tbl_filter(function(spec)
        return spec[1] ~= "<leader>u"
      end, opts.spec or {})
    end,
  },
}
