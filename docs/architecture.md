# Architecture

Draft 3, 26 December 2026. Everything below exists apart from `call`. Nothing has met the real
WhatsApp yet.

## Goals

- One-to-one and group chats, photos, files, history, and voice and video calls on a Mac.
- All of it in Blood. Only the system's own parts are reached through native code: microphone,
  speakers, camera, video coding and notifications.
- Under 30,000 lines.

**Proposed, not decided.** These may still change: the list of what is
left out below, and starting on the Mac alone.

**Left out:** channels, communities, business tools, payments, status posts, and registering a number. Murmur links to an account that a phone already has.

## The budget

Tools, known answers, comments and empty lines are free. Generated code is not.
The numbers are first guesses and not limits: they show where we expect the weight to be, and move
as we learn. Only the total is a goal.

| Package | Does | Lines |
|---|---|---|
| `wire` | Handshake, binary message format, the Protobuf messages we use, pairing | 4,000 |
| `crypt`, `cipher` | Signal sessions and groups, signatures, media and settings encryption | 4,000 |
| `core` | What the window shows, and what it may ask for. Decides, does no I/O | 2,000 |
| `client` | Logging in, sending, receipts, retries, groups, files, history, settings. No network | 3,000 |
| `store` | The database: keys, people, chats, messages, what waits to leave | 1,500 |
| `call` | Call signals, relay, encrypted audio and video, the voice codec | 7,500 |
| `app` | The window, the threads, the network, and `app/platform` for the system's parts | 8,000 |
| | | **30,000** |

`call` is the likeliest to break the budget. The same parts take about 25,000 lines in
whatsapp-rust, before anything is left out.

## Shape

The state asks with an `Effect` and hears back with `News`. `core`, `wire`,
`crypt`, `cipher` and `call` never touch the network, the disk or the clock, so recorded data can
test them. `client` gets its database, time and randomness handed in, so several of them can talk to
each other in one sample.

```
app/              opens the window, joins everything together
  view/           what is drawn: chat list, conversation, files, search, linking
  art/            the drawings behind a conversation
  outside/        the threads: the engine with client and database, the line, and files
  studio/         paints pictures, and makes files ready to be sent
  demo/           the invented WhatsApp behind --demo and the scenarios
  platform/       each system's own parts
client/           login, sending, receiving, asking, files, history, settings, presence, photos of people,
                  and how much of it WhatsApp gets at once
store/            the tables, and what is read from and written to them
core/             chats and messages, the state, its Effects and its News
call/             signals, relay, sound, video. Not there yet
wire/             frames, addresses, nodes, handshake, pairing, what messages say
  proto/          the Protobuf messages we use
crypt/            keys, sessions, groups
cipher/           AES in CBC mode, Signal's signatures: what Blood lacks
goldens/          samples and their known answers, a folder for each package
tools/
  bundle/         makes Murmur.app
  check/          our rules and the budget
  goldens/        compares the samples, with an invented WhatsApp for `client`, and with
                  what older versions left behind for `store`
  models/         tries every order in which things can happen
  scenarios/      drives the real window off screen
docs/             this file
```

## The threads

| Thread | Owns | Waits for |
|---|---|---|
| Window | The state, what is drawn, the Keychain | The person, and news |
| Engine | `Client` and the database | Events, one after the other |
| Line | The WebSocket | Orders from the engine, and WhatsApp |
| Files | Nothing | Orders to fetch or give away a file |
| Studio | Nothing | Pictures to paint, and files to make ready |
| Visitor | Nothing | Links that we are about to send, if they get cards |

- The engine takes each event in one transaction, and hands on the orders only after it was stored.
- `--trace` tells the terminal which kinds of nodes come and leave, and every error. The client only
  lets words of the protocol through: `client/traces.blood` decides, and `traces.chat` shows it.
- Connections have numbers. What came over an earlier one is dropped.
- Photos and videos are made anew before they are sent, which leaves out where they were taken. The
  system's own programs do what Blood cannot: `sips`, `avconvert` and `qlmanage`. A video plays in
  QuickTime Player, from a copy that goes after an hour or when Murmur quits. A document is copied
  into the person's downloads and shown there, never opened.
- Our account lives in the Keychain and nowhere else. The engine waits until it is kept before it
  tells the phone that we are linked. Messages and sessions are in a database that only the person
  can read.
- That database and all files are encrypted on the disk, with a secret that the Secure Enclave locks
  and the Keychain keeps (`app/outside/secret.blood`). `Vault` encrypts the database from below, in
  XTS as disks do: it hides everything, but does not notice changes. The system does the AES for
  that (`app/platform/sectors.blood`), since Blood opens a database by reading all of it. `Safe` encrypts each file with
  GCM, which does, and hides its name. An older database is encrypted at the next start, and the old
  one goes only after the new one was compared and opened. `goldens/storage/` shows it all.
- On another Mac, or if macOS stops taking the key's `toid`, nobody can open the chats again. Murmur
  then says so and deletes nothing. The phone has to be linked anew, with an empty folder.
