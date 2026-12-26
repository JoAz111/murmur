<img src="assets/icon/linux/256.png" width="128" alt="Two speech bubbles that leave an M between them, on green">

# Murmur

A native chat client for WhatsApp, written from scratch in
[Blood](https://github.com/anomalyco/blood). A murmur is quiet talk, and a sound
that the heart makes.

**The bet:** messages, voice and video calls in under 30,000 lines of code. The check counts them.

**Status:** early, and Mac only. Chats, groups, photos, files, voice messages to listen to, search,
notifications and settings are written. They have only met an invented WhatsApp in our tests so far,
never the real one. Calls and recording voice messages are still missing. See
[the architecture](docs/architecture.md).

## Before you use it

- **Your account can be banned.** WhatsApp does not allow unofficial clients. Use a spare number.
- **Do not trust it with secrets.** Neither Blood's cryptography nor ours has been audited.

## Build it

This needs a Mac with macOS 15, Xcode 26 and
[Blood](https://github.com/anomalyco/blood#get-started).

```sh
blood run bundle.main                 # makes out/Murmur.app, in a few minutes
open out/Murmur.app --args --demo     # invented chats, without WhatsApp
```

When something goes wrong, `out/Murmur.app/Contents/MacOS/murmur --trace` says in the terminal what
happened, step by step. Names, numbers, messages and keys are never in it, so it is fit for a bug
report.

## Work on it

```sh
git config core.hooksPath .githooks   # once per clone
blood run check.main                  # our rules, the budget and the known answers
```

The rules are in [AGENTS.md](AGENTS.md), for people too.

## License

[MIT](LICENSE). Not made, endorsed or supported by WhatsApp or Meta.
