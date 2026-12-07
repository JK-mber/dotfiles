#!/usr/bin/env bash
set -euo pipefail

repo_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
files=(.bash_aliases .bash_user .gitconfig .config/git/ignore)
backup_dir=

for file in "${files[@]}"; do
    source_file="$repo_dir/src/$file"
    target="${HOME:?HOME must be set}/$file"

    if [[ ! -f "$source_file" ]]; then
        printf 'Missing source file: %s\n' "$source_file" >&2
        exit 1
    fi
    if [[ -e "$target" && ! -f "$target" && ! -L "$target" ]]; then
        printf 'Refusing to replace non-file: %s\n' "$target" >&2
        exit 1
    fi
done

mkdir -p "$HOME/.config/git"

for file in "${files[@]}"; do
    source_file="$repo_dir/src/$file"
    target="$HOME/$file"

    if [[ -L "$target" && "$target" -ef "$source_file" ]]; then
        continue
    fi

    if [[ -e "$target" || -L "$target" ]]; then
        if [[ -z "$backup_dir" ]]; then
            mkdir -p "$HOME/backup"
            backup_dir=$(mktemp -d "$HOME/backup/dotfiles.XXXXXXXX")
        fi
        backup="$backup_dir/$file"
        mkdir -p "${backup%/*}"
        mv "$target" "$backup"
        printf 'Backed up %s to %s\n' "$target" "$backup"
    fi

    ln -s "$source_file" "$target"
    printf 'Linked %s -> %s\n' "$target" "$source_file"
done
