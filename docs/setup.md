# Install, try, update and undo Panhue

[Back to the README](../README.md) · [ZIP downloads and checksums](../RELEASES.md)

Panhue requires [Ghostty](https://ghostty.org) 1.4 and zsh. Ghostty 1.4
supports macOS 13 Ventura or later; Panhue's automated tests have run on macOS
26.7.5 with Ghostty 1.4.0. Panhue uses Ghostty's built-in themes and works
offline. It contacts no one unless you connect an AI service: connecting signs
you in and sends one fixed test that you confirm, and after that only projects
you allow are sent (see [AI titles](ai-titles.md)).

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
panhue uninstall &&
brew uninstall panhue
```

If you removed the Homebrew package first, Panhue still runs; remove it with
`~/.local/share/panhue/install --uninstall`.

The same release is also a ZIP on this repository's GitHub Releases page.
[Release 0.2.1](../RELEASES.md) explains how to download and verify it. Where this
page says `./install --something`, a Homebrew install uses `panhue something`,
and `./install` alone is `panhue install`.

## Try it first

In a Ghostty pane, go to one of your Git projects and run `try` from the downloaded
Panhue folder: type its full path, or drag the file into the pane, and press Return. A
test shell opens with Panhue, without reading or changing your settings. Look at
the pane's color and title, then `cd` to another Git project inside that test
shell to see both change. `exit` returns to your own shell, with Ghostty's
configured colors.

Each test shell starts with no memory of project colors, so do not compare two of
them: they can pick the same color for different projects. The installed Panhue
shares the colors it has assigned between your panes.

## Install with your coding assistant

Put the downloaded Panhue folder on your Mac, open your coding assistant in it
and paste:

> Read README.md, and docs/setup.md if this folder has it. Run `./install --check`
> and show me what it says. Do not run anything else until I say yes. Then
> install Panhue the way I choose, and tell me how to undo it.

## Install by hand

In Terminal, go to the downloaded Panhue folder. Type `cd ` (with a space), drag the folder into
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
