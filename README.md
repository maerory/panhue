# Panhue

All the hues, one for every pane. Panhue gives each Ghostty pane a color and a
title, so you can find the right one without clicking into it.

- **Color shows where you are.** Each Git project keeps its own theme.
- **Special panes look different.** SSH to a machine you listed, long-running
  servers and tunnels, and Claude Code each get a fixed theme while they run.
- **The title shows what you are doing.** When the pane started, its folder and
  your last command, without arguments.

Panhue requires [Ghostty](https://ghostty.org) 1.4 and zsh. Ghostty 1.4
supports macOS 13 Ventura or later; Panhue's automated tests have run on macOS
26.7.5 with Ghostty 1.4.0. Panhue uses Ghostty's built-in themes and works
offline. It contacts no one unless you connect an AI service: connecting signs
you in and sends one fixed test that you confirm, and after that only projects
you allow are sent (see [AI titles](#ai-titles-optional)).

## Install with Homebrew

With [Ghostty](https://ghostty.org) and [Homebrew](https://brew.sh) installed,
paste this line into Terminal:

```sh
brew install maerory/tap/panhue && panhue install
```

Homebrew puts the `panhue` command on your Mac, and `panhue install` then does
everything described under [Install by hand](#install-by-hand): it backs up your
startup file, adds three lines and copies Panhue into your home folder. If it
stops and mentions your own color functions, run `panhue install` again with the
choice [described below](#if-it-stops-and-mentions-your-own-color-functions).

Upgrade:

```sh
brew update && brew upgrade panhue && panhue install
```

`brew upgrade` alone changes only the `panhue` command; your panes use the new
version after `panhue install`, which keeps your earlier choice.

Undo, in this order:

```sh
panhue uninstall
brew uninstall panhue
```

If you removed the Homebrew package first, Panhue still runs; remove it with
`~/.local/share/panhue/install --uninstall`.

The same release is also a ZIP on this repository's GitHub Releases page.
[Release 0.2.1](RELEASES.md) explains how to download and verify it. Where this
page says `./install --something`, a Homebrew install uses `panhue something`,
and `./install` alone is `panhue install`.

## Try it first

In a Ghostty pane, go to one of your Git projects and run `try` from this
folder: type its full path, or drag the file into the pane, and press Return. A
test shell opens with Panhue, without reading or changing your settings. Look at
the pane's color and title, then `cd` to another Git project inside that test
shell to see both change. `exit` returns to your own shell, with Ghostty's
configured colors.

Each test shell starts with no memory of project colors, so do not compare two of
them: they can pick the same color for different projects. The installed Panhue
shares the colors it has assigned between your panes.

## Install with your coding assistant

Put this folder (or the unzipped download) on your Mac, open your coding
assistant in it and paste:

> Read README.md. Run `./install --check` and show me what it says. Do not run
> anything else until I say yes. Then install Panhue the way I choose, and tell
> me how to undo it.

## Install by hand

In Terminal, go to the folder. Type `cd ` (with a space), drag the folder into
the window and press Return. Then:

```sh
./install --check
```

This only reports. It changes nothing. Then:

```sh
./install
```

Installing backs up your startup file (`~/.zshrc`), adds three lines at its end
and copies Panhue to `~/.local/share/panhue`. Open a new Ghostty window to see it.
Running it again updates Panhue without adding the lines twice.

At the end it offers to connect an AI service. Press Return to skip. When a coding
assistant runs the install, nothing is asked and AI titles stay off.

### If it stops and mentions your own color functions

Some startup files already color or title panes. `./install` then changes nothing
until you choose:

| Run | What happens |
|---|---|
| `./install --take-over-wrappers` | Panhue handles colors and titles. Your commands still do everything else they did, such as clearing proxy settings. Add the SSH names you color today to your private rules. |
| `./install --keep-wrappers` | Your functions still color while a command runs. Their titles may show the whole command, including anything secret in it. |

Panhue also checks each new pane. If it says it is off because your shell
already sets colors or titles (they can come from another file), run one of the
two commands above from your download. If it says to open a new window, you
loaded it into a shell that was already running.

If your startup file is not in your home folder (`ZDOTDIR`), run
`ZDOTDIR=/that/folder ./install`, and uninstall before moving it. It also asks
for this when your `.zshenv` runs anything (`ZDOTDIR=$HOME ./install` if your
startup file is in your home folder).

### If you cannot see titles

Ghostty can be set to hide its title bar. This shows the lines it would add to
your Ghostty settings, and asks first:

```sh
./install --show-titles
```

If your Ghostty settings load other files with `config-file`, it cannot tell
which settings are in effect, so it edits nothing.

Then quit and reopen Ghostty.

## AI titles (optional)

After a few commands, or when you move to another project, an AI service can
replace the command in the title with a short description, such as
`Wed Dec 30 3:16 PM · docs · Building the docs`. The start time and folder stay.
The ordinary title always shows first, and stays if anything goes wrong.

### Connect

Run this in Terminal, or ask your coding assistant to run it. Panhue asks its
questions only in a terminal it can tell is yours; otherwise, as for an assistant,
it opens a Terminal window so that what you type stays out of anyone's record:

```sh
~/.local/share/panhue/install --connect
```

It needs the Python that comes with Apple's developer tools
(`xcode-select --install`). Panhue offers two ways to connect, both to OpenAI:

| Choice | What you need | Who bills |
|---|---|---|
| Continue with ChatGPT | An eligible ChatGPT plan (Plus or Pro may be required). You accept the [privacy notice](PRIVACY.md), then sign in on OpenAI's page. | Your plan's usage |
| OpenAI API key (not checked live) | A key from the OpenAI developer platform. This is not your ChatGPT plan. | Your API account |

Continue with ChatGPT, as it is now, was tried once against the real OpenAI
service on January 1, 2027, at commit 55b1198. The changes made after that were
checked with local stand-ins only. The OpenAI API key connection has not been
checked live with this version, so it may fail to connect or to return a title.
Your ordinary titles stay if it does.

It first shows the service's address and what would be sent, and asks before you
sign in or enter a key; for ChatGPT it shows the privacy notice first, and Return
declines it. Signing in contacts the service, and with ChatGPT also
asks it which models your plan offers. It then shows the account (ChatGPT), the
model and one fixed test, and asks again before sending that. Keys and sign-ins
are kept in your Mac's keychain. Panhue never reads another app's login, and
uses only the connection you chose.

### ChatGPT accounts and usage

Panhue remembers which ChatGPT accounts you signed in to on this Mac. Connect
again to pick one or add another; only one AI connection is active at a time.

| Run `~/.local/share/panhue/install` with | What it does |
|---|---|
| `--privacy` | Show the privacy notice. |
| `--accounts` | List saved accounts, or remove one and sign it out. |
| `--manage-usage` | Open [ChatGPT's usage settings](https://chatgpt.com/settings/usage). |
| `--resume` | Ask ChatGPT again after a usage limit paused Panhue. |

If you do not give Panhue permission to use your plan, you stay signed in with
plan usage off: nothing is sent and nothing else is billed. Connect again and
choose the account to turn it on. After a usage limit, Panhue stops asking until
you resume; after another refusal or a sign-out, until you connect again. When
OpenAI is unavailable, it waits longer each time before trying again.

### Allow a project

Nothing is sent from a folder until you allow its Git project. Panhue first shows
the name and the address it would send to, and asks. Permission is for the
connection you have then: after connecting again, allow projects again. In a pane
in the project:

| Command | What it does |
|---|---|
| `wtitles allow docs` | Allow this project, sent as "docs". Without a name, the folder's name. |
| `wtitles branch release` | Also send the current branch, as "release". Its real name is never sent. |
| `wtitles forbid` | Stop for this project. |
| `wtitles` | Show what this folder sends. |

### What is sent, and when

The project name you allowed, the branch name you set, and up to five command
names such as `git status` or `pnpm build`. Only common developer commands count;
other command names, arguments, paths, files, output and history stay on your Mac.
A line is left out altogether if any part of it is another command, changes folder
or points a tool somewhere else, such as `cd ../x && git status` or `git -C`.

A request happens after five such commands, or when you move to another allowed
project. Opening a pane sends nothing. A pane waits a minute between requests,
all panes together make at most 12 in ten minutes, and a failed request is not
retried at once. A pane in which you ran Claude Code sends nothing from then on.

Check that your employer allows this before you allow a work project.

### Status and disconnect

```sh
~/.local/share/panhue/install --status
~/.local/share/panhue/install --disconnect
```

Disconnecting removes the stored key or sign-in and forgets allowed projects. It
also asks ChatGPT to sign out. If something could not be
removed from this Mac, Panhue says so: run the command again. An API key still
exists at its provider until you delete it there. Undo also removes the list of
ChatGPT accounts. The random installation ID OpenAI knows this Mac's Panhue by
is kept; see the [privacy notice](PRIVACY.md).

### Gemini and Claude connections from an earlier version

This version does not connect to Gemini or Claude. A connection to either that
an earlier version saved sends nothing after the update, and `--status` says so.
Its key or sign-in stays on your Mac until you remove it with `--disconnect` or
`--uninstall`, or replace it with `--connect`. Panes opened before the update
still run the old version, so close them.

Removing a Claude workspace sign-in runs Anthropic's `ant` tool, which saved it,
to sign out. If that is not confirmed, Panhue says so: it removes the local
sign-in, but its tokens may still work at Anthropic. In
[Claude Console](https://platform.claude.com/), open the account menu, choose
**Get help**, and ask Anthropic Support to revoke the old CLI sign-in.

## Undo

```sh
~/.local/share/panhue/install --uninstall
```

This removes the lines and program files Panhue added and keeps your later edits,
your private rules, the backups in `~/.local/share/panhue-backups` and the
remembered colors in `~/.local/state/panhue` and `~/.cache/panhue`. If someone
edited the lines Panhue added, it changes nothing and shows the difference.
Keep the backups folder: it is how Panhue knows its own undo script. If that
script was changed, replaced or can no longer be recognized, move it elsewhere
and run `./install --uninstall` from your download folder.
Open a new window afterwards.

The same applies if an update says it could not write the undo command or switch
back: the installed command is still the earlier one and would leave files
behind, so run `./install --uninstall` from the new download.

## Commands

Type these in any pane.

| Command | What it does |
|---|---|
| `wname Budget review` | Your own name for this pane. `wname` alone clears it. |
| `wtheme` | A different theme, until you move to another project. |
| `wtheme Dracula` | A theme by name. `ghostty +list-themes` shows the names. |
| `wpin Dracula` | Keep one theme in this pane, whatever the project. |
| `wunpin` | Follow the project again. |
| `wtitles` | What this folder sends for [AI titles](#ai-titles-optional). |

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
