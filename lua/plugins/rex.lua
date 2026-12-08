-- Comment lines or selections like a code review, then send them to the coding
-- agent in the same Rex session (<leader>ac comment, <leader>as send, <leader>ai ref).
return {
  {
    "rawnly/rex.nvim",
    cond = vim.env.REX_SESSION ~= nil,
    opts = {},
  },
}
