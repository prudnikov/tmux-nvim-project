#!/usr/bin/env bash
# tmux side of tmux-nvim-project.
# Names Neovim tabs "nvim <project folder>", using the folder Neovim reports in @nvim_project.

# Reads a global tmux option, or prints the default when it is not set
get_option() {
	local option_name="$1"
	local default_value="$2"
	local value
	value="$(tmux show-option -gqv "$option_name")"
	echo "${value:-$default_value}"
}

tab_name_enabled="$(get_option @nvim_project_tab_name on)"
folder_style="$(get_option @nvim_project_style path)"

# Users who build their own tab names can turn this off and use #{@nvim_project} themselves
if [ "$tab_name_enabled" != "on" ]; then
	exit 0
fi

if [ "$folder_style" = "name" ]; then
	reported_folder="#{b:@nvim_project}"
	working_folder="#{b:pane_current_path}"
else
	reported_folder="#{@nvim_project}"
	working_folder="#{s|^$HOME|~|:pane_current_path}"
fi

# Without the Neovim side installed, fall back to Neovim's working folder
project_folder="#{?#{@nvim_project},${reported_folder},${working_folder}}"
tab_name="#{?#{==:#{pane_current_command},nvim},nvim ${project_folder},#{pane_current_command}}"

tmux set-option -g automatic-rename on
tmux set-option -g automatic-rename-format "#{?pane_in_mode,[tmux],${tab_name}}#{?pane_dead,[dead],}"
