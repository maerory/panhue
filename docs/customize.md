# Using and customizing Panhue

[Back to the README](../README.md)

## Commands

Type these in any pane.

| Command | What it does |
|---|---|
| `wname Budget review` | Your own name for this pane. `wname` alone clears it. |
| `wtheme` | A different theme, until you move to another project. |
| `wtheme Dracula` | A theme by name. `ghostty +list-themes` shows the names. |
| `wpin Dracula` | Keep one theme in this pane, whatever the project. |
| `wunpin` | Follow the project again. |
| `wtitles` | What this folder sends for [AI titles](ai-titles.md). |

## How colors are chosen

| Where or what | Theme |
|---|---|
| Inside a Git project | That project's own theme, kept after restarts. A second copy made with `git worktree` counts as its own project. |
| You leave the project for an ordinary folder | The last project's theme stays. |
| A new pane outside any project | A varied dark theme. |
| SSH to a listed machine | Toy Chest |
| A server or tunnel | Gruvbox Dark |
| Claude Code | Rose Pine Dawn (light) |

The last three last only while the command runs. They show only when the line
clearly runs one such job: on its own, or with instant steps such as `cd` around
it. On a line like `sleep 60 && pnpm dev` or `claude; echo done`, the pane keeps
its normal color.

## Your private rules

Edit `~/.config/panhue/rules`, then open a new pane. Each line is a type and the
words the command starts with:

```
remote   ssh my-server
serving  my-server-command start
```

The types are `remote`, `serving` and `agent`. `remote ssh *` colors every SSH
connection. Machine names belong in this file, never in Panhue's own folder.

## Settings

Optional lines for `~/.config/panhue/config.zsh`:

```sh
PANHUE_DATE_FORMAT="%d %b %H:%M"           # how the start time looks
PANHUE_SYNTAX_COLORS=distinct              # typed commands follow the pane's theme
export CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1  # ask Claude Code not to set titles
```

## Syntax colors that follow the pane (optional)

Off unless you set `PANHUE_SYNTAX_COLORS` in the settings file above and open a
new pane. It needs
[zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
loaded in your startup file before Panhue's lines. Panhue does not install it,
and says so in a new pane if it is missing.

| Setting | What takes the theme's colors |
|---|---|
| `distinct` | Commands, options, quoted arguments, comments and unknown commands, by kind. Some themes give two kinds one color: in Rose Pine Dawn, options and unknown commands (which are also bold). |
| `quiet` | Commands and unknown commands. Options, quoted arguments and comments stay in the normal text color. |

It applies to the themes that come with Ghostty; under a theme of your own, your
styles for typed words stay. While it is on, these replace your own styles for those words. Other
words, your prompt and what programs print are not changed. A color that would be
hard to read on the pane's background is made lighter or darker. Dimming that
Ghostty applies to a pane you are not in dims these colors too. Lines already on
screen may keep their earlier color after the pane changes theme. A `#` starts a
comment only if your zsh already has `interactive_comments` on.

To turn it off, remove the line and open a new pane: your own styles are back.

## What to expect

- One Ghostty window has one title bar. It shows the pane you are in.
- While Claude Code or a remote computer is running, it may replace the title.
  Panhue's title comes back when it ends.
- "Start time" means when that pane's shell started. A restored window gets a new one.
- Pausing a command with Control-Z brings back the normal color. Resuming with
  `fg`, and commands run in the background, are not colored.
- tmux, other shells and other terminals are not supported.
- An AI title arrives a moment after the command. If you have run something newer
  by then, it is dropped.
- With syntax colors on, Panhue also sets zsh's grey suggestion text to one fixed
  grey-blue, the same on every theme.

## For contributors

Run the test suite from a Git checkout; it does not run from the release ZIP.
It needs Ghostty 1.4, zsh, Python 3, and Git. It drives zsh in a scratch home
folder with Ghostty's themes, opens no Ghostty window, and uses local stand-ins
for OpenAI, the keychain, and `ant`; it makes no account calls.

```sh
tests/run
```
