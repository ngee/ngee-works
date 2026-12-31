# ngee Works

One window for my Mac apps: see what is installed, open it, and see when GitHub
has a newer version.

## Why this exists

It started with a small annoyance: paying, again, for something as basic as
taking a screenshot or fixing a typo.

So I stopped paying and started building. Each app here took about a day. None
of them tries to do everything. They do the thing you actually wanted, without a
subscription, an upsell or a "Pro" button staring at you.

**Apps ~~power~~ to the people.** Take them, use them, have fun.

![ngee Works showing its apps](docs/ngee-works.png)

Inforadio, once installed, with its menu bar description:

<img src="docs/inforadio-card.png" alt="The Inforadio card in ngee Works, showing version 0.1" width="420" />

## The apps

| App | What it does | API key |
|---|---|---|
| [SnapMark](https://github.com/ngee/SnapMark) | Screenshots with arrows, numbers and redaction | Not needed |
| [CrapNuke](https://github.com/ngee/CrapNuke) | A free, open-source cleaner for your Mac | Not needed |
| [Gantty](https://github.com/ngee/Gantty) | Quick, offline roadmaps for presentations | Not needed |
| [NoTypo](https://github.com/ngee/NoTypo) | Spelling, grammar and translation in German, English and French | Groq (free tier) or Claude (paid) |
| [yPlayr](https://github.com/ngee/yPlayr) | A small YouTube music player | YouTube Data API |
| [Flowquill](https://github.com/ngee/flowquill) | Process diagrams that look good on screen and in slides, without BPMN rules | Not needed |
| [Inforadio](https://github.com/ngee/inforadio) | A small menu bar player for the rbb Inforadio or Inforadio FR live stream | Not needed |

## Install

Needs macOS 15 (Sequoia) or later.

1. Open `ngee-Works-0.2.dmg` and drag **ngee Works** onto **Applications**.
2. Open it. The app is not notarized by Apple, so macOS may block it the first
   time. Go to **System Settings > Privacy & Security** and click **Open Anyway**.

The launcher does not install the other apps. It opens the copies it finds in
`/Applications`, `~/Applications` or on the Desktop.

## Use

- **Open** starts an app. **Get from GitHub** appears if it is not installed.
- **⌘K** searches by name or description.
- **⋯** shows the app in Finder or opens its GitHub page.
- **Check for updates** asks GitHub again. It also checks on every start.
- **Get update** opens the release page. You download and install it yourself.

## How update checks work

For each app, the launcher takes the highest version among the GitHub releases
that have a `.dmg` or `.pkg` file, and compares it with the installed version.
Windows releases and drafts are ignored.

It uses the login of the [GitHub command line tool](https://cli.github.com)
(`gh auth login`) if installed in `/opt/homebrew/bin` or `/usr/local/bin`.
Without it, only public repositories can be checked. It stores no password or
token, and contacts only GitHub.

## Build from source

Needs Xcode.

    swift test        # run the tests
    ./build.sh        # build the app
    ./make_dmg.sh     # build dist/ngee-Works-<version>.dmg for Apple and Intel Macs

`build.sh` writes the app to `~/Library/Caches/ngee-works-build`, because macOS
tags files inside Documents in a way that breaks code signing. It signs with your
Apple Development certificate if you have one.

## Add an app

Add an entry to `Catalog.all` in `Sources/Catalog.swift`, and update the list in
`Tests/WorksTests/CatalogTests.swift`.

The app icons are drawn by `Icon/make_app_icons.swift`.

## Licence

MIT, see `LICENSE`.

---

## Signed, the crew

Enjoy, and may your arrows always point the right way!

```
  ┌──────────────────┐
  │  ①───────▶  ▇▇▇  │
  │  ②───▶  ▒▒▒▒▒▒▒  │  SnapMark
  └──────────────────┘
```

Enjoy, and may your Mac be forever crap-free!

```
     \  |  /
   ──  BOOM  ──
     /  |  \     CrapNuke
    [_______]
```

Enjoy, and may your roadmaps always be on time!

```
  ┌──────────────────────┐
  │ ▇▇▇▇▇       ▇▇▇      │  Gantty
  │    ▇▇▇▇▇▇     ▇▇▇▇▇  │
  └──────────▲───────────┘
          today
```

Enjoy, and may your texts have no typos!

```
  /\_/\     ✓
 ( o.o )  abc
  > ^ <   NoTypo
```

Enjoy, and have fun!

```
  /\_/\      ♪  ♫
 ( o.o )  ♪
  > ^ <   ♫  yPlayr
```

Enjoy, and may your processes always flow!

```
  ┌────────┐     ┌────────┐
  │  Idea  │────▶│  Plan  │
  └────────┘     └───┬────┘
                     ▼
                 Flowquill
```

Built in a day. Priced at nothing. ✊

```
   _________________________
  |  (o)       ~~~~~~~      |
  |   ___________________   |
  |  |  |  |  |  |  |  |  |  |
  |__|__|__|__|__|__|__|__|__|
                    Inforadio
```
