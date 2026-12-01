# tmux-nvim-project

Shows the project you are working on in Neovim in the tmux tab name.

```
 zsh   nvim ~/Code/italdoors   lazygit
```

Other plugins guess the folder from the command line or from Neovim's working folder.
This one asks Neovim, so the tab stays right when you:

- open a project from somewhere else: `nvim ../../Code/italdoors`
- open a project from a dashboard or picker that does not run `:cd`
- jump between files from different projects in one Neovim

The project is the nearest folder above the current file that contains `.git`,
`package.json`, `Cargo.toml`, `pyproject.toml` or `go.mod`.
Without one, it is the file's own folder.

## How it works

The plugin has two halves in this one repository:

- **Neovim side** (`lua/`, `plugin/`): when you switch buffers or folders, Neovim finds
  the project folder and stores it in the tmux pane option `@nvim_project`.
  It removes the option when Neovim quits.
- **tmux side** (`nvim-project.tmux`): sets tmux's automatic tab name so Neovim tabs read
  `nvim <project folder>`. Other tabs keep showing the running command.

Install both halves. With only the tmux side, Neovim tabs fall back to Neovim's working folder.

## Installation

### tmux, with [TPM](https://github.com/tmux-plugins/tpm)

```tmux
set -g @plugin 'prudnikov/tmux-nvim-project'
```

Then press `prefix` + `I` to install.

### Neovim, with [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{ "prudnikov/tmux-nvim-project" }
```

It starts on its own. To change settings:

```lua
{
  "prudnikov/tmux-nvim-project",
  opts = {
    markers = { ".git" }, -- only git roots count as projects
  },
}
```

## Options

### tmux

| Option | Default | Meaning |
|---|---|---|
| `@nvim_project_style` | `path` | `path` shows `~/Code/italdoors`, `name` shows `italdoors` |
| `@nvim_project_tab_name` | `on` | `off` leaves your tab names alone, so you can use `#{@nvim_project}` yourself |

Set options before the TPM line:

```tmux
set -g @nvim_project_style 'name'
```

### Neovim

| Option | Default | Meaning |
|---|---|---|
| `markers` | `{ ".git", "package.json", "Cargo.toml", "pyproject.toml", "go.mod" }` | Files or folders that mark a project root |

## Using the project in your own format

With `@nvim_project_tab_name off`, the plugin only provides the value. Use it anywhere
tmux accepts a format, for example in `status-right`:

```tmux
set -g status-right '#{?#{@nvim_project},#{@nvim_project},}'
```

## Requirements

- Neovim 0.10 or newer
- tmux 3.0 or newer

## Developing locally

Load the plugin from a local folder instead of GitHub.

tmux, in `tmux.conf`:

```tmux
run-shell ~/Code/prudnikov/tmux-nvim-project/nvim-project.tmux
```

Neovim, with lazy.nvim:

```lua
{ dir = "~/Code/prudnikov/tmux-nvim-project" }
```

## License

MIT, see [LICENSE](LICENSE).
