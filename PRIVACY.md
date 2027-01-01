# Panhue privacy notice: Sign in with ChatGPT

Version 2, effective January 1, 2027

This notice is about your data when you choose "Continue with ChatGPT" for AI
titles. It does not cover the other AI connection, an OpenAI API key (not checked
live), which sends to OpenAI under OpenAI's own terms for your API account.

Panhue is open-source software by Joey Yoo. It runs on your Mac. It has no
server of its own and no usage tracking. Its author receives none of the data
described here unless you send it to them yourself.

In short: if you accept, you sign in with OpenAI, and for projects you allow,
Panhue sends OpenAI a project label, a branch label you set and a few command
names to get a short pane title. Sign-in details are saved on your Mac.

## If you say no

Panhue starts no ChatGPT sign-in, sends nothing for ChatGPT titles and saves no
new account details. Ordinary titles keep working, and nothing else is billed in
ChatGPT's place.

Saying no does not disconnect what you already have:

- A ChatGPT sign-in saved before this version of the notice stays paused, also
  if you connect another service. Installing this version cuts its saved
  connection down to what is needed to stop or remove it. An account list made
  earlier is kept as it is.
- A saved OpenAI API key connection keeps working. A Gemini or Claude connection
  saved by an earlier version sends nothing in this one, whatever you answer.
- If signing out of a connection you had already replaced failed earlier,
  `--connect` may try that sign-out again before it shows this notice.

## What Panhue receives from OpenAI

- When your browser returns from sign-in: a one-time sign-in code and a client
  ID, which is OpenAI's number for your registration of Panhue.
- An access token, usually a refresh token, the time the access token expires
  and the permissions granted.
- A signed identity token with your account identifier, usually your email
  address, and technical fields. It may carry other profile details, such as
  your name. Panhue checks it and keeps only the identifier and email address.
- OpenAI's public sign-in settings and signing keys, to check that token.
- The list of models your plan offers.
- The titles, and short error codes when a request fails.

## What Panhue keeps on your Mac

In your Mac's keychain: the access token, refresh token, expiry time, account
identifier and whether plan use is allowed.

In `~/.config/panhue`:

- `ai.json`, the current connection: account identifier, email address (or the
  identifier again if there is none), client ID, model, the address requests go
  to, the number of the notice you accepted and whether plan use is off.
- `ai-accounts.json`, every account you have signed in to: client ID, account
  identifier, email address, whether plan use was allowed and whether you have
  seen the first-use message. A sign-in you did not finish can leave its client
  ID here, and one you finished but did not keep leaves the account details.
- `ai-owned.json`: a copy of the connections that may still have a saved sign-in
  or key, so that they can be removed.
- `ai-projects`, for each project you allow: its folder path, your label and
  when you allowed it. For a branch: the folder path, the branch's real name and
  your label. The real branch name and folder path are not sent as such.

In `~/.local/state/panhue`:

- `ai-host-id`, a random installation ID made the first time you try to sign in.
- `ai-last`, the time and outcome of the last title request.
- `ai-requests`, the times of recent requests, to limit how often they are made.
- `ai-paused`, why requests are paused and when to try again.
- Empty lock files and, while a sign-in window is being opened, a short script
  with your home folder's path.

A title is shown in the pane that asked for it. Panhue does not save it to a
file.

The files holding account data are created so that only your Mac user account
can read them. Software running as you, an administrator or a backup may still
get at them. Your terminal or browser may keep what is shown during sign-in,
including your email address and the installation ID.

Panhue uses all this to sign you in, list your models, make titles, limit and
pause requests, remember your accounts and choices, and remove access again.

## When Panhue contacts OpenAI, and what it sends

OpenAI also sees what any internet request shows, such as your IP address.

1. Signing in, after you accept this notice. Your browser opens OpenAI's page
   with the installation ID, the name "Panhue" (or your client ID when you sign
   in again), a return address on your own Mac, the OpenAI service address,
   random values that protect the sign-in and these permissions: `openid`,
   `profile`, `email`, `offline_access`, `resource.invoke` and
   `chatgpt.tokens.use.direct`. The first three identify you. The last three let
   Panhue stay signed in and use your plan.
2. Finishing sign-in. Panhue sends the one-time code, client ID, return address
   and a matching secret, and fetches OpenAI's sign-in settings and keys.
