# AppDeck Plus

A fork of [Turing-Cat/AppDeck](https://github.com/Turing-Cat/AppDeck), set up as a list-style replacement for Omarchy's app grid (the dock's "all apps" grid on `Super + Alt + Space`). Plugin id: `mrjohnnycake.appdeck-plus`.

[中文](README.zh-CN.md) | **English**

AppDeck is an application launcher and window switcher for the Omarchy desktop. Search and start applications, switch between running apps, or focus a specific window—even on another workspace.

- Applications on the left; window titles and workspaces on the right.
- Fuzzy search, keyboard navigation, and mouse support.
- Chinese input and Fcitx5 support through your desktop input method.
- Request all windows of an app to close, or force-kill the app after confirmation.

## What AppDeck Plus adds

Everything above comes from AppDeck. This fork adds:

- **One alphabetical list.** Without a search, every app is listed A–Z, running or not. AppDeck's original order (running apps first, most recently used at the top) is one setting away; see [Configuration](#configuration). Search results are still ranked by how well they match.
- **Search by keywords.** Besides the name, search matches the words an app's desktop file lists under `Keywords` and `GenericName`, so `chess` finds a chess game called Mate and `browser` finds every web browser. Each typed word must start one of those words or appear in the name. Apps matched this way come after apps whose name matches.
- **App versions.** The details card shows the selected app's package version next to its id (for example `brave-origin · 1.101.63`), read with Omarchy's `omarchy-launch-versions` each time the panel opens.
- **Running filter.** The Running button in the top right (or `Ctrl + R`) hides apps that aren't running. It stays on until you turn it off or the shell restarts.
- **Uninstall.** `Ctrl + Delete` or the Uninstall button removes the selected app after a confirmation, using Omarchy's own `omarchy-remove-launcher-entry`, the same as the app grid. A package removal opens a terminal for your password, and the panel closes to make way for it.
- **A config file**, `config.toml`, for settings like the list order.

Opening the panel still selects the app you used before the current one, so `Enter` switches back to it, wherever it falls in the list.

The screenshot below is from AppDeck and shows its original order, without the Uninstall button or version.

![AppDeck application search and launch panel](preview.png)

## Installation

### Requirements

- Omarchy 4 with Hyprland / Wayland, Omarchy Shell, and Quickshell.
- An Omarchy installation that provides the `omarchy plugin` commands.
- Git to download the plugin.

No additional build step or background service is required.

### Install and enable

Run this in a terminal and confirm the installation when prompted:

```bash
omarchy plugin add https://github.com/mrjohnnycake/AppDeck.git --enable
```

If the plugin is already installed but disabled, run:

```bash
omarchy plugin enable mrjohnnycake.appdeck-plus
```

### Set an opening shortcut

Installing the plugin does not add a keybinding. Add the following to `~/.config/hypr/bindings.lua` to open AppDeck with `Super + Alt + Space` in place of the dock's app grid. `hl.unbind` replaces any existing binding for that combination; you can choose another combination instead. The second argument is the name the binding has in Omarchy's keybindings list (`Super + K`).

```lua
hl.unbind("SUPER + ALT + SPACE")
o.bind("SUPER + ALT + SPACE", "AppDeck Plus", "omarchy-shell shell toggle mrjohnnycake.appdeck-plus")
```

Reload and check the configuration:

```bash
hyprctl reload
hyprctl configerrors
```

You can also toggle the panel from a terminal:

```bash
omarchy-shell shell toggle mrjohnnycake.appdeck-plus
```

### Disable or remove

To disable AppDeck Plus without removing its files:

```bash
omarchy plugin disable mrjohnnycake.appdeck-plus
```

To uninstall it, run and confirm when prompted:

```bash
omarchy plugin remove mrjohnnycake.appdeck-plus
```

If you added the shortcut above, remove those two lines from `~/.config/hypr/bindings.lua` and run `hyprctl reload`. Restore your previous binding there if needed. The plugin does not edit your keybindings automatically.

## Usage

1. Press `Super + Alt + Space` to open the panel.
2. Type an application name and use `↑` / `↓` to select an app.
3. Press `Enter` to request an installed app to start, or focus a running app's most recently used window.
4. To choose a specific window, press `Tab` to enter the window list. Cycle with `Tab` / `Shift + Tab`, then press `Enter` to switch. You can also click a window directly.
5. To uninstall the selected app, press `Ctrl + Delete` or click Uninstall, then confirm.

Up and Down always select applications. The first Tab selects the most recently used window; subsequent presses move through the other windows. Editing the search or selecting another app exits window selection. Focusing a window on another workspace switches to that workspace and focuses the window.

The list updates as windows open, close, or move. Your window selection stays on the same window; if that window disappears, the panel asks you to select again.

Chinese input requires a configured desktop input method. While composing text, candidate keys are handled by the input method without launching an app or switching windows.

## Configuration

AppDeck Plus reads `config.toml` in the plugin folder (`~/.config/omarchy/plugins/mrjohnnycake.appdeck-plus/config.toml`). It is created from `config.example.toml` the first time the plugin runs and is not tracked by git, so updating the plugin never overwrites your settings. Changes apply as soon as you save, even with the panel open.

The file has one `key = value` per line, and `#` starts a comment. A missing or unreadable value falls back to its default.

```toml
running_apps_first = false
```

| Setting | Default | Meaning |
| --- | --- | --- |
| `running_apps_first` | `false` | `true`: running apps at the top, most recently used first, then the rest alphabetically (AppDeck's original order). `false`: one alphabetical list, running or not. Search results are always ranked by match. |

## Shortcuts

| Shortcut or action | Behavior |
| --- | --- |
| `Super + Alt + Space` | Toggle the panel, after configuring the binding above |
| Type text | Fuzzy-search application names, then match desktop-file keywords and generic names |
| `↑` / `↓` | Select the previous / next application |
| `Page Up` / `Page Down` | Select applications by page |
| `Home` / `End` | Select the first / last application |
| `Tab` | Enter window selection; then select the next window, wrapping to the first |
| `Shift + Tab` | Enter window selection; then select the previous window, wrapping to the last |
| `Enter` / Focus button | Focus the selected window, or the most recent window without an explicit selection; start an app that is not running |
| Click an application row | Focus its most recent window, or start the app |
| Click a window row | Focus that window |
| `Ctrl + U` | Clear the search |
| `Ctrl + R` / Running button | Show only running apps, or all apps again |
| `Delete` | Request all windows of the selected app to close |
| `Shift + Delete` | Open the selected app's Kill confirmation |
| `Ctrl + Delete` / Uninstall button | Uninstall the selected app after confirmation, using Omarchy's own uninstall (a package removal asks for your password in a terminal) |
| `Escape` | Clear a non-empty search; close the panel when the search is empty |

During window selection, `Delete` and `Shift + Delete` do not close anything. The Close and Kill buttons always apply to all windows of the selected app. `Ctrl + Delete` uninstalls the selected app in either mode.

Close requests a normal shutdown, so an app may still show a save prompt. Kill requires confirmation and may lose unsaved work. Uninstall also requires confirmation and warns when the app is still running. Both confirmation dialogs select their action (Kill or Uninstall) by default, as Omarchy's own dialogs do. Use `←` / `→` or Tab to change the selection, `Enter` to activate it, or `Escape` to cancel.

## License

[MIT](LICENSE). AppDeck is by [Turing-Cat](https://github.com/Turing-Cat/AppDeck); the AppDeck Plus changes are by mrjohnnycake.
