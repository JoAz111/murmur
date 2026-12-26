<img src="assets/icon/linux/256.png" width="128" alt="A blushing speech bubble">

# Murmur

A native chat client for WhatsApp, written from scratch in
[Blood](https://github.com/anomalyco/blood). A murmur is quiet talk, and a sound
that the heart makes.

**The bet:** messages, voice and video calls in under 30,000 lines of code. The check counts them.

**Status:** a name, an icon and a plan. There is no app yet. See
[the architecture](docs/architecture.md).

## Before you use it

- **Your account can be banned.** WhatsApp does not allow unofficial clients. Use a spare number.
- **Do not trust it with secrets.** Neither Blood's cryptography nor ours has been audited.

## Work on it

[Install Blood](https://github.com/anomalyco/blood#get-started), then:

```sh
git config core.hooksPath .githooks
blood run check.main
```

The rules are in [AGENTS.md](AGENTS.md), for people too.

## License

[MIT](LICENSE). Not made, endorsed or supported by WhatsApp or Meta.
