#!/usr/bin/env sh
# Run with sh tests/karabiner-install.sh on macOS.
set -eu
[ "$(uname -s)" = Darwin ] || exit 0

installer="$(dirname "$0")/../karabiner-install.sh"
home=$(mktemp -d)
trap 'rm -rf "$home"' EXIT
export HOME="$home"
shared="$HOME/dotfiles/karabiner"
target="$HOME/.config/karabiner"
mkdir -p "$shared" "$target/assets"
printf '{}\n' > "$shared/karabiner.json"
printf 'original\n' > "$target/karabiner.json"
touch "$target/assets/custom.json"

"$installer"
"$installer"
[ -L "$target" ]
[ "$target" -ef "$shared" ]
set -- "$target".backup.*/karabiner
[ "$#" -eq 1 ]
[ "$(cat "$1/karabiner.json")" = original ]
[ -f "$1/assets/custom.json" ]

# A failed link must leave the original configuration usable.
unlink "$target"
mv "$1" "$target"
mkdir "$HOME/bin"
printf '#!/bin/sh\nexit 1\n' > "$HOME/bin/ln"
chmod +x "$HOME/bin/ln"
if PATH="$HOME/bin:$PATH" "$installer"; then exit 1; fi
[ "$(cat "$target/karabiner.json")" = original ]
