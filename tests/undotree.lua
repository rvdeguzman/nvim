-- Exercise the real startup mappings and command-triggered lazy loading.
vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
vim.schedule(function()
  local ok, err = pcall(function()
    local mapping = vim.fn.maparg("<leader>u", "n", false, true)
    assert(mapping.rhs == "<cmd>UndotreeToggle<CR>", "Undotree toggle mapping missing")
    assert(mapping.nowait == 1, "Undotree should toggle immediately")
    assert(vim.o.undofile, "Persistent undo should remain enabled")

    local function assert_no_ui_shortcuts()
      local prefix = vim.g.mapleader .. "u"
      for _, mode in ipairs({ "n", "x" }) do
        for _, key in ipairs(vim.api.nvim_get_keymap(mode)) do
          assert(not (key.lhs:sub(1, #prefix) == prefix and #key.lhs > #prefix), key.lhs)
        end
      end
    end
    assert_no_ui_shortcuts()
    -- A plugin loaded later must not reclaim the UI prefix.
    vim.keymap.set("n", "<leader>uG", function() end)
    vim.api.nvim_exec_autocmds("User", { pattern = "LazyLoad", data = "test" })
    assert_no_ui_shortcuts()

    vim.cmd.UndotreeToggle()
    assert(vim.g.loaded_undotree == 1, "Undotree did not load")
    assert(vim.fn["undotree#UndotreeIsVisible"]() == 1, "Undotree did not open")
    vim.cmd.UndotreeToggle()
    assert(vim.fn["undotree#UndotreeIsVisible"]() == 0, "Undotree did not close")
    -- lazy.nvim emits LazyLoad on the next scheduled tick.
    local settled = false
    vim.schedule(function()
      settled = true
    end)
    assert(vim.wait(1000, function()
      return settled
    end), "LazyLoad events did not settle")
    assert_no_ui_shortcuts()
  end)
  if not ok then
    print(err)
    vim.cmd("cquit 1")
  else
    print("Undotree tests passed")
    vim.cmd("qa!")
  end
end)
