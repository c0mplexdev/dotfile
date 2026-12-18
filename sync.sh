#!/usr/bin/env bash
# Link this repo's dotfiles into place (from config.json), so the system and the
# repo are the same files: edit, then commit; `git pull` updates the machine.
#
#   ./sync.sh              link everything in config.json
#   ./sync.sh neovim tmux  link only these ids
#
# Anything already at a target (that isn't the right link) is moved to
# <target>.backup.<date> first. Safe to re-run.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$REPO_DIR/config.json"

GREEN='\033[0;32m'; RED='\033[0;31m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok()   { echo -e "${GREEN}✓${NC} $1"; }
err()  { echo -e "${RED}✗${NC} $1" >&2; }
info() { echo -e "${YELLOW}→${NC} $1"; }

command -v jq >/dev/null || { err "jq is required (macOS: brew install jq; Linux: dnf/apt install jq)"; exit 1; }
[ -f "$CONFIG_FILE" ] || { err "Config file not found: $CONFIG_FILE"; exit 1; }

case "$(uname -s)" in
  Darwin*) OS=macos ;;
  Linux*)  OS=linux ;;
  *) err "Unsupported OS: $(uname -s)"; exit 1 ;;
esac

link_one() {
  local id=$1 entry name repo_path system_path backup
  entry=$(jq -c --arg id "$id" '.dotfiles[] | select(.id == $id)' "$CONFIG_FILE")
  [ -n "$entry" ] || { err "No dotfile with id '$id' in config.json"; return 1; }
  name=$(jq -r .name <<<"$entry")
  repo_path="$REPO_DIR/$(jq -r .repo_path <<<"$entry")"
  system_path=$(jq -r --arg os "$OS" '.system_path[$os] // empty' <<<"$entry")
  [ -n "$system_path" ] || { info "$name: nothing for $OS, skipped"; return 0; }
  system_path=$(eval echo "$system_path")

  [ -e "$repo_path" ] || { err "$name: not in repo: $repo_path"; return 1; }

  if [ -L "$system_path" ] && [ "$(readlink "$system_path")" = "$repo_path" ]; then
    ok "$name: already linked ($system_path)"
    return 0
  fi
  if [ -e "$system_path" ] || [ -L "$system_path" ]; then
    backup="$system_path.backup.$(date +%Y%m%d_%H%M%S)"
    info "$name: moving existing $system_path to $backup"
    mv "$system_path" "$backup"
  fi
  mkdir -p "$(dirname "$system_path")"
  ln -s "$repo_path" "$system_path"
  ok "$name: $system_path -> $repo_path"
}

if [ $# -gt 0 ]; then
  ids=("$@")
else
  ids=()
  while IFS= read -r id; do ids+=("$id"); done < <(jq -r '.dotfiles[].id' "$CONFIG_FILE")
fi

rc=0
for id in "${ids[@]}"; do link_one "$id" || rc=1; done
exit $rc
