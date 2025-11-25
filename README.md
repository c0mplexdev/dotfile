# Dotfiles

A cross-platform dotfiles manager for syncing configuration files across macOS and Linux.

## Prerequisites

- `jq` - JSON processor
  - **macOS**: `brew install jq`
  - **Linux**: `sudo apt-get install jq` or `sudo yum install jq`

## Usage

Run the sync script:

```bash
./sync.sh
```

Follow the interactive prompts:

1. **Select OS**: Choose macOS, Linux, or auto-detect
2. **Select dotfile**: Choose which configuration to manage
3. **Select action**:
   - **Install**: Copy from repo → system
   - **Update**: Copy from system → repo

## Supported Dotfiles

- **Neovim** (`~/.config/nvim`)
- **Tmux** (`~/.tmux.conf`)

## Adding New Dotfiles

Edit `config.json` and add a new entry:

```json
{
  "name": "Zsh",
  "id": "zsh",
  "repo_path": "zsh/.zshrc",
  "system_path": {
    "macos": "$HOME/.zshrc",
    "linux": "$HOME/.zshrc"
  }
}
```

## Repository Structure

```
.
├── config.json         # Sync configuration
├── sync.sh             # Sync script
└── dotfiles/           # Dotfile configurations
    └── nvim/           # Neovim config
```
 
 
