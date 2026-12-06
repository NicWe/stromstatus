# Stromstatus

<img src="assets/icon-1024.png" alt="Stromstatus icon" width="128" align="right">

[Deutsch](README.md) · **English** · [الدارجة](README.ary.md)

**Your Mac's power draw at a glance — right in the menu bar, no clicking required.**

Stromstatus (German for *power status*) is a tiny menu-bar app for Apple-silicon MacBooks. It shows, continuously and in
one line, how many watts come in through the cable, whether the battery is charging or draining, what the system,
CPU and GPU consume and how much the Mac supplies to USB devices (e.g. a charging iPhone). A click opens the diagnosis: USB-C power-delivery contract, measured input voltage, charge limits
and *why* macOS is (not) charging, battery health and temperature, sleep settings and more.

```text
⚡ 34/36   🔋↑10   Σ 24   🔌 11   ▣ 2   ⬡ 1 W
```

*(sketch — the real bar uses SF Symbols and adapts to light and dark menu bars)*

- **Read-only, no root, no network, no dependencies.** One Swift file, compiled locally.
- **German, English or Moroccan Darija UI** (draft), chosen from your system language.
- **Free and open source** under the Apache License 2.0.

## Why?

macOS tells you a percentage and "charging" — but not that your 140 W charger only delivers 34 W because the cable
negotiated a 36 W contract; that the battery is *intentionally* draining to 80 % because of Optimized Charging; or that
a cheap power bank's voltage sags below the USB-PD tolerance. Stromstatus makes those things visible.

**Smart charging** is especially misleading when troubleshooting: you try a new charging setup — another charger, a
new cable, a power bank, the socket on a train — and suddenly the Mac draws just one watt. You immediately suspect the
source, the charger or the cable. In fact macOS (charge limit or Optimized Charging) has simply decided on its own not
to charge right now — and doesn't say so clearly anywhere. Stromstatus then shows ⏸ on the battery and the reason in
the menu, e.g. "paused – 80 % reached (Optimized Charging)".

## The menu bar

| Symbol | Meaning |
|---|---|
| ⚡ `34/36` | Power from the cable / rated power of the charger (only when plugged in). `34/36` = charger at its limit. |
| 🔋 ↑ / ↓ / 0 | Battery charging / draining / idle (balance below 3 W). The outline shows the charge level in 25 % steps. |
| 🔋 ⏸ | Charger connected, but macOS **deliberately doesn't charge** (charge limit, Optimized Charging, full). |
| 🔋 ↓6 ⏸ | Charger connected, but macOS **drains on purpose** down to the limit (e.g. Optimized Charging 100 → 80 %). Not a charger problem. |
| 🔋 ⚠︎ | Something is off with the battery — details in the menu. |
| ☕ (front) | **Stay awake** is on — the Mac won't idle-sleep. |
| Σ | Whole system (includes CPU, GPU and USB devices). |
| Connector | USB devices powered by the Mac (e.g. a charging iPhone). Appears from 3 W, disappears below 2 W. Already included in Σ — don't add it up. |
| CPU chip | CPU (package power minus GPU). |
| Cube | GPU, 10-second average. |
| ⚠︎ (front) | Charger voltage dropped below 95 % of the contract within the last minute (at > 1 A) — outside USB-PD tolerance. |

The menu shows the same values in more detail, plus the diagnosis of **charger**, **battery** and **system**, the
features **Stay awake** (like `caffeinate`) and **Stay awake with the lid closed** (`pmset disablesleep`, via the macOS
password dialog), and the **charge-reason log**. Every line is explained in the **[detailed guide in the
wiki](https://github.com/NicWe/stromstatus/wiki/Guide)**.

## Requirements

- An Apple-silicon Mac (tested on MacBook Pro M5 Pro and MacBook Air M4, macOS 27.2). Intel Macs are not supported.
- Xcode Command Line Tools (`xcode-select --install`) for `swiftc`.

Desktop Macs without a battery work, but most of the interesting information is about charging.

## Installation

```bash
git clone https://github.com/NicWe/stromstatus.git
cd stromstatus
./install.sh            # compiles to ~/.local/bin/stromstatus and starts it at login (LaunchAgent)
./install.sh remove     # stops it and removes the binary and the LaunchAgent
```

After `git pull`, simply run `./install.sh` again. There is no prebuilt binary on purpose: you compile what you can
read.

## Command line

```bash
stromstatus --print            # print all values and the diagnosis once, without the menu bar
stromstatus --charge-reason    # one Markdown table row describing the current charge state (alias: --ladegrund)
stromstatus --i18n-check .     # developer check: every UI text present in all translations (en, ary) (see AGENTS.md)
STROMSTATUS_LANG=en stromstatus --print   # force the language (de, en or ary)
```

## What Stromstatus reads — and what it changes

Everything is read without root privileges: SMC keys (cable, system, CPU+GPU, USB-C ports), IOReport (GPU energy), IORegistry
(battery, charger contract, charge-reason codes, USB devices), powerd's charge policies, `pmset`, `sysctl`. If a value doesn't exist
on a model, it shows "–"; a USB-C port without measurements gets no line at all. Details in the [guide](https://github.com/NicWe/stromstatus/wiki/Guide#how-it-works).

Stromstatus changes only two things: its own temporary "stay awake" assertion — and, only when you click it and enter
your password in the macOS dialog, `pmset disablesleep`.

## Charge reasons

macOS reveals *why* it isn't charging only as an undocumented bit mask. Stromstatus decodes the known bits and shows
unknown ones raw; whenever the state changes it appends a line to `~/Library/Logs/stromstatus/charge-reasons.log`. The
current state of knowledge is in [`docs/charge-reason-codes.md`](docs/charge-reason-codes.md) (German). Observations
from other Macs are very welcome — see [Contributing](CONTRIBUTING.md#english).

## Contributing

Issues and pull requests are welcome: fork the repository, work on a branch, open a pull request against `main`.
Details in [`CONTRIBUTING.md`](CONTRIBUTING.md#english). The development rules are in [`AGENTS.md`](AGENTS.md) (German —
the source language of this project; code comments are German too).

## License

Copyright 2026 Nico Wulff (NicWe). Licensed under the [Apache License 2.0](LICENSE); see [`NOTICE`](NOTICE). If you
redistribute or fork Stromstatus, keep the NOTICE file and its attribution.

The icon (monogram "N over W") is part of this project and covered by the same license; SF Symbols are used only
through Apple's API inside the UI, not as an icon.
