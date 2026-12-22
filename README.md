# Bulkhead

Dark themes for VS Code, Terminal.app, Claude's desktop app, Obsidian, Linear and Slack.

Built for TypeScript, TSX, JSON, YAML and Markdown.

## Themes

**Bulkhead Signal** is quiet charcoal. The whole interface is one surface separated by 1px hairlines, and code is mostly soft gray, with color kept for things that carry meaning.

- Keywords: indigo
- Functions: blue
- Types and JSX attributes: lilac
- JSX tags: pink-violet
- Strings: green
- Numbers and constants: orange

**Bulkhead Umbra** is neon on dark purple, after the UMBRA theme in Max SS's [Cyberpunk](https://github.com/prometheux-ar/cyberpunk). VS Code's popups and panels have neon green outlines. Text for reading is lavender in Obsidian, Claude and VS Code's Markdown, and Terminal's is green.

- Keywords: purple
- Functions, imports and control flow: blue
- Object keys and types: green, with JSON and YAML keys in pink-violet, and keys inside a JSX attribute in blue
- JSX tags: pink
- Strings: sky blue
- Numbers and parameters: yellow

The scripts for Terminal, Obsidian, Linear and Slack use Signal. Add `--theme umbra` to any of them for Umbra, such as `./install-terminal.sh --theme umbra`, and where a step below names **Bulkhead Signal**, read **Bulkhead Umbra**.

## Get it

The scripts need a Mac with `python3`. Clone the repository anywhere, and run them from its folder:

```bash
git clone https://github.com/JonathanYeeW/bulkhead.git
cd bulkhead
```

Keep the folder. You run the scripts from it again after an update.

## VS Code

```bash
./install.sh
```

Run **Developer: Reload Window**, then pick **Bulkhead Signal** or **Bulkhead Umbra** in the color theme list (Cmd+K Cmd+T).

The script builds a `.vsix` from the repository and installs it with `code --install-extension`. Don't link the folder into `~/.vscode/extensions` instead. VS Code only keeps extensions it installed itself, and marks a hand-placed one as removed on the next launch.

- **Turn it off:** pick another theme in the same list.
- **Remove it:** uninstall **Bulkhead** in the Extensions view.

## Terminal

VS Code's own terminal already uses these colors. To give Terminal.app the same ones:

```bash
./install-terminal.sh
```

It starts from a copy of your current default profile, so your font and window size stay. It makes the new **Bulkhead Signal** profile the default and applies it to open windows. macOS may ask once to let your terminal control Terminal.

- **Turn it off:** in **Terminal > Settings > Profiles**, pick another profile and click **Default**.
- **Remove it:** select it in the same list and click the minus button.

## Claude

This gives Claude's desktop app the same colors in dark mode. Light mode stays Claude's own. It doesn't need the clone, but it does need Claude Code's `claude` command:

```bash
claude plugin marketplace add JonathanYeeW/bulkhead
claude plugin install bulkhead@bulkhead
```

Sessions you start after that have Signal. For Umbra:

```bash
echo '{"theme": "umbra"}' | claude plugin configure bulkhead@bulkhead --values-stdin
```

The same command with `signal` goes back. Either one counts from the next session you start. To change the open ones too, find Bulkhead under Plugins in the desktop app's settings, and click **Update**.

To change the colors yourself, add the marketplace from your clone instead, with `claude plugin marketplace add ./` in its folder. Claude then reads the colors from that folder, so keep it where it is.

- **Turn it off:** `claude plugin disable bulkhead@bulkhead`, and `enable` to turn it back on. Either one counts from the next session you start.
- **Remove it:** `claude plugin uninstall bulkhead@bulkhead`, then `claude plugin marketplace remove bulkhead`.

A few things won't match VS Code:

- Claude adjusts the accent and status colors to keep text readable, and colors code from them.
- Permission prompts keep Claude's own look.
- Claude Code in a terminal uses the terminal's colors.

## Obsidian

This gives a vault the same colors in dark mode. Light mode stays Obsidian's own. Obsidian keeps themes per vault, so name each vault you want it in:

```bash
./install-obsidian.sh ~/path/to/vault
```

Then open **Settings > Appearance** in that vault and pick **Bulkhead Signal** under Themes.

- **Turn it off:** pick **Default** in the same list.
- **Remove it:** delete `.obsidian/themes/Bulkhead Signal` from the vault.

## Linear

Linear takes a theme only through its own settings, so you paste it in:

```bash
./install-linear.sh
```

