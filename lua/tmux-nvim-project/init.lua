-- Tells tmux which project folder Neovim is working in, so the tmux tab can show it.
-- The folder is the project root of the current file or folder (git root, package.json, ...).
-- tmux reads it from the pane option @nvim_project.

local M = {}

local TMUX_PROJECT_OPTION = "@nvim_project"
local AUGROUP_NAME = "tmux_nvim_project"

local default_config = {
	-- Files or folders that mark the root of a project, searched upward from the current file
	markers = { ".git", "package.json", "Cargo.toml", "pyproject.toml", "go.mod" },
}

local config = vim.deepcopy(default_config)
local last_sent_folder = nil

local function run_tmux(arguments)
	vim.system(vim.list_extend({ "tmux" }, arguments))
end

-- The project root above a file or folder. Without one, the folder itself (or the file's folder).
local function project_folder_for(path)
	local search_start = vim.fn.isdirectory(path) == 1 and path or vim.fs.dirname(path)
	local marker = vim.fs.find(config.markers, { upward = true, path = search_start })[1]
	return marker and vim.fs.dirname(marker) or search_start
end

-- The folder passed on the command line, as in `nvim ../other-project`, or nil
local function folder_from_command_line()
	local first_argument = vim.fn.argv(0)
	if first_argument == "" or vim.fn.isdirectory(first_argument) == 0 then
		return nil
	end
	return vim.fn.fnamemodify(first_argument, ":p:h")
end

local function current_project_folder(startup_folder)
	local buffer = vim.api.nvim_get_current_buf()
	local buffer_path = vim.api.nvim_buf_get_name(buffer)
	local is_file_or_folder = vim.bo[buffer].buftype == "" and buffer_path ~= ""
	if is_file_or_folder then
		return project_folder_for(buffer_path)
	end
	-- Side panels, pickers and terminals keep the folder of the last real file
	return last_sent_folder or startup_folder
end

--- Starts reporting the project folder to tmux. Safe to call more than once.
--- @param options? { markers?: string[] }
function M.setup(options)
	config = vim.tbl_deep_extend("force", vim.deepcopy(default_config), options or {})

	local tmux_pane = vim.env.TMUX_PANE
	if not tmux_pane then
		return
	end

	-- Used until a real file or folder is opened
	local startup_folder = project_folder_for(folder_from_command_line() or vim.fn.getcwd())
	last_sent_folder = nil

	local function send_folder_to_tmux()
		local folder = vim.fn.fnamemodify(current_project_folder(startup_folder), ":~")
		if folder == last_sent_folder then
			return
		end
		last_sent_folder = folder
		run_tmux({ "set-option", "-p", "-t", tmux_pane, TMUX_PROJECT_OPTION, folder })
	end

	local function clear_folder_in_tmux()
		run_tmux({ "set-option", "-p", "-u", "-t", tmux_pane, TMUX_PROJECT_OPTION })
	end

	local group = vim.api.nvim_create_augroup(AUGROUP_NAME, { clear = true })
	vim.api.nvim_create_autocmd({ "VimEnter", "BufEnter", "DirChanged", "FocusGained" }, {
		group = group,
		desc = "Show the project folder in the tmux tab",
		callback = send_folder_to_tmux,
	})
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		desc = "Remove the project folder from the tmux tab",
		callback = clear_folder_in_tmux,
	})

	-- When loaded after startup (for example lazily), report right away
	if vim.v.vim_did_enter == 1 then
		send_folder_to_tmux()
	end
end

return M
