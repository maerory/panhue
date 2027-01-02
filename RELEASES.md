# Panhue 0.2.1

Panhue 0.2.1 can be installed with one line from Homebrew and adds the `panhue`
command; see [Install with Homebrew](README.md#install-with-homebrew). Colors,
titles and AI titles work as in 0.2.0.

## Since 0.1.0

Panhue 0.2 includes per-pane Ghostty themes and titles, plus optional syntax
colors that follow the pane's theme. Syntax colors stay off until you set
`PANHUE_SYNTAX_COLORS` in `~/.config/panhue/config.zsh`. AI titles also remain
optional and require an explicit connection.

AI titles connect in one of two ways: Continue with ChatGPT, or an OpenAI API
key, which has not been checked live with this version. Gemini and Claude
connections are not part of 0.2. If 0.1.0 connected one, it sends nothing
after the update and `--status` says so; remove it with `--disconnect` or
replace it with `--connect`, and close panes that were open during the update.
See [the README](README.md#gemini-and-claude-connections-from-an-earlier-version).

Continue with ChatGPT now shows a [privacy notice](PRIVACY.md) before sign-in,
keeps a list of your accounts, and handles usage limits and sign-out. A ChatGPT
connection made with 0.1.0 stays paused until you run `./install --connect` and
accept the notice; installing the update also stops panes that are already open
from using it. Those panes still run the old version for everything else, so
close them after updating.

Panhue requires Ghostty 1.4 and zsh. Ghostty 1.4 supports macOS 13 Ventura or
later. Panhue's automated tests have run on macOS 26.7.5 with Ghostty 1.4.0.

## Download and verify

On this repository's GitHub Releases page, download `panhue-0.2.1.zip` and
`SHA256SUMS` from release v0.2.1 into the same folder. In Terminal, change to
that folder and run:

```sh
shasum -a 256 -c SHA256SUMS
```

Continue only when it prints `panhue-0.2.1.zip: OK`. Do not install a ZIP whose
checksum does not match. If Safari automatically unpacks the ZIP and moves the
original to the Trash, turn off “Open safe files after downloading” in Safari's
General settings before downloading, or restore the ZIP from the Trash before
checking it.

## First install

If you have [Homebrew](https://brew.sh), run this in Terminal:

```sh
brew install maerory/tap/panhue && panhue install
```

Without Homebrew, verify the ZIP as described above, then unpack it. In the
unpacked folder, run `./install --check` and then `./install`. To preview
Panhue without changing your settings, see [Try it first](README.md#try-it-first).

Open a new Ghostty window after installing. See the README for
[manual setup](README.md#install-by-hand) and how to
[undo the install](README.md#undo).

## Update

A Homebrew install updates as the README's
[Install with Homebrew](README.md#install-with-homebrew) section says. For a ZIP:

Download both files for the newer release into a new folder and verify the ZIP
with the command above. Unpack the verified ZIP, then follow the README's
[Install by hand](README.md#install-by-hand) steps from the new folder. Running
`./install` again updates Panhue without adding its startup lines twice.