That copies the colors. In Linear, open **Settings > Preferences** and set the interface theme to **Custom**. Under **Custom themes** pick **Import theme**, paste, name it **Bulkhead Signal** and save.

- **Turn it off:** pick another interface theme.
- **Remove it:** pick **Delete theme** in the menu beside the custom theme.

Linear takes only the background, sidebar and accent colors, and works out its own text, borders and status colors from them. If the text or borders look too strong or too faint, change **Contrast** while you edit the theme.

## Slack

Slack takes a theme only through its own settings too:

```bash
./install-slack.sh
```

That copies the colors. In Slack, open **Preferences > Appearance**. Under **Custom theme** pick **Import**, and paste.

- **Turn it off or remove it:** pick one of Slack's own themes in the same place.

Slack takes four colors: the navigation, the selected item, the presence dot and notifications.

## Update

Run `git pull` in the folder first. Then, for each app you use, with `--theme umbra` on the Terminal, Obsidian, Linear and Slack scripts if you're on Umbra:

- **VS Code:** run `./install.sh` again, then **Developer: Reload Window**.
- **Terminal:** run `./install-terminal.sh` again.
- **Claude, from GitHub:** `claude plugin marketplace update bulkhead`, then `claude plugin update bulkhead@bulkhead`. From your clone, the `git pull` is enough. New sessions have the new colors.
- **Obsidian:** run `./install-obsidian.sh` again with the same vaults. An open vault changes by itself.
- **Linear and Slack:** run the script again and import the colors again. In Linear, delete the old theme.

## Change or add a theme

Each theme is one VS Code color theme in `themes/`, and every app takes its colors from that file.

- **Change one:** edit its file. Raise `version` in `package.json` and `.claude-plugin/plugin.json`, since an install of Claude's plugin from GitHub only updates when the version goes up.
- **Add one:** copy a theme to `themes/bulkhead-<name>-color-theme.json`, set its `name`, and list it in `package.json`. Every script but `install.sh` then takes `--theme <name>`, and `install.sh` installs all of them. For Claude's plugin, add the name to the `theme` setting in `.claude-plugin/plugin.json` and to `THEMES` in `claude/hooks/register.ts`.

`obsidian/theme.css` says which color goes where in Obsidian. Claude's plugin is in `claude/`, and its `make-colors.js` and `make-colors.d.ts` are copied from Claude Code's `plugin-authoring` skill, so don't edit them. If an update to Claude leaves some colors wrong, copy them again.

## Palette

Bulkhead Signal's main colors. The names are Blueprint's.

| Role | Blueprint name | Hex |
|---|---|---|
| Background | Dark gray 1 | `#1C2127` |
| Panels and widgets | Dark gray 2 | `#252A31` |
| Hairlines | Dark gray 4 | `#383E47` |
| Comments | Gray 1 | `#5F6B7C` |
| Punctuation | Gray 2 | `#738091` |
| Text | Gray 5 | `#C5CBD3` |
| Bright text | Light gray 3 | `#E5E8EB` |
| Accent | Blue 4 | `#4C90F0` |
| Functions | Blue 5 | `#8ABBFF` |
| Keywords | Indigo 4 | `#9881F3` |
| Types | Indigo 5 | `#BDADFF` |
| JSX tags | Violet 5 | `#D69FD6` |
| Strings | Green 5 | `#72CA9B` |
| Numbers | Orange 5 | `#FBB360` |
| Errors | Red 4 | `#E76A6E` |

Bulkhead Umbra's main colors:

| Role | Hex |
|---|---|
| Background | `#100D23` |
| Sidebar | `#1E1D45` |
| Tab strip and hairlines | `#372963` |
| Popups and status bar | `#02200F` |
| Text for reading | `#B4BAFF` |
| Types, object keys in code, outlines | `#00FF9C` |
| Comments | `#6766B3` |
| Functions | `#00B0FF` |
| Keywords | `#D57BFF` |
| Strings | `#76C1FF` |
| JSX tags | `#FF5680` |
| Numbers | `#FFFC58` |
| Errors | `#FF3270` |

## License

MIT, in `LICENSE`. Signal's palette comes from [Blueprint](https://github.com/palantir/blueprint), under the Apache License 2.0. Umbra's look and most of its colors come from the UMBRA theme in [Cyberpunk](https://github.com/prometheux-ar/cyberpunk) by Max SS. Its theme file is Bulkhead's own, not a copy. The two `make-colors` files are Anthropic's, and the MIT license doesn't cover them. `NOTICE` has the details.
