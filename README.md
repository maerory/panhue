# Panhue

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/panes-dark.png">
  <source media="(prefers-color-scheme: light)" srcset="docs/images/panes-light.png">
  <img src="docs/images/panes-light.png" alt="Witches’ Brew in kite-notes and Adobe Moon in fern-lab. The Ghostty title shows kite-notes and git status.">
</picture>

*Illustration: two Git projects, two remembered themes. The title bar follows the active pane.*

Find the right Ghostty pane by color and title. Git projects remember their own themes; listed SSH hosts, servers, tunnels and Claude Code get temporary colors while they run.

## Install with Homebrew

On macOS 13 Ventura or later, with [Ghostty](https://ghostty.org) 1.4, zsh and [Homebrew](https://brew.sh):

```sh
brew install maerory/tap/panhue && panhue install
```

Panhue backs up your existing zsh startup file and adds three lines. Open a new Ghostty window to see it.

**Update:** `brew update && brew upgrade panhue && panhue install`. Homebrew alone updates the command, not what new panes load.

[ZIP and checksum instructions](RELEASES.md) · [Installer options and troubleshooting](docs/setup.md)

### Try it first

Run `try` from the download in a Ghostty pane for a temporary shell that leaves your settings alone. [Try it step by step](docs/setup.md#try-it-first).

### Install by hand

After [verifying the ZIP](RELEASES.md#download-and-verify), unpack it and run `./install --check` then `./install` from that folder. [Manual setup](docs/setup.md#install-by-hand) · [Setup with your coding assistant](docs/setup.md#install-with-your-coding-assistant).

## AI titles (optional)

Panhue works offline by default. Ordinary titles use the pane's start time, folder and last command, without arguments.

- **Who bills:** Continue with ChatGPT uses your eligible ChatGPT plan. An OpenAI API key bills your API account; that connection was not checked live for 0.2.1.
- **What is sent:** After you connect and allow a Git project, title requests can send its label, an optional branch label and up to five recognized command names, such as `git status`. They do not send command arguments, paths, files, output or shell history.
- **Your choice:** Sign-in contacts OpenAI, but Panhue asks before it sends a fixed setup test. Use `wtitles forbid` to stop title requests for a project. The [ChatGPT privacy notice](PRIVACY.md) covers sign-in data, storage and removal.

[Connect, check usage or disconnect](docs/ai-titles.md)

### Gemini and Claude connections from an earlier version

0.2.1 does not connect to either service for AI titles. [Remove an old connection](docs/ai-titles.md#gemini-and-claude-connections-from-an-earlier-version) and close panes opened before the update.

## Undo

With Homebrew:

```sh
panhue uninstall &&
brew uninstall panhue
```

For a ZIP install, or if you already removed the Homebrew package, run `~/.local/share/panhue/install --uninstall`. Open a new Ghostty window afterward.

[What undo keeps and how to recover](docs/setup.md#undo) · [AI data removal](PRIVACY.md#how-long-it-stays-and-how-to-delete-it)

## Using Panhue

Name a pane with `wname Notes`; keep a theme with `wpin Dracula` and go back to the project theme with `wunpin`.

[Commands, private rules, syntax colors and contributing](docs/customize.md)

If you are reading an installed copy without the guides, see [Panhue on GitHub](https://github.com/maerory/panhue).
