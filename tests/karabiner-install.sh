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

# Even a dangling symlink must be left alone.
unlink "$target"
ln -s "$HOME/missing" "$target"
if "$installer"; then exit 1; fi
[ "$(readlink "$target")" = "$HOME/missing" ]
unlink "$target"

# A failed link must leave the original configuration usable.
mv "$1" "$target"
rmdir "$(dirname "$1")"
mkdir "$HOME/bin"
cat > "$HOME/bin/ln" <<'EOF'
#!/bin/sh
set -eu
touch "$HOME/link-attempted"
if [ "$LINK_TEST" = fail ]; then exit 1; fi
mkdir "$HOME/.config/karabiner"
touch "$HOME/.config/karabiner/new"
exec /bin/ln "$@"
EOF
chmod +x "$HOME/bin/ln"
export PATH="$HOME/bin:$PATH"
if LINK_TEST=fail "$installer"; then exit 1; fi
[ -f "$HOME/link-attempted" ]
[ "$(cat "$target/karabiner.json")" = original ]
set -- "$target".backup.*
[ ! -e "$1" ]

# A process recreating the directory must not cause a nested symlink.
if LINK_TEST=recreate "$installer"; then exit 1; fi
[ -f "$target/new" ]
[ ! -L "$target/karabiner" ]
set -- "$target".backup.*/karabiner
[ "$#" -eq 1 ]
[ "$(cat "$1/karabiner.json")" = original ]
