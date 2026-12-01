# Dotfiles Agent Guide

Personal dotfiles for the owner's own use: zsh, tmux, Neovim, Git, Ghostty, and Rex.
Prefer simple, maintainable changes.

## Project conventions

- Support macOS, Linux, and FreeBSD; guard platform-specific settings.
- Neovim lives in `~/dotfiles/nvim/`. Use 2-space indentation, double quotes,
  one lazy-loaded plugin spec per file in `nvim/lua/plugins/`, keymap `desc`,
  and rounded UI borders.
- Zsh: 2-space indentation, quote variables, use `name() { }` and `[[ ]]`.
- Rex: keep Lua key sequences in `rex/init.lua` and use `rex-install.sh` to add
  a Lua include to the local config. Leave bare pane-navigation keys available
  to SSH and Neovim.
- Tmux: palette and appearance live in the upstream `SubMonokai.tmux.conf` export;
  keep bindings grouped by function and use `bind -r` for navigation.
  macOS clipboard settings live in `tmux/tmux.mac.conf`.
- Install scripts use `#!/usr/bin/env sh`; make new scripts idempotent.
  Existing installers mostly append to files; `ghostty-install.sh` is safe to rerun.
- FreeBSD: Mason LSP is unsupported; treesitter needs `pkg install tree-sitter`.

## Shared themes and dependencies

- Keep the bundled upstream files in `zsh/zsh-syntax-highlighting/` and
  `zsh/zsh-async/` unmodified when updating the shell configuration.
- Edit SubMonokai upstream at https://github.com/scruffydan/submonokai,
  not in the `submonokai/` subtree. Sync runs hourly, or manually with
  `sh scripts/sync-submonokai.sh`. Preserve subtree metadata: do not squash or
  rebase subtree import/update PRs.
- Ghostty and tmux source their bundled SubMonokai exports directly. Keep the
  palette at the top of the upstream tmux export. Require tmux 3.8+ and use native
  dark-theme slots with explicit styles preserving the original appearance.
  Neovim's theme is https://github.com/scruffydan/submonokai-nvim.

## Verification

- Zsh: start `zsh` or reload with `source ~/.zshrc`.
- Neovim: restart and run `:checkhealth` when relevant.
- Rex: run `rex config check` and `rex config reload`, then try the shortcuts in
  the Mac client.
- Tmux: reload with `Ctrl-a r`.
