.PHONY: install-tmux-navigator test-navigation install-undotree test-undotree

install-undotree:
	nvim --headless "+lua require('lazy').install({ plugins = { 'undotree' }, wait = true, show = false })" +qa

test-undotree:
	nvim --headless "+lua dofile('tests/undotree.lua')"

install-tmux-navigator:
	nvim --headless "+lua require('lazy').install({ plugins = { 'vim-tmux-navigator' }, wait = true, show = false })" +qa

test-navigation:
	nvim --headless -u NONE -l tests/navigation.lua
	nvim --headless "+lua local ok, err = pcall(function() assert(vim.g.tmux_navigator_no_mappings == 1); assert(vim.fn.exists(':TmuxNavigateLeft') == 2); require('config.keymaps'); assert(vim.fn.maparg('<C-h>', 'n', false, true).desc == 'Navigate left (vim/herdr/tmux)') end); if not ok then print(err); vim.cmd('cquit 1') end" +qa