3. Setup, if you let Panhue use your plan. With your access token, Panhue asks
   for your model list. Then, only if you say yes, it sends one fixed test: the
   project "sample" and the commands `git status` and `pnpm test`.
4. Titles, on its own while you work, only for projects you allow. A pane asks
   after five recognized commands, or when you move to another allowed project.
   It sends the project label, your branch label and up to five command names
   such as `git status`, with your access token, the model name and a fixed
   instruction. Panhue adds no command arguments, folder paths, file contents or
   output. A label holds whatever you type, and the project label is the
   folder's name unless you choose another.
5. Staying signed in. When the access token is about to expire and a title is
   due, Panhue sends your refresh token and client ID for a new one.
6. Signing out. Panhue sends your refresh token and client ID when you
   disconnect, remove an account, uninstall or switch accounts or services, and
   when a new sign-in is not kept, for example because you declined the test. It
   skips this if it could end the sign-in you are now using.

`--manage-usage` opens ChatGPT's usage settings in your browser. Installing or
updating by itself, opening a pane and reading this notice contact no one.

`wtitles forbid` stops a project. A request that has not been sent is then not
sent, and no token is refreshed for it. One already sent cannot be recalled.

Panhue sends this data to no one but OpenAI.

## What OpenAI may keep

Title requests count against your ChatGPT plan and ask OpenAI not to store the
reply. That does not mean OpenAI keeps nothing. Panhue does not know how long
OpenAI keeps what it receives, where it processes it or what else it uses it
for. The installation ID says nothing about you or your hardware, but OpenAI can
connect it to your sign-in. OpenAI handles data under its own terms and privacy
policy, which say how to ask OpenAI about your data:
https://openai.com/policies/privacy-policy/

## How long it stays, and how to delete it

Data on your Mac stays until something below removes or replaces it. Panhue
does not delete it after a set time.

Tokens stay until you disconnect, remove the account, uninstall, switch accounts
or services, or Panhue tries to renew them and learns that ChatGPT has ended the
sign-in. A paused sign-in from before this notice stays until you keep a new
ChatGPT connection or remove it.

Run `~/.local/share/panhue/install` with:

- `--disconnect`. Asks OpenAI to end the sign-in. Deletes all saved sign-ins and
  keys, the connection, allowed projects, last outcome, request times and pause.
  Keeps the account list and installation ID.
- `--accounts`. Removes one account from the list, with its sign-in. If you are
  connected with it, this also disconnects and forgets allowed projects.
- `--uninstall`. Disconnects, then removes the account list and the program. It
  keeps the installation ID, your private rules and settings, backups of your
  shell and Ghostty settings files in `~/.local/share/panhue-backups` (with
  anything private that was in them), remembered colors in
  `~/.local/state/panhue/projects` (with project folder paths), the theme cache
  in `~/.cache/panhue` and empty lock files.

A request already under way can still save its outcome afterwards. If Panhue
says something could not be removed, run the command again. If it says OpenAI
did not confirm a sign-out, remove Panhue in ChatGPT's settings. Do the same if
you think a token was exposed.

To delete the installation ID, uninstall first, then remove
`~/.local/state/panhue/ai-host-id`. Until you do, a later install reuses it.

None of this deletes what OpenAI has already received, or its record of your
registration.

## Age, and other people's data

Panhue does not ask for or check your age. OpenAI has its own rules for ChatGPT
accounts. Keep other people's personal information out of project and branch
labels, and never include a child's. Check that your employer allows this before
you allow a work project.

## Changes to this notice

The version and date are at the top. Panhue does not update itself or send you
messages. If a new version of Panhue changes what is collected, kept or sent, it
carries a new notice version, and ChatGPT titles pause when you install it until
you accept that notice with `--connect`. Read the notice again at any time with
`--privacy`.

## Questions, private requests and security reports

For a private privacy question or request, or to report a security concern, use
GitHub's private report form for Panhue:
https://github.com/maerory/panhue/security/advisories/new

GitHub calls it vulnerability reporting. Use it for privacy too, and begin the
title with "Privacy". You need a GitHub account. The report is not public, and
GitHub handles it under its own privacy statement. No reply time is promised.

If the form is not available, open an issue asking for a private way to make
contact, and put no details in it. Issues are public:
https://github.com/maerory/panhue/issues

Never send a password, key or token in either place.
