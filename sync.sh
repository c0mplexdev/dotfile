#!/usr/bin/env bash

set -e

# Get the script directory (repo root)
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$REPO_DIR/config.json"

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${YELLOW}→${NC} $1"
}

# Check if jq is installed
check_dependencies() {
    if ! command -v jq &> /dev/null; then
        print_error "jq is required but not installed. Please install it first."
        print_info "macOS: brew install jq"
        print_info "Linux: sudo apt-get install jq or sudo yum install jq"
        exit 1
    fi

    if [ ! -f "$CONFIG_FILE" ]; then
        print_error "Config file not found: $CONFIG_FILE"
        exit 1
    fi
}

# Detect OS
detect_os() {
    case "$(uname -s)" in
        Darwin*)
            echo "macos"
            ;;
        Linux*)
            echo "linux"
            ;;
        *)
            echo "unknown"
            ;;
    esac
}

# Get dotfile by ID
get_dotfile_by_id() {
    local id=$1
    jq -r ".dotfiles[] | select(.id == \"$id\")" "$CONFIG_FILE"
}

# Get dotfile by index
get_dotfile_by_index() {
    local index=$1
    jq -r ".dotfiles[$index]" "$CONFIG_FILE"
}

# Get total number of dotfiles
get_dotfile_count() {
    jq -r '.dotfiles | length' "$CONFIG_FILE"
}

# Get system path for dotfile
get_system_path() {
    local dotfile_json=$1
    local os=$2
    local path=$(echo "$dotfile_json" | jq -r ".system_path.$os")
    eval echo "$path"
}

# Get repo path for dotfile
get_repo_path() {
    local dotfile_json=$1
    local path=$(echo "$dotfile_json" | jq -r ".repo_path")
    echo "$REPO_DIR/$path"
}

# Copy from repo to system
install_config() {
    local dotfile_json=$1
    local os=$2
    local name=$(echo "$dotfile_json" | jq -r '.name')
    local system_path=$(get_system_path "$dotfile_json" "$os")
    local repo_path=$(get_repo_path "$dotfile_json")

    print_info "Installing $name configuration..."

    if [ ! -e "$repo_path" ]; then
        print_error "Configuration not found in repo: $repo_path"
        return 1
    fi

    # Backup existing config if it exists
    if [ -e "$system_path" ]; then
        local backup_path="${system_path}.backup.$(date +%Y%m%d_%H%M%S)"
        print_info "Backing up existing config to: $backup_path"
        mv "$system_path" "$backup_path"
    fi

    # Create parent directory if needed
    local parent_dir=$(dirname "$system_path")
    mkdir -p "$parent_dir"

    # Copy configuration
    if [ -d "$repo_path" ]; then
        cp -r "$repo_path" "$system_path"
    else
        cp "$repo_path" "$system_path"
    fi

    print_success "$name configuration installed to: $system_path"
}

# Copy from system to repo
update_config() {
    local dotfile_json=$1
    local os=$2
    local name=$(echo "$dotfile_json" | jq -r '.name')
    local system_path=$(get_system_path "$dotfile_json" "$os")
    local repo_path=$(get_repo_path "$dotfile_json")

    print_info "Updating $name configuration in repo..."

    if [ ! -e "$system_path" ]; then
        print_error "Configuration not found on system: $system_path"
        return 1
    fi

    # Create parent directory in repo if needed
    local parent_dir=$(dirname "$repo_path")
    mkdir -p "$parent_dir"

    # Remove old config in repo
    if [ -e "$repo_path" ]; then
        rm -rf "$repo_path"
    fi

    # Copy configuration to repo
    if [ -d "$system_path" ]; then
        cp -r "$system_path" "$repo_path"
    else
        cp "$system_path" "$repo_path"
    fi

    print_success "$name configuration updated in repo: $repo_path"
    print_info "Don't forget to commit and push the changes!"
}

# Main menu
main() {
    check_dependencies

    echo "======================================"
    echo "  Dotfiles Sync Manager"
    echo "======================================"
    echo

    # Step 1: OS Selection
    echo "Select your operating system:"
    echo "1) macOS"
    echo "2) Linux"
    echo "3) Auto-detect"
    echo
    read -p "Enter your choice [1-3]: " os_choice

    case $os_choice in
        1)
            OS="macos"
            ;;
        2)
            OS="linux"
            ;;
        3)
            OS=$(detect_os)
            if [ "$OS" = "unknown" ]; then
                print_error "Could not detect OS"
                exit 1
            fi
            print_info "Detected OS: $OS"
            ;;
        *)
            print_error "Invalid choice"
            exit 1
            ;;
    esac

    echo

    # Step 2: Application Selection - dynamically load from config
    echo "Select configuration to manage:"

    local count=$(get_dotfile_count)
    for ((i=0; i<count; i++)); do
        local dotfile=$(get_dotfile_by_index $i)
        local name=$(echo "$dotfile" | jq -r '.name')
        echo "$((i+1))) $name"
    done
    echo
    read -p "Enter your choice [1-$count]: " app_choice

    if [[ ! "$app_choice" =~ ^[0-9]+$ ]] || [ "$app_choice" -lt 1 ] || [ "$app_choice" -gt "$count" ]; then
        print_error "Invalid choice"
        exit 1
    fi

    SELECTED_DOTFILE=$(get_dotfile_by_index $((app_choice-1)))

    echo

    # Step 3: Action Selection
    echo "Select action:"
    echo "1) Install (Copy from repo to system)"
    echo "2) Update (Copy from system to repo)"
    echo
    read -p "Enter your choice [1-2]: " action_choice

    echo

    case $action_choice in
        1)
            install_config "$SELECTED_DOTFILE" "$OS"
            ;;
        2)
            update_config "$SELECTED_DOTFILE" "$OS"
            ;;
        *)
            print_error "Invalid choice"
            exit 1
            ;;
    esac
}

# Run main function
main
