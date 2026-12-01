-- Starts the plugin with default settings.
-- Calling require("tmux-nvim-project").setup({ ... }) later replaces them.
if vim.g.loaded_tmux_nvim_project then
	return
end
vim.g.loaded_tmux_nvim_project = true

require("tmux-nvim-project").setup()
