.PHONY: install-navigators test-navigation install-undotree test-undotree

install-undotree:
	nvim --headless "+lua require('lazy').install({ plugins = { 'undotree' }, wait = true, show = false })" +qa

test-undotree:
	nvim --headless "+lua dofile('tests/undotree.lua')"

install-navigators:
	nvim --headless "+lua require('lazy').install({ plugins = { 'vim-tmux-navigator', 'rex-navigator.nvim' }, wait = true, show = false })" +qa

test-navigation:
	nvim --headless -u NONE -l tests/navigation.lua
	nvim --headless "+lua local ok, err = pcall(function() assert(vim.g.tmux_navigator_no_mappings == 1); assert(vim.g.rex_navigator_no_mappings == 1); assert(vim.fn.exists(':TmuxNavigateLeft') == 2); assert(vim.fn.exists(':RexNavigateLeft') == 2); require('config.keymaps'); assert(vim.fn.maparg('<C-h>', 'n', false, true).desc == 'Navigate left (vim/tmux/rex)') end); if not ok then print(err); vim.cmd('cquit 1') end" +qa