- Not encrypted: `choices.json`, how large files are, and what the system keeps of notifications.
- WhatsApp locks out who asks too much. So all limits are in one place, `client/pace.blood`, made of
  Blood's `ratelimit` and `schedule`: questions wait in line, a part of WhatsApp that refuses or
  stays silent is left alone for longer each time, and so is WhatsApp as a whole after a lost
  connection. Media servers get as long as their `Retry-After` says. An invented WhatsApp that has
  had enough counts what it hears in `goldens/client/too-much.chat`.
- WhatsApp may refuse a whole question for keys because of one person in it, without saying who. Then
  we ask about half as many, until that one stands alone and the others go on without them.
  `goldens/client/outlaw.chat` shows it.
- Closing the window hides Murmur, as cmd+H does, so that messages still arrive. cmd+Q quits.

What may use what. `package.blood` holds everyone to it.

| Package | Uses |
|---|---|
| `cipher` | nothing of ours |
| `crypt` | `cipher` |
| `wire` | `crypt` |
| `call` | `wire`, `crypt` |
| `core` | `wire`, `crypt`, `call` |
| `store` | `core`, `wire`, `crypt` |
| `client` | `store`, `core`, `wire`, `crypt` |
| `app` | all of them, and the system |

## Who we believe

WhatsApp's server carries everything, and could try to read along. So its word is not enough
(`client/vouch.blood`):

- A phone is known by its key. Ours gave us its own when it linked us, and never gets another one.
- A computer only counts with a signature from its phone, and one of its own. Without them nothing is
  encrypted for it, and what it writes is refused.
- When we do not know the phone, its message waits until we have asked for the key.
- Somebody else may get a new phone. Then the computers of the old one do not count any more, and the
  chat says "New security code". That is all we can do: the first key of anybody comes from the
  server, as in every WhatsApp, and we cannot compare codes yet.
- Nobody gets an old message again unless it went to them, with the keys that they had then.
- What only Muse or our phone may say has to come from them, and Muse has to know our secret.
- Not checked: the signature below WhatsApp's list of devices. The server could bring back a computer
  that was linked once and is not any more.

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
- Murmur is a linked device, as WhatsApp Web is, and never the main one. Without an account it asks
  WhatsApp for a picture to scan as soon as it opens, and shows the next one before the last gets too
  old. After the sixth it waits for a click. There is no linking by phone number.
- `core/qr.blood` draws that picture. macOS's own reader has read back every size in `scan.qr`.
- What the person chose for this computer, such as the theme, lies in `choices.json` beside the
  database: the window needs it before it opens, and it stays when the account goes. What others may
  know of us belongs to the whole account, so WhatsApp keeps that, and tells us at each login.
- A link that we send only gets a card if the person switched that on, because the page then learns
  our address. The card is looked up while they write. If it is still on its way when they send, the
  message waits up to four seconds, in the window and before it is stored, and then leaves without.
  Pages come over HTTPS only, and never from the local network. `core/page.blood` reads them.
- A voice message is recorded by the Mac and made into Opus by it. It only puts that into its own
  kind of file, so `wire/voice.blood` moves it into Ogg. Leaving the chat forgets the recording.
- Whoever sent a voice message hears once that it was listened to. Without read receipts only groups
  do, as with reading.
- What others write is cut to a sensible size in `wire/bounds.blood`, before anything else sees it.
- Unlinking deletes the messages, keys and files here. WhatsApp is told first if it can be reached,
  and gets five seconds to answer.
- The photo of a person or a group is asked for when they are in sight, and again after a day or when
  WhatsApp says that it changed. It is a few thousand bytes, so it lies in the database and is
  forgotten with the rest.

## Where the knowledge comes from

| Source | Use | Terms |
|---|---|---|
| whatsapp-rust v0.9.0 | Port `wire`, `crypt` and `call` from it, and reuse its test data | MIT, its Signal part also BSD-3-Clause |
| whatspec | What the messages look like | Check before use |
| whatsmeow | A second opinion on behaviour. Copy nothing | MPL-2.0, its Signal library GPL-3.0 |

Stay on v0.9.0. Versions up to 0.7.0 contain AGPL code. Its client layer, about sending, syncing and
retrying, is not worth porting: we write our own.

## What Blood brings, and what it lacks

Read in its source at v0.0.23, on 26 December 2026. We build with v0.0.25.

| We need | Blood has |
|---|---|
| X25519, HKDF, HMAC, SHA, AES-GCM | `std.crypto` |
| AES-CBC, Signal's signatures | Nothing. Written in `cipher` |
| AES for the database | CommonCrypto of macOS, 20 times as fast as `cipher` |
| Protobuf, WebSocket, TLS, SQLite | `proto`, `http`, `tls`, `bsqlite` |
| Waiting before trying again, caches, search | `schedule`, `cache`, `fuzzy` |
| Window, notifications, Keychain, file dialogs | `ui`, `ui.app`, `ui.desktop` |
| Changing the rate of sound, hearing whether someone speaks | `audio` |
| Microphone, speakers, camera, video coding | Nothing. Reach Apple's own through `objc` |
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
5. **Voice**, then **video**. These wait until the rest is done.
