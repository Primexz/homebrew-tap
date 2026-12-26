# Primexz Homebrew tap

[Anki](https://github.com/Primexz/anki) gives coding agents persistent, searchable memory across sessions.

## Install

Anki supports Apple Silicon Macs and Linux on x86_64 or ARM64. Stop any foreground `anki serve` first, then run these commands once without `sudo`.

```sh
brew install primexz/tap/anki
brew services start primexz/tap/anki
```

Homebrew starts Anki in the background immediately and at each login. Run `anki doctor` and check for `"ok": true`.

Open [Anki on localhost](http://127.0.0.1:7391/) and sign in with the owner token from `~/.anki/owner.token`. Keep it private.

To build from `master`, use `brew install --HEAD primexz/tap/anki` for the first command. On macOS, install the Xcode Command Line Tools first.

## Manage the service

| Action | Command |
| --- | --- |
| Status | `brew services info primexz/tap/anki` |
| Start and enable at login | `brew services start primexz/tap/anki` |
| Stop and disable at login | `brew services stop primexz/tap/anki` |
| Restart | `brew services restart primexz/tap/anki` |
