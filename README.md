# Personal Dotfiles

This is my personal dotfiles repository. These configurations are tailored specifically to my workflow and preferences.

## ⚠️ Warning

**Breaking changes may occur at any time without notice.** This repository is maintained for my personal needs, and I make changes whenever they suit my workflow.

These dotfiles are designed for my personal use and are unlikely to be useful to anyone else. They contain configurations specific to my machine, workflow, and preferences.

### If You Still Want to Use This

If you find something useful here and want to use it:

1. **Fork this repository** - Don't use it directly
2. **Make your own modifications** - Adapt it to your needs
3. **Review changes carefully** - Before pulling in any new commits from upstream, examine what has changed
4. **Expect breaking changes** - I don't maintain backwards compatibility

Seriously though, you're probably better off starting from scratch or finding a more general-purpose dotfiles repository as a base.

## What's Included

- Neovim configuration
- Shell configurations
- Git settings
- Other development environment customizations

## Ghostty Theme

The [SubMonokai theme repository](https://github.com/scruffydan/submonokai) is
bundled in `submonokai/` as a Git subtree, including its other app themes and fonts.
A normal clone or pull includes the committed theme files; no separate checkout,
submodule setup, or theme symlink is needed.

```sh
# With dotfiles cloned at ~/dotfiles, include its Ghostty config once.
./ghostty-install.sh
```

Ghostty loads `~/dotfiles/submonokai/SubMonokai.ghostty` directly. The installer
preserves local config settings, respects `XDG_CONFIG_HOME`, and is safe to rerun.
An older `themes/SubMonokai` symlink can remain; this config no longer uses it.

### Automatic updates

Make theme changes in the standalone SubMonokai repository and merge them into
its `master` branch. The **SubMonokai** GitHub Actions workflow checks that branch
hourly and commits subtree updates directly to this repository's `master` branch.
It uses the built-in `GITHUB_TOKEN`; no additional secret is required.

After the workflow succeeds, pull dotfiles normally and reload Ghostty to use the
updated theme. The scheduled check is not instantaneous and GitHub can delay it.
You can also run the workflow from the Actions tab. GitHub disables schedules in
public repositories after 60 days without activity; re-enable the workflow there
if needed. Automation starts once its workflow is merged into `master`.

To refresh the subtree locally instead, start with a clean working tree and run:

```sh
sh scripts/sync-submonokai.sh
```

This creates local subtree commits when upstream has changed; review and push
them normally. Edit themes upstream rather than inside the bundled copy to avoid
merge conflicts. If synchronization fails, the last committed version stays
available; check the workflow logs before expecting newer colours from a pull.
Merge subtree import/update PRs with a merge commit so Git retains their subtree
metadata; do not squash or rebase them.

For Rex, run **Import Theme File** in its command palette and select
`submonokai/SubMonokai.ghostty`. For iTerm2, import
`submonokai/Submonokai.itermcolors`. For macOS Terminal, import
`submonokai/SubMonokai.terminal` in **Settings → Profiles**. Imports are separate
from the Git sync; re-import to apply theme changes. Automatic app-level
synchronization is not verified.

## Karabiner-Elements

On macOS, quit Karabiner-Elements and run the installer from `~/dotfiles`.

```sh
./karabiner-install.sh
```

The installer backs up an existing directory under `~/.config/karabiner.backup.*`
and links `~/.config/karabiner` to `~/dotfiles/karabiner`. It is safe to rerun.
To keep imported rules available in Settings, copy the files you want from
`assets/complex_modifications/` in the backup to the same folder in `~/dotfiles/karabiner/`.

Karabiner [watches the whole directory](https://karabiner-elements.pqrs.org/docs/manual/misc/configuration-file-path/).
After linking, restart its background service once so it watches the new location.
On Karabiner-Elements 17.0.0, run

```sh
launchctl kickstart -k "gui/$(id -u)/org.pqrs.service.agent.Karabiner-Console-User-Server-v3"
```

If your version uses a different service name, log out of macOS and back in.
Changes made in Settings will appear in
[`karabiner/karabiner.json`](karabiner/karabiner.json). Git ignores automatic backups.

## Rex Setup

Rex can replace Ghostty and tmux for local work on macOS. Install the
[Rex Mac client](https://www.superlogical.com/rex/docs/installation), then run:

```sh
./rex-install.sh
rex config check
rex config reload
```

With dotfiles checked out at `~/dotfiles`, the installer adds a Lua
`dofile()` include to `${XDG_CONFIG_HOME:-$HOME/.config}/rex/init.lua`.
It is safe to rerun. Any existing settings in that file run after the
shared bindings. If `init.lua` is already a symlink, replace it with a
regular config file before running the installer.

On macOS the installer, and every Rex config load, applies the
[Rex app preferences](rex/macos-preferences.js). The installer also installs
missing faces of the bundled SauceCodePro Nerd Font Mono in
`~/Library/Fonts`, and the preferences set the terminal font to that family at 16 pt.
Quit and reopen Rex to pick up the settings. They include the Classic tinted interface,
an always-visible top toolbar, and compact panes with headers on hover.
Changes to pane borders and inactive pane dimming in Rex Settings survive
config reloads. If an earlier setup saved custom values, reset them once to
use Rex's defaults.

Terminal settings include smooth scrolling and resizing, plus copy on selection.
The cursor has rounded corners, smooth movement, and the Warp shader.
The experimental Quick Terminal replaces Ghostty's
and drops from the top of the display with the mouse at 80% width and 50%
height, with its toolbar on hover.
`rex/init.lua` binds ``Cmd-` `` to toggle it from any app.
Auto appearance uses Merino Light and
SubMonokai with both extended palettes enabled. On a new Mac, use **Import
Theme File** to add and select the bundled SubMonokai theme as described above.
Later installer runs select the existing import by name.

Rex uses `Ctrl-a` as its prefix. A few familiar tmux keys apply to Rex tabs
and panes:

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

Keys marked "repeats" work like tmux `bind -r`: after the first press, Rex
enters a nav mode where `n`, `N`, `Ctrl-h/j/k/l` and `H/J/K/L` keep working
without the prefix. Press `Esc` to leave the mode.

Move between Neovim splits with `Ctrl-w h/j/k/l` and return to the previous
split with `Ctrl-w p`. Sidekick opens its CLI in a Neovim terminal.

The first session on an empty Rex server becomes `main-<hostname>`, using
the short hostname (for example, `main-studio` on `studio.local`). If the
hostname is unavailable, the name defaults to `main`. Rex can't distinguish
a generated name from one you pass to `rex new work`. To choose another name,
rename the first session after it opens (`Ctrl-a .`). Opening later sessions
preserves that choice and their names.

A local `rex do --all` process watches for new sessions while the server runs.
On startup it moves `main-<hostname>` to the front if it exists. Otherwise,
it gives that name to the first session.
To apply this to a running server, choose **Put this host's main session first**
from the command palette (`Cmd-Shift-P`).

### Remote tmux from Rex

Connect over SSH and attach to or create a tmux session on the server:

```sh
ssh -t server 'tmux new-session -A -s main'
```

With these dotfiles on the server, press `Ctrl-a Ctrl-a` to send the remote
tmux prefix, then press the tmux command key. Stock tmux uses `Ctrl-b`.
If the host cannot resolve Rex's `xterm-rex` terminal type, run the SSH
command with `TERM=xterm-256color`.

Existing tmux servers retain the old bare navigation bindings after a
config reload. A fresh tmux server starts with native Neovim split
navigation and the prefix-based tmux pane bindings.

## Tmux Theme

`tmux.conf` sources `~/dotfiles/submonokai/SubMonokai.tmux.conf` for its palette,
status colours and window labels, pane backgrounds and focus dimming, menus,
popups, and borders. Keybindings, terminal capabilities, status position, and
other behaviour stay in `tmux.conf`.

Edit the tmux export in the standalone [SubMonokai repository](https://github.com/scruffydan/submonokai),
then use the same subtree sync described above to bring it into dotfiles.
Reload tmux with `<prefix> r` after pulling an update. Requires tmux 3.8+.
The native dark palette supplies named colours, while explicit styles preserve
the original appearance: dim charcoal menus/popups with bright borders, yellow
normal active pane borders, orange/cyan tree previews, and red copy-mode marks.
The orange active-window tab, status colours, pane backgrounds, and focus dimming
also stay the same. See the bundled theme's README for details.

## Zen Setup (macOS only)

Quit Zen, then configure its private-window shortcut, workspace container
routing, and preference syncing:

```sh
./zen-macos-install.sh
```

This macOS-only installer updates every profile under
`~/Library/Application Support/zen/Profiles/`. For a custom macOS profile, pass
the profile directory shown in `about:support` (multiple directories are accepted):

```sh
./zen-macos-install.sh "/path/to/zen/profile"
```

Run this once on each Mac, then reopen Zen. The script is safe to rerun and:

- Sets **Command-Shift-N** to open a private window, replacing Command-Shift-P.
  It clears the conflicting New Blank Window shortcut and preserves other
  custom shortcuts in `customKeys.json`. These shortcuts are local to each
  profile and do not sync, so run the installer on every Mac where you want them.
- Enables `zen.workspaces.force-container-workspace` through `user.js` so tabs
  opened in a container use the workspace assigned to that container, and opts
  the setting into Settings sync.
  In Zen 1.24.1b, moving an existing tab between workspaces does not change
  its container.
- Enables PiP preference syncing through `user.js`, preserving existing entries.

Settings sync must be enabled on each Mac. Run the installer on each Mac to
allow both preferences to sync.

For PiP, the script enables syncing only; enable
`media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled`
in `about:config` on one device to sync its value. Both sync opt-ins are reapplied
at startup through `user.js`, along with enabling workspace container routing.

## Requirements

### Neovim Configuration

This configuration targets Neovim 0.13. Run `:checkhealth` after installation.

Neovim's experimental UI2 groups notifications and ordinary editor messages
in a rounded window at the bottom right. The window uses up to a quarter of
the editor height. Each message disappears after three seconds. Use
`<leader>fn` to open the message history (`:messages`).

The statusline shows Neovim's average progress and task count alongside active
language server tasks such as indexing. Each server reports its own task title
and may include a percentage. The progress display disappears when work ends.

From the repository root, run `nvim --clean --headless -l tests/nvim_lsp.lua`
to test the global LSP toggle. Once the plugins are installed, run
`nvim --clean --headless -l tests/nvim_progress.lua` to test statusline progress.

- **Nerd Font** - Required for Neovide and icons in which-key, Oil, and other plugins
  - macOS: `brew install --cask font-sauce-code-pro-nerd-font`
  - Linux/Windows/FreeBSD: Download from [Nerd Fonts](https://www.nerdfonts.com/font-downloads)

### Terminal Requirements

- **Kitty Graphics Protocol support** - Required for image previews in Neovim (Oil, Snacks image viewer)
  - Supported terminals: ghostty, kitty, wezterm (limited)
  - Your terminal (ghostty) supports this

### Tmux Requirements

- **tmux** (>= 3.8) - Required for the native theme palette
- **fzf** - Required for fuzzy finding sessions
- **grep** - Required for filtering session list (standard on most systems)

The **Move Window to Session** menu shows names and targets sessions by ID.

### Neovim Dependencies

- **SauceCodePro Nerd Font** - Required for icons (same as Neovim requirement)
- **ripgrep (rg)** - Required for snacks.nvim picker grep and grug-far.nvim search/replace; optional for `:grep` command (falls back to system grep if not available)
- **fd** - Required for snacks.nvim explorer picker
- **C compiler** (gcc/clang) - Required for treesitter parser compilation (typically pre-installed on macOS and FreeBSD)
- **tree-sitter-cli** (0.25.0 or later) - Required for nvim-treesitter main branch
  - macOS/Linux: Auto-installed by Mason on first launch
  - FreeBSD: Install via `pkg` (Mason doesn't have FreeBSD binaries)
- **git** - Required for lazy.nvim plugin manager and gitsigns
- **ImageMagick** - Required for snacks.nvim image rendering (non-PNG formats, enables image previews in Oil with `<C-p>`)
  - macOS: `brew install imagemagick`
  - FreeBSD: `pkg install ImageMagick7`
  - Ubuntu/Debian: `apt install imagemagick`
- **bash** - Required on FreeBSD for codediff.nvim build script (no pre-built FreeBSD binaries)
  - FreeBSD: `pkg install bash`
- **awk** - Used in tmux status bar (typically pre-installed on macOS, Linux, and FreeBSD)

### LSP Support

LSP (Language Server Protocol) support is available on macOS, Linux, and Windows via Mason. FreeBSD is not supported as Mason doesn't provide FreeBSD binaries - the LSP configuration is automatically skipped on unsupported platforms.

**Auto-installed LSPs:**
- `lua_ls` - Lua language server
- `marksman` - Markdown language server
- `harper_ls` - Grammar checker for comments and markdown
- `terraformls` - Terraform language server
- `bashls` - Bash language server (uses shellcheck for diagnostics)
- `shellcheck` - Shell script linter (used by bashls)

**How it works:**
- `nvim-lspconfig` provides default configs (cmd, filetypes, root_markers) for 300+ servers
- `mason-lspconfig` auto-enables servers installed via Mason
- Custom settings go in `nvim/after/lsp/<server_name>.lua` (overrides defaults)

**Adding more LSPs:**

1. Install the LSP server via Mason: `:Mason` -> search -> `i` to install
2. Restart Neovim - the server will be auto-enabled with nvim-lspconfig defaults
3. (Optional) Add custom settings in `nvim/after/lsp/<server_name>.lua`:
   ```lua
   return {
     settings = { ... },  -- Only specify what you want to customize
   }
   ```

**Note:** Most LSPs (pyright, ts_ls, bashls, jsonls, yamlls) require Node.js to be installed.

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

Leader key is `<Space>`.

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

Uses ripgrep (`rg`) as the external grep program with sensible defaults. Falls back to system `grep` if ripgrep is not installed.

**Basic Usage:**

| Command | Action |
|---------|--------|
| `:grep "pattern" .` | Search for pattern in current directory |
| `:grep "pattern" src/` | Search in specific directory |
| `:grep! "pattern"` | Search without auto-opening first result |

**Tips:**
- Results open in the quickfix list (use `<leader>qo` to open)
- Navigate results with `]q`/`[q` or `:cn`/`:cp`
- Use `:cdo s/old/new/gc` to replace across all matches with confirmation
- Note: grepformat is configured to navigate to line only (not exact column) for better `:cdo` compatibility

**Search and Replace Workflow:**

```vim
" 1. Search for pattern
:grep "old_function" .

" 2. Review matches in quickfix (use <leader>qo to open)
" 3. Replace in all matched files with confirmation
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

**Notes:**
- `:cdo` runs on each quickfix entry (can run multiple times per file if multiple matches)
- `:cfdo` runs on each file once (more efficient for whole-file replacements)
- Always use `:copen` first to review matches before bulk replacing
- The `\| update` saves files after replacing (optional)

**Configuration:**
- Hidden files are included by default
- `.gitignore` is respected by default (toggle with `<leader>tG`)
- Smart case matching (case-insensitive unless uppercase used)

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

**In grug-far buffer** (mappings use `<localleader>`; your `maplocalleader` is set to `\\` by default in `nvim/init.lua`):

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

Provides syntax-aware text objects using treesitter. These work with any operator (`d`, `y`, `c`, `v`, etc.) and allow you to select, delete, yank, or change code structures based on their semantic meaning rather than just brackets or whitespace.

**Text Object Selection** (use with operators like `d`, `y`, `c`, or in visual mode):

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

**Git Integration:**

CodeDiff is configured inside Neovim and used by Neogit as the diff viewer.
Git CLI difftool and mergetool use built-in `nvimdiff`:

```bash
git difftool           # Compare files using nvimdiff
git mergetool          # Resolve merge conflicts using nvimdiff
```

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

Blink.cmp provides the completion menu with sources from LSP, snippets, buffer text, and file paths. All sources are combined and ranked by relevance. The source name (LSP, Buffer, etc.) is shown next to each item.

| Keymap | Action |
|--------|--------|
| `<Enter>` | Accept completion |
| `<Tab>` | Next item (when menu visible) |
| `<S-Tab>` | Previous item (when menu visible) |
| `<C-j>` | Next item |
| `<C-k>` | Previous item |
| `<C-e>` | Cancel completion |
| `<C-Space>` | Trigger completion manually |

**Toggles:**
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

The prompt accepts input while Git status loads. Each new prompt starts with
the Git section blank and fills it in when the current check finishes.
The full [zsh-async v1.8.6 source snapshot](https://github.com/mafredri/zsh-async/tree/v1.8.6)
is bundled alongside syntax highlighting.

After the Git revision, `+` marks staged changes, `*` marks unstaged changes,
and a single `?` marks untracked files or directories. The arrows `↑` and `↓`
show how many commits the branch is ahead of or behind its upstream.

## Public IP

Run `pub-ip` to print the address Cloudflare sees for your connection.
Use `pub-ip -4` for IPv4 or `pub-ip -6` for IPv6. The command requires
`curl` and the proxied hostname `ip.lcars.network` with HTTPS active.

## FreeBSD updates

Run `bsdup` on a pkgbase host with Bastille 1.5.0+ and thick jails.
`bsdup` runs `pkg upgrade -y` to automatically approve FreeBSD and application
updates on the host. Keep `FreeBSD-base` enabled on the current release channel and
the `rex` repository enabled if you use the Rex multiplexer.

For each running jail, `bastille update` patches FreeBSD using Bastille's
own repository settings, so `FreeBSD-base` can stay disabled inside the jail.
`pkg upgrade -y` then updates the jail's applications. `bsdup` removes unused
dependencies automatically and stops on the first failure. Handle snapshots,
reboots and release changes separately.

## Time Machine logs (macOS)

Run `tm-logs` to stream `backupd` messages, including info, without the repetitive
`LogLimits` notices. Run `tm-errors` for errors and faults only. Press `Ctrl+C` to stop either stream.

## Zsh Keybindings

| Keymap | Action |
|--------|--------|
| `Ctrl+e` | Edit current command in `$EDITOR` |
| `Up/Down` | Smart history search (type partial command first) |
| `Delete` | Forward delete character |

## Usage

This repository is managed as my personal configuration. If you're me and setting up a new machine, you know what to do. If you're not me, you probably want to look elsewhere.
