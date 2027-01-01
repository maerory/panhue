# AI titles (optional)

[Back to the README](../README.md) · [ChatGPT privacy notice](../PRIVACY.md)

After a few commands, or when you move to another project, an AI service can
replace the command in the title with a short description, such as
`Wed Dec 30 3:16 PM · docs · Building the docs`. The start time and folder stay.
The ordinary title always shows first, and stays if anything goes wrong.

### Connect

Run this in Terminal, or ask your coding assistant to run it. Panhue asks its
questions only in a terminal it can tell is yours; otherwise, as for an assistant,
it opens a Terminal window so that what you type stays out of the assistant's transcript:

```sh
~/.local/share/panhue/install --connect
```

It needs the Python that comes with Apple's developer tools
(`xcode-select --install`). Panhue offers two ways to connect, both to OpenAI:

| Choice | What you need | Who bills |
|---|---|---|
| Continue with ChatGPT | An eligible ChatGPT plan (Plus or Pro may be required). You accept the [privacy notice](../PRIVACY.md), then sign in on OpenAI's page. | Your plan's usage |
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
is kept; see the [privacy notice](../PRIVACY.md).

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
