<p align="center">
  <img src="assets/icon/linux/256.png" width="128" alt="Murmur's icon: two speech bubbles that leave an M between them, on green">
</p>

<h1 align="center">Murmur</h1>

<p align="center">
  A small, fast, native chat client for WhatsApp.<br>
  Named after quiet talk, and a sound that the heart makes.
</p>

<p align="center">
  <a href="#get-started">Get started</a> ·
  <a href="#keys">Keys</a> ·
  <a href="#your-data">Your data</a> ·
  <a href="docs/architecture.md">How it works</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/chat-dark.jpg">
  <img src="docs/images/chat-light.jpg" alt="Murmur's window, with the chats on the left and a conversation on the right">
</picture>

<p align="center"><sub>The invented chats of the demo.</sub></p>

Murmur is a real desktop app and not a website in a window. It is written from scratch in
[Blood](https://github.com/anomalyco/blood), down to WhatsApp's encryption. The goal is a whole
client, calls included, in under **30,000 lines of code**. A check counts them at every commit.

## What it does

- **Chats and groups:** replies, reactions, edits, mentions, forwards, stars and vanishing messages
- **Photos, videos and files:** drop them in, look at them large, and find them again
- **Voice messages:** record them, and play them at up to twice the speed
- **Search:** every message, in any order of words and with or without accents
- **[Muse](#muse) and other agents:** what they offer, ask and make, and not only their text
- **Companies:** their buttons, lists, links and cards, with a click to answer
- **Right to left:** Hebrew and Arabic, also in one line with English

Not there yet: voice and video calls, voting in polls, managing groups, and an installer.

## Muse

Agents can do more in WhatsApp than people can: they offer choices, show what they are working on and
ask before they act. The goal is **full parity with Muse**, so that whatever it does on your phone, it
also does on your Mac. Most of what happens in the chat is here already.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/muse-dark.jpg">
  <img src="docs/images/muse-light.jpg" alt="An agent asks for approval before it sends an email, and shows what it would write">
</picture>

<p align="center"><sub>An agent asks before it sends an email.</sub></p>

- **It looks like yours:** the name and the picture that you gave it
- **You see it work:** what it is doing right now, and its answer while it writes
- **It can ask:** choices are buttons, and one click answers
- **It needs your word:** before it acts, a card shows every detail, to allow once, always or never
- **It brings things:** pictures, documents, products, places, flights and sources, below its words

Still only on your phone: purchases, which Murmur can only refuse, passwords, and Muse's own pages,
such as connected apps, permissions and scheduled tasks. Those pages are next.

> [!NOTE]
> Murmur is a few days old and changes every day. It has only run on a Mac so far. Linking, reading
> and writing work with the real WhatsApp. Much of the rest has only met the invented one of our
> tests.

## Get started

You need a Mac with macOS 15 or later, and Xcode 26.

1. [Install Blood](https://github.com/anomalyco/blood#get-started), version 0.0.25.
2. Get Murmur and make the app, which takes a few minutes:

   ```sh
   git clone https://github.com/JoAz111/murmur.git
   cd murmur
   blood pkg fetch
   blood run bundle.main
   open out/Murmur.app
   ```

3. On your phone, open **Linked devices** in WhatsApp's settings and scan the code that Murmur
   shows. Your phone stays the main device, as with WhatsApp Web.

**Only want to look?** This needs no account, and never talks to WhatsApp:

```sh
open out/Murmur.app --args --demo
```

## Keys

| Key | What it does |
| --- | --- |
| ⌘ K or ⌘ F | Search everything |
| ⇧ ⌘ F | Search in this chat |
| ⌘ N | New chat |
| ⌥ ⌘ ↑ and ⌥ ⌘ ↓ | Previous or next chat |
| ⌘ ↓ | To the newest message |
| ⌘ O | Attach files |
| ⌘ C | Copy the words that you marked in a message with the mouse |
| ⇧ ⌘ A | Archived chats |
| ⌘ + and ⌘ − | Larger or smaller |
| ⌘ , | Settings |
| ⌘ W, or the red button | Hide Murmur. Messages still arrive |

## Your data

Murmur has no server and collects nothing. It talks to WhatsApp, and to nobody else, unless you let it
look up previews for the links that you send. Your chats and files are encrypted on the disk, with a
key that the Secure Enclave of your Mac locks. What you save or open from a chat is an ordinary file
again.

If something goes wrong, `out/Murmur.app/Contents/MacOS/murmur --trace` says step by step what
happened, without names, numbers, messages or keys. That makes it fit for a bug report.

## Work on it

```sh
git config core.hooksPath .githooks
blood run check.main
```

The second command runs every rule and test, against a WhatsApp that we invented. It never connects
to the real one. The code follows
[TigerStyle](https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md), and
[the architecture](docs/architecture.md) has the reasons.

## License

[MIT](LICENSE), with parts from [other projects](NOTICE.md), above all
[whatsapp-rust](https://github.com/oxidezap/whatsapp-rust). Murmur is not made, endorsed or supported
by WhatsApp or Meta.
