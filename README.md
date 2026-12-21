# Personal Dotfiles

My personal setup for macOS, Linux and FreeBSD. Settings can change without
notice. Review them before use, especially [Git](git/gitconfig).

[FreeBSD updates](#freebsd-updates) · [Rex](#rex-setup) · [tmux keys](#tmux-keybindings) · [Neovim keys](#neovim-keymaps) · [Zsh keys](#zsh-keybindings)

## Setup

Clone this repository to `~/dotfiles` and run only the installers you need
from that directory. The following scripts append to your config files,
so run each once.

- `./git-install.sh` includes [Git settings](git/gitconfig) in `~/.gitconfig`.
- `./zsh-install.sh` updates `~/.zshenv` and `~/.zshrc`, then starts Zsh.
- `./tmux-install.sh` loads [tmux.conf](tmux.conf) from `~/.tmux.conf`.
- `./nvim-install.sh` loads [Neovim](nvim/init.lua) from `~/.config/nvim/init.lua`.

## FreeBSD updates

Run `bsdup` on a pkgbase host with Bastille 1.5.0+ and thin jails.
It patches the host and shared releases, then automatically upgrades
packages and removes unused dependencies on the host and in running jails.
It replaces `portup` and stops on the first failure.

Keep `FreeBSD-base` on the current release channel. If you use the Rex
multiplexer, enable its `rex` repository. Handle snapshots, reboots and
release changes separately.

## Ghostty Theme

Run `./ghostty-install.sh` to include the [Ghostty config](ghostty). It's
safe to rerun and respects `XDG_CONFIG_HOME`. Ghostty and tmux load the
bundled [SubMonokai](submonokai/) theme directly.

For Rex, choose **Import Theme File** and select
[`SubMonokai.ghostty`](submonokai/SubMonokai.ghostty). For iTerm2 or
macOS Terminal, import the [iTerm2](submonokai/Submonokai.itermcolors) or
[Terminal](submonokai/SubMonokai.terminal) profile. Re-import after changes.

### Automatic updates

Edit themes in [SubMonokai](https://github.com/scruffydan/submonokai).
The [hourly workflow](.github/workflows/submonokai.yml) syncs upstream
`master` into this repository. Pull the changes and reload Ghostty or tmux.

For a manual sync, run `sh scripts/sync-submonokai.sh` from a clean working
tree. Review the local commits before pushing. **Use a merge commit for
subtree PRs.** Squashing or rebasing loses the subtree metadata.

## Rex Setup

Install the [Rex Mac client](https://www.superlogical.com/rex/docs/installation).
If you already have a Rex `init.lua`, it must be a regular file. The installer
loads [shared bindings](rex/init.lua) before your local settings and is safe
to rerun.

```sh
./rex-install.sh
rex config check
rex config reload
```

On macOS, the installer adds missing SauceCodePro Nerd Font Mono faces.
Rex reapplies [app preferences](rex/macos-preferences.js) on each config
load. Import [SubMonokai](#ghostty-theme) once, then quit and reopen Rex.
Use ``Cmd-` `` to toggle Quick Terminal from any app.

| Keys after `Ctrl-a` | Action |
|---|---|
| `r` | Reload Rex config |
| `c`, `,` | New or rename tab |
| `n`, `N` | Next or previous tab (repeats) |
| Backslash or pipe, `-` | Split right or down |
| `h/j/k/l`, `z` | Focus or zoom a pane (one move per prefix) |
| `Ctrl-h/j/k/l` | Move the focused pane left/down/up/right (repeats) |
| `H/J/K/L` | Resize left/down/up/right (repeats) |
| `.`, `Ctrl-s` | Rename or switch session |
| `Ctrl-q` | Open a menu of session, tab, and pane actions. The full command palette stays on `Cmd-Shift-P`. |
| `Esc` | Enter copy mode |
| `p` | Paste the clipboard into the pane |
| `[`, `]` | Jump to the previous or next shell prompt. The Zsh config adds OSC 133 marks only when `TERM=xterm-rex`. |
| `a`, `A` | Filter the sidebar to tabs with program activity, or open the activity popup |
| Backtick | Create a floating pane if none exist, otherwise hide or restore all floating panes in the current tab |
| Tilde | Float or dock the focused pane |
| `Ctrl-a` | Send a literal `Ctrl-a` to the active terminal |

For repeatable keys, press `Ctrl-a` once and keep using the navigation
keys until you press `Esc`. Pane focus (`h/j/k/l`) takes one prefix per move.
In Neovim, use `Ctrl-w h/j/k/l` to change splits and `Ctrl-w p` to go back.

The [session watcher](rex/ensure-main.lua) puts `main-<hostname>` first,
using the short hostname or `main` if unavailable. If that session is
missing at startup, Rex renames the first session, even if you named it
with `rex new`. Rename it afterwards with `Ctrl-a .`. To reorder a running
server, open `Cmd-Shift-P` and choose **Put this host's main session first**.

### Remote tmux from Rex

```sh
ssh -t server 'tmux new-session -A -s main'
```

Press `Ctrl-a Ctrl-a` to send the prefix to remote tmux with these dotfiles.
Stock tmux uses `Ctrl-b`. If the server doesn't recognize `xterm-rex`,
prefix the SSH command with `TERM=xterm-256color`.

## Tmux Theme

Use tmux 3.8+ with `fzf`, `grep` and `awk`.
[SubMonokai](submonokai/SubMonokai.tmux.conf) sets the colours and styles.
[tmux.conf](tmux.conf) sets the bindings and behaviour. Reload with
`Ctrl-a r`. Start a fresh server to clear older unprefixed navigation bindings.

## Zen Setup (macOS only)

Quit Zen, run `./zen-macos-install.sh` on each Mac, then reopen Zen.
The installer updates all standard profiles. To choose specific profiles,
pass their directories from `about:support` as arguments. It's safe to rerun.

- `Cmd-Shift-N` opens a private window. This replaces the New Blank Window
  shortcut and stays local to each profile.
- Tabs opened in a container use its assigned workspace.
- With Settings sync enabled, Zen syncs workspace routing and the
  picture-in-picture (PiP) preference. To enable automatic PiP, set
  `media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled`
  to `true` in `about:config` on one device.

## Neovim setup

Use Neovim 0.13 with Git, a C compiler, `ripgrep`, `fd` and a
[Nerd Font](https://www.nerdfonts.com/font-downloads). Run `:checkhealth`
after installation. Image previews need ImageMagick and a terminal that
supports Kitty graphics, such as Ghostty.

- **macOS and Linux** — [Mason](nvim/lua/plugins/mason.lua) installs the
  Tree-sitter CLI, Lua Language Server, Marksman, Harper and Terraform
  Language Server. With npm available it also installs Bash Language Server and
  ShellCheck. Use `:Mason` to add servers and restart Neovim. Put overrides
  in `nvim/after/lsp/<server_name>.lua`.
- **FreeBSD** — Mason is disabled. Run `pkg install tree-sitter bash ImageMagick7`
  for parser compilation, the CodeDiff build and image previews.

Use `Space fn` to view message history and `Space fk` to search
keymaps. The statusline shows progress while language servers work.

Run the LSP toggle test from the repository root. The progress test also
requires installed plugins.

```sh
nvim --clean --headless -l tests/nvim_lsp.lua
nvim --clean --headless -l tests/nvim_progress.lua
```

## Tmux Keybindings

**Prefix:** `<C-a>` (Ctrl+a)

### General

| Keymap | Action |
|--------|--------|
| `<prefix>` | Prefix key |
| `<prefix> <prefix>` | Send prefix to application |
| `<prefix> r` | Reload tmux config and resync client |
| `<prefix> m` | Toggle mouse mode |
| `<prefix> <C-q>` | Display menu popup |

### Sessions

| Keymap | Action |
|--------|--------|
| `<prefix> .` | Rename session |
| `<prefix> <C-s>` | Switch session (fuzzy finder) |

### Windows

| Keymap | Action |
|--------|--------|
| `<prefix> c` | Create new window (in current directory) |
| `<prefix> n` | Next window (repeatable) |
| `<prefix> N` | Previous window (repeatable) |
| `<prefix> ,` | Rename window (default tmux binding) |

### Panes

Use `Ctrl-a` followed by `h`, `j`, `k`, or `l` to move between tmux
panes. These bindings stop at the edge of the layout.

| Keymap | Action |
|--------|--------|
| `<prefix> \|` or `<prefix> \` | Split pane vertically (in current directory) |
| `<prefix> -` | Split pane horizontally (in current directory) |
| `<prefix> h` | Select pane left (repeatable) |
| `<prefix> j` | Select pane down (repeatable) |
| `<prefix> k` | Select pane up (repeatable) |
| `<prefix> l` | Select pane right (repeatable) |
| `<prefix>` then `Ctrl-h/j/k/l` | Move the active pane left/down/up/right (repeatable) |
| `<prefix> H` | Resize pane left (repeatable) |
| `<prefix> J` | Resize pane down (repeatable) |
| `<prefix> K` | Resize pane up (repeatable) |
| `<prefix> L` | Resize pane right (repeatable) |
| `<prefix> {` | Swap pane up (repeatable) |
| `<prefix> }` | Swap pane down (repeatable) |

### Copy Mode (Vi)

| Keymap | Action |
|--------|--------|
| `<prefix> Escape` | Enter copy mode |
| `<prefix> p` | Paste from buffer |
| `<prefix> P` | Choose buffer to paste |
| `v` (in copy mode) | Begin selection |
| `y` (in copy mode) | Copy selection |
| `<C-c>` (in copy mode) | Copy selection |

### Popup

| Keymap | Action |
|--------|--------|
| ``<prefix> ` ``  | Display popup terminal (90% size, current directory) |
| `<prefix> ~` | Display popup terminal (90% size, current directory) |

## Neovim Keymaps

Press `Space` for `<leader>` and backslash for `<localleader>`.

### Navigation

Neovim uses its built-in `Ctrl-w` commands to move between splits.

| Keymap | Action |
|--------|--------|
| `<C-w>h` | Move to the split on the left |
| `<C-w>j` | Move to the split below |
| `<C-w>k` | Move to the split above |
| `<C-w>l` | Move to the split on the right |
| `<C-w>p` | Return to the last focused split |
| `<C-d>` | Scroll down half page (centered) |
| `<C-u>` | Scroll up half page (centered) |

### Window Management (Ctrl-W)

| Keymap | Action |
|--------|--------|
| `<C-w>s` | Split window horizontally |
| `<C-w>v` | Split window vertically |
| `<C-w>w` | Cycle to next window |
| `<C-w>W` | Cycle to previous window |
| `<C-w>H/J/K/L` | Move window to far left/bottom/top/right |
| `<C-w>r` | Rotate windows downward/rightward |
| `<C-w>R` | Rotate windows upward/leftward |
| `<C-w>x` | Exchange current window with next |
| `<C-w>=` | Make all windows equal size |
| `<C-w>_` | Maximize window height |
| `<C-w>\|` | Maximize window width |
| `<C-w>+` / `<C-w>-` | Increase/decrease window height |
| `<C-w>>` / `<C-w><` | Increase/decrease window width |
| `<C-w>o` | Close all other windows (`:only`) |
| `<C-w>c` | Close current window |
| `<C-w>q` | Quit current window |
| `<C-w>T` | Move current window to new tab |

### Folding

**Expanding Folds**

| Keymap | Action |
|--------|--------|
| `zo` | Open the fold under the cursor |
| `zO` | Open all folds under the cursor recursively |
| `zr` | Reduce folding by opening one more level throughout the buffer |
| `zR` | Open all folds in the current buffer |
| `zv` | Open just enough folds to make the cursor line visible |

**Collapsing Folds**

| Keymap | Action |
|--------|--------|
| `zc` | Close the fold under the cursor |
| `zC` | Close all folds under the cursor recursively |
| `zm` | Fold more by closing one more level throughout the buffer |
| `zM` | Close all folds in the current buffer |

**Toggle and Navigation**

| Keymap | Action |
|--------|--------|
| `za` | Toggle the fold under the cursor |
| `zA` | Toggle the fold under the cursor and all nested folds within it |
| `zi` | Toggle folding on or off for the current window |
| `zj` | Jump to the start of the next fold |
| `zk` | Jump to the start of the previous fold |

### Undo/Redo

| Keymap | Action |
|--------|--------|
| `u` | Undo latest change |
| `<C-r>` | Redo latest undone change |
| `g-` | Go to older text state |
| `g+` | Go to newer text state |
| `<leader>su` | Toggle native undo tree (`:Undotree`) |

**Commands:**

| Command | Action |
|---------|--------|
| `:earlier {count}` | Go to an older text state by count or time |
| `:later {count}` | Go to a newer text state by count or time |
| `:undolist` | Show undo tree leaves and change numbers |
| `:undo {N}` | Jump to change number `N` |

### Tabs

| Keymap | Action |
|--------|--------|
| `<leader>T` | New tab |
| `gt` | Next tab |
| `gT` | Previous tab |

### File Explorer (Oil)

| Keymap | Action |
|--------|--------|
| `<S-Tab>` | Open Oil file explorer |
| `<Tab>` | Select file/directory (in Oil) |
| `<S-Tab>` | Go to parent directory (in Oil) |
| `<M-h>` | Toggle hidden files (in Oil) |
| `<leader>cd` | Change CWD to current directory (works globally and in Oil) |

### Pickers - Find

| Keymap | Action |
|--------|--------|
| `<leader><space>` | Smart find files (buffers + recent + files) |
| `<leader>e` | File explorer (Snacks) |
| `<leader>fc` | Commands |
| `<leader>fC` | Command history |
| `<leader>fd` | Diagnostics (workspace) |
| `<leader>ff` | Find files |
| `<leader>fn` | Message history (`:messages`) |
| `<leader>fg` | Live grep |
| `<leader>fh` | Recent files |
| `<leader>fH` | Help tags |
| `<leader>fj` | Jump list |
| `<leader>fk` | Keymaps |
| `<leader>fL` | Location list |
| `<leader>fm` | Marks |
| `<leader>fM` | Man pages |
| `<leader>fp` | Projects |
| `<leader>fP` | Pickers (list all) |
| `<leader>fq` | Quickfix list |
| `<leader>fr` | Registers |
| `<leader>fR` | Resume last picker |
| `<leader>fs` | Workspace symbols |
| `<leader>fw` | Grep word under cursor (or visual selection) |

**Picker Actions** (available in file-based pickers):

| Keymap | Action |
|--------|--------|
| `<M-h>` | Toggle hidden files (dotfiles) |
| `<M-i>` | Toggle ignored files (gitignored) |
| `<C-q>` | Send selected items (or all if none selected) to quickfix list |
| `<Tab>` | Toggle selection on current item |
| `<C-a>` | Select all items |

**Delete Actions** (picker-specific):

| Picker | Keymap | Action |
|--------|--------|--------|
| Buffers | `<C-x>`, `dd` | Delete buffer |
| Marks | `<C-x>` | Delete mark |
| Explorer | `d` | Delete file/directory |
| Git Branches | `<C-x>` | Delete branch |

Use `<Tab>` to select multiple items, then delete to remove them all at once.

### Quickfix List

| Keymap | Action |
|--------|--------|
| `<leader>qo` | Open quickfix list |
| `<leader>qc` | Close quickfix window |
| `<leader>qC` | Clear quickfix list |
| `]q` | Next quickfix item |
| `[q` | Previous quickfix item |
| `]Q` | Last quickfix item |
| `[Q` | First quickfix item |

**In Quickfix Window:**

| Keymap | Action |
|--------|--------|
| `dd` | Delete item under cursor (auto-closes window if list becomes empty) |

**Commands:**

| Command | Action |
|---------|--------|
| `:copen` | Open quickfix window |
| `:cclose` | Close quickfix window |
| `:cw` | Open quickfix window if there are entries |
| `:cn` | Next quickfix item |
| `:cp` | Previous quickfix item |
| `:cnfile` | First quickfix item in next file |
| `:cdo {cmd}` | Execute command on each quickfix item (e.g., `:cdo s/foo/bar/g`) |
| `:cfdo {cmd}` | Execute command on each file in quickfix list (e.g., `:cfdo %s/foo/bar/g`) |
| `:call setqflist([])` | Clear quickfix list |

### Grep (ripgrep)

If ripgrep is unavailable, `:grep` uses the system `grep`.

**Basic Usage:**

| Command | Action |
|---------|--------|
| `:grep "pattern" .` | Search for pattern in current directory |
| `:grep "pattern" src/` | Search in specific directory |
| `:grep! "pattern"` | Search without auto-opening first result |

Review matches in quickfix (`<leader>qo`). Move between them with `]q`
and `[q`. To confirm each replacement before saving, use this sequence.

```vim
:grep "old_function" .
:copen
:cdo s/old_function/new_function/gc
:wa
```

**Commands:**

| Command | Action |
|---------|--------|
| `:grep "pattern"` | Search and populate quickfix |
| `:copen` | Open quickfix to review matches |
| `:cdo s/old/new/gc` | Replace in each quickfix item with confirmation |
| `:cdo s/old/new/gc \| update` | Replace in each quickfix item with confirmation and save all files |
| `:cfdo %s/old/new/g` | Replace in each file containing matches (no confirmation) |
| `:cfdo %s/old/new/g \| update` | Replace and save all files |

`:cdo` runs once per quickfix entry. `:cfdo` runs once per file. Ripgrep
includes hidden files, uses smart case and respects `.gitignore` by default.
Toggle ignore rules with `<leader>tG`.

### Change

| Keymap | Action |
|--------|--------|
| `<leader>cd` | Change CWD to current directory (works globally and in Oil) |
| `<leader>cf` | Set the current buffer's filetype via `vim.ui.select` |

### Search - Buffer/Local

| Keymap | Action |
|--------|--------|
| `<leader>sb` | Buffers |
| `<leader>sd` | Diagnostics (buffer) - bottom panel with main preview |
| `<leader>sg` | Grep buffer |
| `<leader>sG` | Grep open buffers |
| `<leader>ss` | Document symbols (Snacks sidebar, right side, document order) |
| `<leader>st` | Treesitter symbols |
| `<leader>sz` | Spell suggestions (alias for `z=`) |

### Search and Replace (grug-far)

| Keymap | Action |
|--------|--------|
| `<leader>Sr` | Search and replace |
| `<leader>Sw` | Search and replace word under cursor |
| `<leader>Sf` | Search and replace in current file |

**In the grug-far buffer**

| Keymap | Action |
|--------|--------|
| `<localleader>r` | Execute replace |
| `<localleader>q` | Send to quickfix list |
| `<localleader>s` | Sync all changes |
| `<localleader>l` | Sync current line |
| `<localleader>c` | Close buffer |
| `<localleader>t` | Open history |
| `<localleader>a` | Add to history |
| `<localleader>f` | Refresh search |
| `<localleader>o` | Open location (keep focus) |
| `<localleader>e` | Swap engine (ripgrep/ast-grep) |
| `<localleader>w` | Toggle show command |
| `<localleader>i` | Preview location |
| `<enter>` | Go to location |
| `<up>/<down>` | Open next/previous location |
| `g?` | Show help |
| `<tab>/<s-tab>` | Next/previous input field |

### Spell Checking

Spell checking is enabled by default using Neovim's built-in spell checker. Harper LSP provides grammar checking (not spelling) for code comments and markdown.

| Keymap | Action |
|--------|--------|
| `<leader>ts` | Toggle spell checking on/off |
| `<leader>th` | Toggle Harper grammar checker |
| `z=`, `<leader>sz` | Show native spell suggestions in Neovim's order through the Snacks picker |
| `]s` | Jump to next misspelled word |
| `[s` | Jump to previous misspelled word |
| `zg` | Add word to dictionary (`~/dotfiles/nvim/spell/en.utf-8.add`) |
| `zug` | Undo adding word to dictionary |
| `zw` | Mark word as incorrect |

### LSP

Neovim 0.12+ provides built-in LSP keymaps. Custom keymaps are defined in `nvim/lua/lsp.lua` and `nvim/lua/plugins/snacks.lua`.

**Built-in Keymaps (Neovim 0.12+ defaults):**

| Keymap | Action |
|--------|--------|
| `K` | Hover documentation |
| `gra` | Code action (normal and visual mode) |
| `grn` | Rename symbol |
| `grr` | References |
| `gri` | Go to implementation |
| `grt` | Go to type definition |
| `grx` | Run code lens |
| `gO` | Document symbols |
| `<C-s>` | Signature help (insert mode) |

**Custom Keymaps:**

| Keymap | Action |
|--------|--------|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `<leader>lc` | Detach an LSP client from the current buffer via `vim.ui.select` |
| `<leader>lf` | Find definitions (Snacks picker) |
| `<leader>lr` | References (Snacks picker) |
| `<leader>li` | Incoming calls (who calls this) |
| `<leader>lo` | Outgoing calls (what this calls) |
| `<leader>lI` | Implementations (Snacks picker) |
| `<leader>ly` | Type definitions (Snacks picker) |
| `<leader>ld` | Diagnostic float (at cursor) |
| `[d` | Previous diagnostic |
| `]d` | Next diagnostic |

### Git

| Keymap | Action |
|--------|--------|
| `<leader>gg` | Open Neogit (file explorer with inline diffs, press `<tab>` to expand files) |
| `<leader>gp` | Git pull |
| `<leader>gs` | Git status picker |
| `<leader>gB` | Git branches picker |
| `<leader>gl` | Git log |
| `<leader>gL` | Git log (line) |
| `<leader>gf` | Git log (file) |
| `<leader>gd` | Git diff hunks picker |
| `<leader>gS` | Git stash picker |
| `<leader>gb` | Git blame |
| `<leader>go` | Open in browser (GitHub) |
| `<leader>ghi` | GitHub issues |
| `<leader>ghp` | GitHub PRs |

### Git Hunks

| Keymap | Action |
|--------|--------|
| `]h` / `[h` | Next/previous hunk (also works in diff mode for non-git files via `]c`/`[c` fallback) |
| `<leader>hh` | Preview hunk |
| `<leader>hs` | Stage hunk (normal); in visual: stage selection (buffer-local via gitsigns) |
| `<leader>hr` | Reset hunk (normal); in visual: reset selection (buffer-local via gitsigns) |
| `<leader>hu` | Undo stage hunk (buffer-local via gitsigns) |
| `ih` | Select hunk (text object) |
| `<leader>di` | Preview inline diff |
| `<leader>dw` | Toggle word-level diff highlighting |

### Treesitter Text Objects

**Text objects** work with operators such as `d`, `y` and `c`, or in visual mode.

| Keymap | Action |
|--------|--------|
| `af`/`if` | Outer/inner function |
| `ac`/`ic` | Outer/inner class |
| `ap`/`ip` | Outer/inner parameter |
| `aa`/`ia` | Outer/inner attribute (decorators, annotations) |
| `al` | All lines in the buffer (built-in on 0.13+) |
| `il` | Current line without leading or trailing whitespace (built-in on 0.13+) |
| `ai`/`ii` | Outer/inner conditional |
| `a/`/`i/` | Outer/inner comment |
| `ab`/`ib` | Outer/inner block |
| `a=`/`i=` | Outer/inner assignment |
| `ar`/`ir` | Outer/inner return statement |
| `an`/`in` | Incremental selection expand/shrink (LSP `selectionRange`, built-in 0.12+) |

**Movement** (Normal, Visual, and operator-pending modes unless noted):

| Keymap | Action |
|--------|--------|
| `]f`/`[f` | Next/previous function start |
| `]F`/`[F` | Next/previous function end |
| `]]`/`[[` | Next/previous class start |
| `][`/`[]` | Next/previous class end |
| `]p`/`[p` | Next/previous parameter |
| `]a`/`[a` | Next/previous attribute |
| `]b`/`[b` | Next/previous block start |
| `]B`/`[B` | Next/previous block end |
| `]l`/`[l` | Next/previous loop start |
| `]L`/`[L` | Next/previous loop end |
| `]i`/`[i` | Next/previous conditional start |
| `]I`/`[I` | Next/previous conditional end |
| `]/`/`[/` | Next/previous comment start |
| `]?`/`[?` | Next/previous comment end |
| `]=`/`[=` | Next/previous assignment |
| `]n`/`[n` | Jump to the next/previous number (Normal and operator-pending) |
| `]n`/`[n` | Select the next/previous Tree-sitter node (Visual, built-in) |
| `]r`/`[r` | Next/previous return |

### Diff (CodeDiff)

| Keymap | Action |
|--------|--------|
| `<leader>dd` | Diff all changes (explorer view) |
| `<leader>dmo` | Diff all vs origin/main (or origin/master) |
| `<leader>dml` | Diff all vs local main (or master) |
| `<leader>d1` | Diff vs HEAD~1 |
| `<leader>d2` | Diff vs HEAD~2 |
| `<leader>d3` | Diff vs HEAD~3 |
| `<leader>d4` | Diff vs HEAD~4 |
| `<leader>d5` | Diff vs HEAD~5 |
| `<leader>dw` | Toggle word-level diff highlighting |
| `<leader>di` | Preview inline diff (auto-clears on cursor move) |
| `]h` / `[h` | Next/previous hunk |
| `ih` | Select hunk (text object, works with operators like `d`, `y`, `c`) |

**In CodeDiff view:**

| Keymap | Action |
|--------|--------|
| `q` | Close diff view |
| `]c` / `[c` | Next/previous change |
| `]f` / `[f` | Next/previous file (explorer mode) |
| `do` | Get change from other buffer |
| `dp` | Put change to other buffer |
| `<leader>b` | Toggle explorer panel |

Neogit uses CodeDiff. On the command line, `git difftool` and
`git mergetool` use `nvimdiff`.

### Toggles

| Keymap | Action |
|--------|--------|
| `<leader>tn` | Toggle relative line numbers |
| `<leader>ts` | Toggle spell checking (Vim built-in) |
| `<leader>tw` | Toggle whitespace display (cycles: default → all → off) |
| `<leader>tW` | Toggle wrap (buffer) |
| `<leader>tc` | Toggle completion menu (blink/off) |
| `<leader>tC` | Toggle treesitter context (sticky header) |
| `<leader>td` | Toggle diagnostic virtual text (ghost text) |
| `<leader>tG` | Toggle grep gitignore respect (on/off) |
| `<leader>th` | Toggle Harper grammar checker |
| `<leader>tl` | Toggle LSP globally |
| `<leader>tL` | Toggle codelens (buffer, run with `grx`) |
| `<leader>tm` | Toggle Markdown render |
| `<leader>tv` | Toggle CSV view |

### Completion (blink.cmp)

Blink combines suggestions from language servers, snippets, buffers and file paths.

| Keymap | Action |
|--------|--------|
| `<Enter>` | Accept completion |
| `<Tab>` | Next item (when menu visible) |
| `<S-Tab>` | Previous item (when menu visible) |
| `<C-j>` | Next item |
| `<C-k>` | Previous item |
| `<C-e>` | Cancel completion |
| `<C-Space>` | Trigger completion manually |

**Toggles**

| Keymap | Action |
|--------|--------|
| `<leader>tc` | Toggle completion menu (blink/off) |

### Surround (mini.surround)

Surround text objects with brackets, quotes, tags, and more. All actions are dot-repeatable.

| Keymap | Action |
|--------|--------|
| `sa` | Add surrounding (e.g., `saiw)` surround word with parens, `sa2j"` surround 2 lines with quotes) |
| `sd` | Delete surrounding (e.g., `sd"` delete surrounding quotes, `sdf` delete surrounding function call) |
| `sr` | Replace surrounding (e.g., `sr)"` replace parens with quotes, `sr({` replace parens with braces + space) |
| `sf` | Find surrounding (to the right) |
| `sF` | Find surrounding (to the left) |
| `sh` | Highlight surrounding |
| `<C-b>` (visual) | Add markdown bold (`**text**`) |
| `<C-i>` (visual) | Add markdown italic (`*text*`) |

**Surrounding characters:**
- `(`, `)`, `[`, `]`, `{`, `}`, `<`, `>` - Bracket pairs (opening adds space, closing doesn't)
- `'`, `"`, `` ` `` - Quote characters
- `f` - Function call (prompts for function name when adding)
- `t` - HTML/XML tag (prompts for tag name when adding)
- `B` - Markdown bold (`**text**`)
- `I` - Markdown italic (`*text*`)
- `?` - Interactive (prompts for left and right parts)

### Terminal

| Keymap | Action |
|--------|--------|
| `<Esc>` | Exit terminal mode |
| `<Esc><Esc>` | Send Esc to terminal |

### Neovide (GUI)

| Keymap | Action |
|--------|--------|
| `<D-v>` | Paste from clipboard |
| `<D-c>` | Copy to clipboard |
| `<D-x>` | Cut to clipboard |
| `<D-a>` | Select all |
| `<D-=>` | Zoom in |
| `<D-->` | Zoom out |
| `<D-0>` | Reset zoom |

### Sidekick (AI CLI Integration)

| Keymap | Action |
|--------|--------|
| `<C-.>` | Toggle Sidekick CLI |
| `<leader>ao` | Open OpenCode |
| `<leader>ac` | Open Claude |
| `<leader>aC` | Open Codex |
| `<leader>aP` | Open Pi |
| `<leader>as` | Select CLI tool |
| `<leader>ap` | Select prompt |
| `<leader>at` | Send this (selection/position) |
| `<leader>af` | Send file |
| `<leader>av` | Send visual selection |
| `<leader>ae` | Explain this |
| `<leader>ar` | Review file |
| `<leader>ag` | Review git changes |
| `<leader>aF` | Fix this |
| `<leader>ad` | Fix diagnostics (buffer) |
| `<leader>aD` | Fix diagnostics (all) |
| `<leader>ai` | Document this |
| `<leader>az` | Optimize this |
| `<leader>aT` | Write tests for this |

### Tab Key Behavior

The Tab and Shift+Tab keys have smart, context-aware behavior:

**Insert Mode:**
- `<Tab>`: Next completion item when the menu is visible, otherwise normal Tab
- `<S-Tab>`: Dedent (unindent) current line

**Normal Mode:**
- `<Tab>`: Normal Tab
- `<S-Tab>`: Open Oil file explorer

**In Oil.nvim:**
- `<Tab>`: Select file/directory
- `<S-Tab>`: Go to parent directory

### Clipboard / Registers

Yanks (`y`) go to the system clipboard, while deletes (`d`, `x`, `c`) stay in internal registers.

| Keymap | Action |
|--------|--------|
| `y` | Yank to system clipboard |
| `Y` | Yank to end of line to system clipboard |
| `p` | Paste from internal register (last delete/yank) |
| `"+p` | Paste from system clipboard |

### Misc

| Keymap | Action |
|--------|--------|
| `<Esc>` | Clear search highlights |
| `<leader>?` | Buffer local keymaps |

## Zsh prompt

You can type while Git status loads. The prompt fills in the Git section
when the [background check](zsh/zsh-async/) finishes.

## Time Machine logs (macOS)

Use `tm-logs` for backup activity or `tm-errors` for errors and faults.
Press `Ctrl-C` to stop.

## Zsh Keybindings

| Keymap | Action |
|--------|--------|
| `Ctrl+e` | Edit current command in `$EDITOR` |
| `Up/Down` | Smart history search (type partial command first) |
| `Delete` | Forward delete character |
