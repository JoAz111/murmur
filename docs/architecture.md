# Architecture

Draft 2, 26 December 2026. So far there is the check, the goldens, AES and signatures
in `cipher`, pairs of keys in `crypt`, frames, addresses and nodes in `wire`, and the state in `core`.

## Goals

- One-to-one and group chats, photos, files, history, and voice and video calls on a Mac.
- All of it in Blood. Only the system's own parts are reached through native code: microphone,
  speakers, camera, video coding and notifications.
- Under 30,000 lines.

**Proposed, not decided.** These are the agent's choices, and wait for the owner: the list of what is
left out below, and starting on the Mac alone.

**Left out:** channels, communities, bots, business tools, payments, status posts, and registering a
number. Murmur links to an account that a phone already has.

## The budget

Tools, known answers, comments and empty lines are free. Generated code is not.
The numbers are first guesses and not limits: they show where we expect the weight to be, and move
as we learn. Only the total is a goal.

| Package | Does | Lines |
|---|---|---|
| `wire` | Handshake, binary message format, the Protobuf messages we use, pairing | 4,000 |
| `crypt`, `cipher` | Signal sessions and groups, signatures, media and settings encryption | 4,000 |
| `core` | Chats, sending, receipts, retries, history, search. Decides, does no I/O | 6,000 |
| `call` | Call signals, relay, encrypted audio and video, the voice codec | 7,500 |
| `app` | The window, storage, network, and `app/platform` for the system's parts | 8,500 |
| | | **30,000** |

`call` is the likeliest to break the budget. The same parts take about 25,000 lines in
whatsapp-rust, before anything is left out.

## Shape

As in Lubdub and Atrium: the state asks with an `Effect` and hears back with `News`. `core`, `wire`,
`crypt`, `cipher` and `call` never touch the network, the disk or the clock, so recorded data can test them.

Where things go. Only what is marked with a star exists; the rest appears with its first code.

```
app/              opens the window, joins everything together
  view/           what is drawn: chat list, conversation, search, settings, call
  outside/        network, storage and media files, and the invented WhatsApp for demos
  platform/       the Mac's own parts: microphone, camera, video, notifications, keychain
core/ *           chats and messages, the state, its Effects and its News
call/             signals, relay, sound, video
  voice/          the voice codec
wire/ *           frames *, addresses *, nodes *, handshake, pairing
  proto/          the Protobuf messages we use
crypt/ *          keys *, sessions, groups, media, settings
cipher/ *         AES in CBC mode, Signal's signatures: what Blood lacks
goldens/ *        samples and their known answers, a folder for each package
tools/
  check/ *        our rules and the budget
  goldens/ *      compares the samples
  scenarios/      drives the real window off screen
docs/ *           this file
```

What may use what. `package.blood` holds everyone to it.

| Package | Uses |
|---|---|
| `cipher` | nothing of ours |
| `crypt` | `cipher` |
| `wire` | `crypt` |
| `call` | `wire`, `crypt` |
| `core` | `wire`, `crypt`, `call` |
| `app` | all of them, and the system |

## The seams

Where parts meet, one side can be right and the other too, and the whole still wrong. So one owner
writes these, and whoever works on a part asks before changing them.

| Seam | Between | In |
|---|---|---|
| `Msg` | the window and the state | `core/state.blood` |
| `Effect`, `News` | the state, and storage and WhatsApp | `core/state.blood` |
| `Chat`, `Message`, `Delivery` | everyone who shows, stores or sends | `core/chat.blood` |
| `Node`, `Address` | the binary format, and all that talks through it | `wire/node.blood`, `wire/address.blood` |
| `KeyPair` | the handshake, sessions and pairing | `crypt/keys.blood` |

- The outside answers each `Effect` with `News`, and may be late, wrong or silent. The state copes.
- Storage decides whether a message is new, since the state only remembers what is on screen.
- A chat counts as read once its newest message has been in sight for a second, with the window in
  front. Going past a chat tells nobody anything.
- Randomness and time are passed in, as arguments.

## Where the knowledge comes from

| Source | Use | Terms |
|---|---|---|
| whatsapp-rust v0.9.0 | Port `wire`, `crypt` and `call` from it, and reuse its test data | MIT, its Signal part also BSD-3-Clause |
| whatspec | What the messages look like | Check before use |
| whatsmeow | A second opinion on behaviour. Copy nothing | MPL-2.0, its Signal library GPL-3.0 |
| whatsapp-egui | Our own earlier design for the window | Ours |

Stay on v0.9.0. Versions up to 0.7.0 contain AGPL code. Its client layer, about sending, syncing and
retrying, is not worth porting: we write our own.

## What Blood brings, and what it lacks

Read in its source at v0.0.23, on 26 December 2026.

| We need | Blood has |
|---|---|
| X25519, HKDF, HMAC, SHA, AES-GCM | `std.crypto` |
| AES-CBC, Signal's signatures | Nothing. Written in `cipher` |
| Protobuf, WebSocket, TLS, SQLite | `proto`, `http`, `tls`, `bsqlite` |
| Waiting before trying again, caches, search | `schedule`, `cache`, `fuzzy` |
| Window, notifications, Keychain, file dialogs | `ui`, `ui.app`, `ui.desktop` |
| Changing the rate of sound, hearing whether someone speaks | `audio` |
| Microphone, speakers, camera, video coding | Nothing. Reach Apple's own through `objc` |
| QR codes, for linking a phone | Nothing. WhatsApp can also link with an eight-letter code |
| Opus, WebRTC, WhatsApp's voice codec | Nothing |

## Risks

- **Bans.** Mistakes in the protocol may make us easier to notice. Spare number only.
- **Cryptography.** It can look right and still leak. Every part needs known answers before it meets
  a real message.
- **Change.** WhatsApp and Blood both change often.
- **The voice codec** was worked out from WhatsApp's own. Settle the legal side before publishing it.

## Milestones

1. **Offline.** Handshake, message format and encryption give the known answers.
2. **One message.** Link a spare number, then send and receive a text. This decides whether Murmur
   is possible.
3. **A chat app.** The window, chat list, history and search.
4. **Everything but calls.** Groups, photos, files and voice notes.
5. **Voice**, then **video**. The owner decided on 26 December 2026 that these wait until the rest is
   done. What exists of the voice codec rests on the branch `agent/voice`.
