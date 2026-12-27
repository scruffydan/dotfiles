#!/usr/bin/env sh
# Link the entire directory so Karabiner can monitor changes to karabiner.json.
set -eu

if [ "$#" -ne 0 ] || [ "$(uname -s)" != Darwin ]; then
  printf 'Usage: %s (macOS only)\n' "$0" >&2
  exit 1
fi

shared="$HOME/dotfiles/karabiner"
target="$HOME/.config/karabiner"
if [ ! -f "$shared/karabiner.json" ]; then
  printf 'Missing configuration: %s/karabiner.json\n' "$shared" >&2
  exit 1
fi
if [ "$target" -ef "$shared" ]; then
  exit 0
fi
if [ -L "$target" ] || { [ -e "$target" ] && [ ! -d "$target" ]; }; then
  printf 'Refusing to replace a symlink or non-directory: %s\n' "$target" >&2
  exit 1
fi

mkdir -p "$HOME/.config"
backup=''
if [ -d "$target" ]; then
  backup=$(mktemp -d "$target.backup.XXXXXX")
  mv "$target" "$backup/karabiner"
  printf 'Previous configuration saved in %s/karabiner\n' "$backup"
fi
if ! ln -s "$shared" "$target"; then
  if [ -n "$backup" ] && [ ! -e "$target" ] && [ ! -L "$target" ]; then
    mv "$backup/karabiner" "$target"
  fi
  exit 1
fi
printf 'Restart Karabiner-Elements to monitor the new configuration directory.\n'
