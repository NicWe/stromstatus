# Stromstatus

<img src="assets/icon-1024.png" alt="Stromstatus icon" width="128" align="right">

**Your Mac's power draw at a glance — right in the menu bar, no clicking required.**

Stromstatus (German for *power status*) is a tiny menu-bar app for Apple-silicon MacBooks. It shows how many watts
come in through the cable, whether the battery is charging or draining, and what the system, CPU and GPU consume —
continuously, in one line. Click it for a detailed diagnosis: USB-C power-delivery contract, measured input voltage,
charge limits and *why* macOS is (not) charging, battery health and temperature, sleep settings and more.

```
⚡ 34/36   🔋↑21   Σ 13   ▣ 2   ⬡ 1 W
```
*(sketch — the real bar uses SF Symbols and adapts to light/dark menu bars)*

- **Read-only, no root, no network, no dependencies.** One Swift file, compiled locally.
- **German and English UI**, chosen from your system language.
- **Free and open source** under the Apache License 2.0.

## Why?

macOS tells you a percentage and "charging" — but not that your 140 W charger is only delivering 34 W because the
cable negotiated a 36 W contract, that the battery is *intentionally* draining to 80 % because of Optimized Charging,
or that a cheap power bank's voltage sags below the USB-PD tolerance. Stromstatus makes those things visible.

## The menu bar

| Symbol | Meaning |
|---|---|
| ⚡ `34/36` | Power from the cable / rated power of the charger (only when plugged in). `34/36` = at the limit. |
| 🔋 ↑ / ↓ / 0 | Battery charging / discharging / idle (balance below 3 W). The outline shows the charge level in 25 % steps. |
| 🔋 ⏸ | Charger connected, but macOS **deliberately doesn't charge** (charge limit reached, Optimized Charging, full). |
| 🔋 ↓6 ⏸ | Charger connected, but macOS **drains on purpose** down to the limit (e.g. Optimized Charging 100 → 80 %). Not a charger problem. |
| 🔋 ⚠︎ | Something is off with the battery — details in the menu (failure reported, condition not normal, capacity < 80 %, ≥ 40 °C, charging slowed or thermally limited, unknown charger bit, critical level). |
| ☕ (front) | **Stay awake** is on — the Mac won't idle-sleep. |
| Σ | Whole system. |
| CPU chip | CPU (package power minus GPU). |
| Cube | GPU, 10-second average. |
| ⚠︎ (front) | Charger voltage dropped below 95 % of the negotiated contract within the last minute (at > 1 A) — outside USB-PD tolerance. |

## The menu

Click the icon for the same values with one decimal, plus a live diagnosis:

- **Charger:** negotiated contract (W, V, max. A, name), all voltage levels offered, measured input (V, A, W, % of
  contract), deviation and voltage drop per amp, extremes and warnings since plug-in, **energy drawn from the source
  since plug-in** (handy for estimating what's left in a power bank), conversion loss.
- **Battery:** level, charging state *with the reason* ("charging to 80 % (charge limit)", "draining on purpose to 80 %
  (Optimized Charging)"), active charge policy, charger-chip reason code decoded bit by bit, pack voltage, time to
  empty/full, temperature, charge throttling, health and failure status, capacity, cycle count.
- **System:** energy mode of the current power source (Automatic / Low Power / **High Power**), thermal state, load,
  memory pressure, swap, uptime, last kernel panic report.
- **Stay awake:** like `caffeinate` — 30 min, 1 h, 2 h, 4 h or indefinitely; optionally keep the display on
  (`caffeinate -d`) or let it turn off (`caffeinate -i`). Implemented as a power assertion owned by Stromstatus itself;
  it ends on expiry, when you switch it off, or when you quit.
- **Stay awake with the lid closed:** shows whether `pmset disablesleep` is set, the lid state, sleep timers, which
  processes are preventing sleep, and a one-sentence verdict. Commands to enable/disable it can be copied or run —
  macOS then asks for your admin password in its own dialog; Stromstatus itself never runs as root and stores nothing.
- **Log charge state …** (⌘L) and **Open charge-reason log:** see below.
- **Copy values** (⌘C), **Explanation of the display** (legend), **About Stromstatus**.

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

After pulling changes, simply run `./install.sh` again. There is no prebuilt binary on purpose: you compile what you
can read.

## Command line

```bash
stromstatus --print            # print all values and the diagnosis once, without the menu bar
stromstatus --charge-reason    # one Markdown table row describing the current charge state (alias: --ladegrund)
stromstatus --i18n-check .     # developer check: every UI text has an English translation (see AGENTS.md)
STROMSTATUS_LANG=en stromstatus --print   # force English (or de)
```

## Charge-reason log

macOS exposes *why* it isn't charging only as an undocumented bit mask (`NotChargingReason` in the IORegistry).
Stromstatus decodes the bits that are known and shows unknown ones raw. To learn more bits, it appends a line to
`~/Library/Logs/stromstatus/charge-reasons.log` whenever the charging state changes; via the menu you can add a line
with your own note ("plugged into power bank", "battery at 41 °C"). The known codes are documented in
[`docs/charge-reason-codes.md`](docs/charge-reason-codes.md). Observations from other Macs are very welcome — see
*Contributing*.

## How it works

Everything is read without root privileges:

| Source | Used for |
|---|---|
| SMC keys `PDTR`, `PSTR`, `PHPC` (`PHPS` on M4) | Cable input, system total, CPU + GPU package power |
| IOReport "Energy Model" → `GPU Energy` | GPU power (via `libIOReport` and `dlsym`, like macmon) |
| IORegistry `AppleSmartBattery`, `AppleSmartBatteryPack`, `AppleChargerData` | Battery, charger contract and telemetry, charge reason codes |
| `/Library/Preferences/com.apple.powerd.charging.plist` | Active charge limit / Optimized Charging policy |
| `pmset -g custom`, `IOPMCopySystemPowerSettings`, assertions | Energy mode, sleep settings, sleep blockers |
| `sysctl`, `ProcessInfo`, `/Library/Logs/DiagnosticReports` | Thermal state, load, memory, uptime, panics |

The battery's own current sensor reacts far too slowly for a live display, so battery power is computed as
*cable − system* (it includes conversion losses, hence the 3 W idle threshold). SMC keys differ between Mac models; a
missing key simply shows "–".

The only things Stromstatus ever changes: its own temporary "stay awake" assertion, and — only when you click it and
enter your password in the macOS dialog — `pmset disablesleep`.

## Language

German is the source language; English translations live in [`strings-en.swift`](strings-en.swift). The UI follows
your preferred system language (German → German, anything else → English).

## Contributing

Issues and pull requests are welcome — especially charge-reason observations from Mac models other than M4/M5
(run `stromstatus --charge-reason` and paste the row into an issue). Please read [`AGENTS.md`](AGENTS.md) first: it
describes the design rules (single file, no dependencies, no root, German-first texts) and the approaches that did
*not* work.

## License

Copyright 2026 Nico Wulff (NicWe). Licensed under the [Apache License 2.0](LICENSE); see [`NOTICE`](NOTICE). If you
redistribute or fork Stromstatus, keep the NOTICE file and its attribution.

The icon (monogram "N over W") is part of this project and covered by the same license; SF Symbols are used only
through Apple's API inside the UI, not as an icon.
