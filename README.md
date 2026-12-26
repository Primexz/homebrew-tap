# Primexz Homebrew tap

[Anki](https://github.com/Primexz/anki) gives coding agents persistent, searchable memory across sessions.

## Install

Anki supports Apple Silicon Macs and Linux on x86_64 or ARM64.

**From source** · If no signed release is [listed](https://github.com/Primexz/anki/releases), build from `master`. You need repository access and, on macOS, the Xcode Command Line Tools.

```sh
brew install --HEAD primexz/tap/anki
```

**Stable** · Use this command for published signed binary releases.

```sh
brew install primexz/tap/anki
```

## Start Anki

Stop any foreground `anki serve` first. Run `anki init` once. Use your logged-in account without `sudo`. Homebrew starts Anki immediately and at login. The service uses `~/.anki` by default.

```sh
anki init
brew services start primexz/tap/anki
anki doctor
```

Open [Anki on localhost](http://127.0.0.1:7391/) and sign in with the owner token from `~/.anki/owner.token`. Keep it private.

## Manage the service

| Action | Command |
| --- | --- |
| Status | `brew services info primexz/tap/anki` |
| Stop | `brew services stop primexz/tap/anki` |
| Restart | `brew services restart primexz/tap/anki` |
