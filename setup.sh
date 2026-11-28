#!/usr/bin/env bash
#
# Install this repository's config files in $HOME, or copy them back.
# Usage: ./setup.sh [--dry-run] [--sync-back]

set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    printf 'Usage: %s [--dry-run] [--sync-back]\n' "${0##*/}"
    printf '\n'
    printf '  -n, --dry-run    Print the commands, but do not run them.\n'
    printf '  -s, --sync-back  Copy the config files from $HOME back into the repository.\n'
}

dry_run=0
sync_back=0
while (($# > 0)); do
    case "$1" in
        -n | --dry-run) dry_run=1 ;;
        -s | --sync-back) sync_back=1 ;;
        -h | --help)
            usage
            exit 0
            ;;
        *)
            printf 'Unknown argument: %s\n' "$1" >&2
            exit 2
            ;;
    esac
    shift
done

# Print the command, and run it unless --dry-run was given.
run() {
    printf '  %s\n' "$*"
    if ((dry_run == 0)); then
        "$@"
    fi
}

# Copy the contents of src into dst. Keep modes and timestamps.
# Files that exist only in dst stay in place (for example nvim's lazy-lock.json).
copy_tree() {
    local src=$1 dst=$2
    run mkdir -p "$dst"
    run cp -a "$src/." "$dst/"
}

if ((sync_back)); then
    printf 'Copying dotfiles from %s into %s\n' "$HOME" "$repo_dir"

    printf '%s -> zshrc\n' "$HOME/.zshrc"
    run cp -a "$HOME/.zshrc" "$repo_dir/zshrc"

    printf '%s/ -> nvim/\n' "$HOME/.config/nvim"
    copy_tree "$HOME/.config/nvim" "$repo_dir/nvim"

    printf '%s/ -> Scripts/\n' "$HOME/.config/Scripts"
    copy_tree "$HOME/.config/Scripts" "$repo_dir/Scripts"

    printf 'Synced. Commit and push when you are ready.\n'
else
    printf 'Installing dotfiles from %s\n' "$repo_dir"

    printf 'zshrc -> %s\n' "$HOME/.zshrc"
    run cp -a "$repo_dir/zshrc" "$HOME/.zshrc"

    printf 'nvim/ -> %s\n' "$HOME/.config/nvim"
    copy_tree "$repo_dir/nvim" "$HOME/.config/nvim"

    printf 'Scripts/ -> %s\n' "$HOME/.config/Scripts"
    copy_tree "$repo_dir/Scripts" "$HOME/.config/Scripts"

    printf 'Done.\n'
fi
