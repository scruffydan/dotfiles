# SubMonokai

A dark colour theme inspired by Sublime Text's Monokai, adapted for terminals, writing, and task management. Warm charcoal backgrounds, off-white text, and bright accents carry the same palette across your apps.

![SubMonokai palette: charcoal backgrounds, off-white text, and red, orange, yellow, magenta, green, cyan, and blue accents](assets/palette.svg)

## Themes

| Application | Theme file |
| --- | --- |
| [T3-Code](#t3-code) | [SubMonokai-T3-Code.json](SubMonokai-T3-Code.json) |
| [Neovim and Lualine](#neovim-and-lualine) | [submonokai-nvim/](submonokai-nvim/) |
| [Ghostty](#ghostty) | [SubMonokai.ghostty](SubMonokai.ghostty) |
| [Rex](#rex) | [SubMonokai.ghostty](SubMonokai.ghostty) |
| [tmux](#tmux) | [SubMonokai.tmux.conf](SubMonokai.tmux.conf) |
| [Terminal on macOS](#terminal-on-macos) | [SubMonokai.terminal](SubMonokai.terminal) |
| [iTerm2](#iterm2) | [Submonokai.itermcolors](Submonokai.itermcolors) |
| [Blink Shell](#blink-shell) | [SubMonokai-Blink.js](SubMonokai-Blink.js) |
| [Ulysses](#ulysses) | [SubMonokai.ultheme](SubMonokai.ultheme) |
| [TaskPaper](#taskpaper) | [Submonokai-Taskpaper.less](Submonokai-Taskpaper.less) |

For single-file themes, open the file for your app and use GitHub's **Download raw file** button to save it. You can also download the whole repository with **Code → Download ZIP**.

## Installation

### T3-Code

1. Download `SubMonokai-T3-Code.json`.
2. Open **Settings → Appearance** in T3-Code and import the JSON as a custom theme.
3. Select **SubMonokai** and choose dark appearance.

The terminal background, foreground, cursor, and selection background match the
Ghostty export. T3-Code's custom theme format does not expose the 16 ANSI palette
colours or selection foreground, so those settings are not included.

This export is for desktop and web. The native iOS app currently supports only
built-in themes.

See the [T3-Code appearance guide](https://github.com/pingdotgg/t3code/blob/main/docs/user/appearance.md) for more theme settings.

### Neovim and Lualine

Install [scruffydan/submonokai-nvim](https://github.com/scruffydan/submonokai-nvim)
with your plugin manager, or add the [bundled plugin directory](submonokai-nvim/)
to Neovim's `runtimepath`. Requires Neovim 0.8 or newer.

```lua
vim.cmd.colorscheme("submonokai")
```

For Lualine, set `options.theme` to `"submonokai"`. See the
[plugin README](submonokai-nvim/README.md) for installation and configuration examples.

### Ghostty

Download `SubMonokai.ghostty` and save it as
`~/.config/ghostty/themes/SubMonokai` (or
`$XDG_CONFIG_HOME/ghostty/themes/SubMonokai` when set). Create the `themes`
directory if needed.

Add this line to your Ghostty config, then reload the configuration:

```ini
theme = SubMonokai
```

Remove any inline colour overrides if you want the complete theme to apply.
Fonts, keybindings, and window settings stay in your own config.

For the owner's [dotfiles](https://github.com/scruffydan/dotfiles), run
`ghostty-install.sh` at that repository's root alongside the other installers.
Those dotfiles bundle this theme and load it directly; no theme copy is needed.

[Ghostty theme guide](https://ghostty.org/docs/features/theme)

### Rex

1. Download `SubMonokai.ghostty`, or use the file from your checkout.
2. Open Rex's command palette and run **Import Theme File**.
3. Select `SubMonokai.ghostty` and apply the imported theme.

Re-import the file after changing its colours; the import is separate from
Ghostty's installation.

### tmux

Requires tmux 3.8 or newer. Download `SubMonokai.tmux.conf` to
`~/.config/tmux/SubMonokai.tmux.conf`, creating the directory if needed, then add
these lines after any appearance settings in `~/.tmux.conf`:

```tmux
set -g focus-events on
source-file ~/.config/tmux/SubMonokai.tmux.conf
```

Reload with `tmux source-file ~/.tmux.conf`. If focus events were previously off,
detach and reattach existing clients to enable focus dimming.

The export styles the status bar and window labels, pane backgrounds and borders,
copy-mode marks, menus, popups, and tree previews. Focus hooks dim the active pane
when the terminal loses focus. Keybindings, status position, status content outside
window labels, and terminal capabilities stay in your own config.

The export selects the native dark theme and defines its ten `dark-theme-*`
palette slots. Explicit styles preserve the original appearance: dim charcoal
menus and popups with bright borders, orange selections and active-window tabs,
yellow normal active pane borders, orange/cyan tree previews, and red copy-mode
marks. Status colours, pane backgrounds, and focus dimming are also preserved.
The native yellow slot holds orange for selections; the shared palette's yellow
is used explicitly for the status bar and normal active pane border.

Native palette values use tmux's literal-format modifier (`#{l:...}`), because
tmux otherwise interprets a leading `#F` in a hex colour as window flags. Palette
constants are hidden from child-process environments. Use a SubMonokai terminal
theme for matching default foreground/background colours and application ANSI
colours. The export does not change the terminal palette.

The owner's [dotfiles](https://github.com/scruffydan/dotfiles) bundle this export
and source it directly. Edit it here and sync the subtree to update those dotfiles.

### Terminal on macOS

1. Download `SubMonokai.terminal`.
2. Open **Terminal → Settings → Profiles**.
3. Choose **Import** from the action menu and select the file, or drag it into the profiles list.
4. Select the imported profile. Choose **Default** to use it for new windows.

[Terminal profile guide](https://support.apple.com/guide/terminal/import-and-export-terminal-profiles-trml4299c696/mac)

### iTerm2

1. Download `Submonokai.itermcolors`.
2. Open **Settings → Profiles**, select a profile, and go to **Colors**.
3. Choose **Color Presets → Import** and select the file.
4. Choose **Submonokai** from **Color Presets** to apply it to that profile.

[iTerm2 colour settings](https://iterm2.com/documentation-preferences-profiles-colors.html)

The iTerm2 export matches the Ghostty/Rex theme's 16 ANSI colours, background,
foreground, cursor, and selection colours. Bright white is `#EAEAEA`, matching
the default previously inherited by the Ghostty configuration.

### Blink Shell

1. Run `config` in Blink and open **Appearance**.
2. Choose **New Theme** and paste this raw theme URL:

   ```text
   https://raw.githubusercontent.com/scruffydan/submonokai/master/SubMonokai-Blink.js
   ```

3. Download and save the theme, then select it from the theme list.
4. Open a new tab or window to use the updated appearance.

[Blink customisation guide](https://docs.blink.sh/basics/customize)

### Ulysses

1. Download `SubMonokai.ultheme`.
2. On macOS, double-click the file in Finder to add it to Ulysses. On iPhone or iPad, open the downloaded file in Ulysses.
3. Select the theme in the editor's theme settings. On macOS, these are under **Ulysses → Settings → Markup**.

[Installing Ulysses themes](https://styles.ulysses.app/learn/overview)

### TaskPaper

1. Download `Submonokai-Taskpaper.less`.
2. In TaskPaper, choose **Window → StyleSheet → Open StyleSheet Folder**.
3. Copy the `.less` file into that folder and select it from **Window → StyleSheet**.
4. Use dark appearance to apply the stylesheet's dark colours.

The stylesheet uses **Source Code Pro**. Install it from the [fonts below](#fonts), or change `@font-family` in the stylesheet to your preferred font.

[TaskPaper stylesheet guide](https://guide.taskpaper.com/customizing-taskpaper/creating-stylesheets.html)

## Palette

The shared colours are listed in [SubMonokai Colors.md](SubMonokai%20Colors.md). The core background is `#272822`, text is `#F8F8F2`, and the sidebar is `#171714`.

Each app maps the palette to its own controls and theme format. The T3-Code version also includes `#B8BAB3` for muted text.

## Fonts

The repository includes two optional font families:

| Font | Files | Use |
| --- | --- | --- |
| Source Code Pro | [Fonts/SourceCodePro](Fonts/SourceCodePro) | Monospaced text; used by the TaskPaper stylesheet. |
| SauceCodePro Nerd Font | [Fonts/SauceCodePro](Fonts/SauceCodePro) | Source Code Pro with additional glyphs for terminal prompts and tools. Choose a **Mono** variant for fixed-width icons. |

On macOS, open the downloaded `.otf` or `.ttf` files in Font Book to install them, then select the family in your app's font settings. Fonts are configured separately from colours.

See the [SauceCodePro notes](Fonts/SauceCodePro/README.md), its [font licence](Fonts/SauceCodePro/LICENSE.txt), and [Adobe's Source Code Pro repository](https://github.com/adobe-fonts/source-code-pro) for upstream details.

## Contributing

New app ports and fixes are welcome. Use the [shared palette](SubMonokai%20Colors.md), name the theme for its target app when the format is ambiguous, and include installation steps in your pull request. For compatibility fixes, include the app version you tested.

### Updating the Neovim mirror

Make Neovim and Lualine changes in [submonokai-nvim](https://github.com/scruffydan/submonokai-nvim).
The [sync workflow](.github/workflows/submonokai-nvim.yml) refreshes the read-only
`submonokai-nvim/` directory from the plugin's default branch hourly at minute 13.
Each sync replaces any edits made directly in that directory. To refresh it
sooner, use **Actions → Sync Neovim theme → Run workflow**.
