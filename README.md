# Dotfiles

Cross-platform (macOS and Linux) dotfiles, linked into place so the repo and
the machine are the same files.

## Prerequisites

- `jq` - JSON processor
  - **macOS**: `brew install jq`
  - **Linux**: `sudo apt-get install jq` or `sudo dnf install jq`

## Setup on a new machine

```bash
git clone <this repo> ~/.dotfiles
~/.dotfiles/sync.sh            # link everything in config.json
~/.dotfiles/sync.sh neovim     # or only some ids
```

Each config's place on the system (e.g. `~/.config/nvim`) becomes a link into
the repo. Anything already there is moved to `<path>.backup.<date>` first.
Re-running is safe: links that are already right are left alone.

## Day to day

- **Change a config**: edit it as normal (it's the repo file), then commit and push.
- **Get changes from another machine**: `git pull` in the repo.

## Supported Dotfiles

- **Neovim** (`~/.config/nvim`)
- **Tmux** (`~/.tmux.conf`)

## Adding New Dotfiles

Edit `config.json` and add a new entry:

```json
{
  "name": "Zsh",
  "id": "zsh",
  "repo_path": "dotfiles/zsh/.zshrc",
  "system_path": {
    "macos": "$HOME/.zshrc",
    "linux": "$HOME/.zshrc"
  }
}
```

## Repository Structure

```
.
├── config.json         # What to link where
├── sync.sh             # Links the dotfiles into place
└── dotfiles/           # Dotfile configurations
    ├── nvim/           # Neovim config
    └── tmux/           # Tmux config
```
