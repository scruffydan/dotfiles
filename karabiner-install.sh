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
fi

# Link into the parent so a recreated karabiner directory causes a collision.
if ln -s "$shared" "$HOME/.config/" && [ "$target" -ef "$shared" ]; then
  if [ -n "$backup" ]; then
    printf 'Previous configuration saved in %s/karabiner\n' "$backup"
  fi
  printf 'Restart the Karabiner console user server (see README) or log out and back in.\n'
  exit 0
fi

printf 'Could not link %s to %s.\n' "$target" "$shared" >&2
if [ -n "$backup" ]; then
  if [ ! -e "$target" ] && [ ! -L "$target" ] && mv "$backup/karabiner" "$target"; then
    printf 'Restored the original configuration.\n' >&2
    rmdir "$backup"
  else
    printf 'Previous configuration remains in %s/karabiner\n' "$backup" >&2
  fi
fi
exit 1
