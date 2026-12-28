# Primexz Homebrew tap

[Anki](https://github.com/Primexz/anki) gives coding agents persistent, searchable memory across sessions. Both packages support Apple Silicon and Linux on x86-64 or ARM64.

## Anki Client

Connect to an existing server. Replace the example URL and paste the agent token at the prompt.

```sh
brew install primexz/tap/anki-client
anki-client connect https://memory.example.org
anki-client project list
```

The client stores settings and its token in `~/.anki-client/`. [Connect Codex or Claude Code](https://github.com/Primexz/anki#connect-an-agent).

## Anki Full

Host a server with the web UI, local embeddings and all client commands.

```sh
brew install primexz/tap/anki-full
brew services start primexz/tap/anki-full
anki-full doctor
```

Run these commands without `sudo`. Homebrew starts Anki immediately and at each login. Open [Anki on localhost](http://127.0.0.1:7391/) and sign in with the private token in `~/.anki/owner.token`.

Use `anki-full token create workstation` to issue a separate token for each trusted client. See the [deployment guide](https://github.com/Primexz/anki/blob/master/deploy/README.md) for HTTPS setup.
