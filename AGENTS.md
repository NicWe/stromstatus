# AGENTS.md — guidance for AI coding agents (and humans)

This file is the single source of instructions for agents working on Stromstatus. Tool-specific files
(`CLAUDE.md`, etc.) only point here — keep it that way, so every agent gets the same rules.

If a file `UEBERGABE.local.md` exists in the repo root, read it first: it is a local, git-ignored handover note from
the maintainer's machine (never commit it, never quote it in public places).

## What Stromstatus is — and is not

A **small, single-purpose menu-bar app**: power draw and charging diagnosis for Apple-silicon MacBooks. It is
deliberately *not* a Mac tool suite, not a system monitor with graphs, not a battery-management tool that changes
charging behaviour. When in doubt, leave a feature out.

## Design rules (please keep)

1. **One Swift source file** (`stromstatus.swift`) plus the translation table (`strings-en.swift`). No Xcode project,
   no Swift packages, no third-party dependencies. Build = `swiftc -O stromstatus.swift strings-en.swift`.
2. **Read-only and no root.** The app only reads SMC, IORegistry, IOReport and preference files. The only writes are
   its own temporary power assertion ("stay awake") and, on explicit user action, `pmset disablesleep` via the macOS
   admin-password dialog (`do shell script … with administrator privileges`). Never add a privileged helper.
3. **No network, no telemetry, no auto-update.** Users compile what they can read.
4. **German is the source language.** Every user-visible text goes through `L("deutscher Text")` or
   `L("Text mit %@", wert)` (`String(format:)`). The German text *is* the key; English lives in `strings-en.swift` as
   `let englisch: [String: String]`. Rules:
   - no string interpolation inside `L("…")` keys — use `%@`/`%d` and arguments;
   - a literal percent sign in a format key is `%%`;
   - after changing texts run `./stromstatus --i18n-check .` — it reports missing, orphaned and interpolated keys and
     must report nothing before a commit;
   - a missing translation falls back to German (never crashes), but treat it as a bug.
5. **Code comments and identifiers are German** (historical; keep consistent). Public docs (README, this file,
   `docs/`) are English.
6. **Graceful degradation:** a missing SMC key or IORegistry property shows "–", never an error or a crash. Mac
   models differ.
7. **Unknown is honest:** decode known charge-reason bits in plain words, mark guesses as "(vermutet)"/"(suspected)",
   show unknown bits raw. Don't invent meanings.
8. **Icons:** SF Symbols only through the API inside the menu bar and menu. Never as app icon, logo or in README
   images (Apple's SF Symbols license forbids that). The app icon is the project's own monogram in `assets/`.
9. **Licence:** Apache-2.0. Keep `NOTICE` and the copyright header in `stromstatus.swift`.

## Testing

There are no unit tests; the hardware is the test. Before a commit:

```bash
swiftc -O -o /tmp/stromstatus stromstatus.swift strings-en.swift   # must compile without warnings worth noting
/tmp/stromstatus --i18n-check .                                    # must be clean
/tmp/stromstatus --print                                           # German (if system is German)
STROMSTATUS_LANG=en /tmp/stromstatus --print                       # English
/tmp/stromstatus --charge-reason
```

Then `./install.sh` and look at the menu bar and every submenu in both languages. Things that are only testable live
(ask the user): energy modes incl. High Power, Stay awake with/without display, charge limit / Optimized Charging /
full / power bank, lid-closed sleep toggle.

## What did NOT work (don't try again without new evidence)

- **Battery power from the battery gauge** (`InstantAmperage × Voltage`): lags by 30 s and more, showed −66 W while
  34 W came in and macOS said "charging". Battery power is therefore `PDTR − PSTR`; the gauge value is only shown in
  the menu for comparison.
- **SMC `PPBR` as battery power:** stays at ~0.6 W regardless of load.
- **SMC `PCPC`/`PCPG`** (CPU/GPU, used by other tools on older Macs): do not exist on M5 Pro.
- **IOReport CPU channels** in the "Energy Model" group: stay at 0 on M5 Pro → CPU = `PHPC − GPU`. `PHPC` already
  contains the GPU (adding both would exceed system power).
- **`PHPC` on M4 (MacBook Air):** exists but stays at ~0 W → fall back to `PHPS` when `PHPC` < 0.1 W.
- **GPU energy as 1-second values:** the counter updates in bursts (3–66 W at constant load) → 10-second average.
- **IOPS "Optimized Battery Charging" state:** never reported; the real source is the powerd policy plist
  (`ChargeCtrlPolicy`, `reason = optimizedChargeLimit | manualChargeLimit`, `soclimit`, `drain`), only valid when its
  `bootSessionUUID` matches `kern.bootsessionuuid`.
- **Battery temperature / `PermanentFailureStatus` on `AppleSmartBattery`:** on M5 Pro they only exist one level
  deeper in the child `AppleSmartBatteryPack` (`BatteryData`). Older models have them directly. Read both.
- **`ChargerInhibitReason`** is only complete in `AppleChargerData` (`ChargerData`), not in the battery's copy.
- **`AvgTimeToEmpty/Full`:** 65535 means "unknown", not 45 days.
- **IOPS `BatteryHealth`:** absent on MacBook Pro M5 → health comes from IORegistry.
- **Disabled `NSMenuItem`s for info lines:** macOS draws them too pale even with custom colours → info lines are
  custom views in full text colour.
- **SF Symbol as app icon:** licence violation, removed.
- **Top-level code in `stromstatus.swift`:** with two source files, `swiftc` only allows top-level statements in a
  file named `main.swift` → the entry point is `@main enum Start` at the end of `stromstatus.swift`.

## Open questions / ideas (not promises)

- More charge-reason bits (`NotChargingReason`, `ChargerInhibitReason`) — collect via the charge-reason log; the
  current state of knowledge is [`docs/charge-reason-codes.md`](docs/charge-reason-codes.md). Candidates for the UI
  once confirmed on another Mac: `ChargerInhibitReason 0x10001000` (drain phase), `NotChargingReason 0x2000`
  (negotiation at plug-in, currently "suspected").
- More SMC key variants for other Mac models (M1–M3, Pro/Max/Ultra, desktops).
- Notarized release build — only if it doesn't break rule 3 in spirit.

## Release status

Before the first public release, these must be done (tick in the PR that does it):

- [x] `strings-en.swift` with all keys (`--i18n-check` clean)
- [x] `docs/charge-reason-codes.md` (bit table, English)
- [x] `install.sh` tested (install, reinstall, `remove`)
- [x] build + `--print` in German and English verified on hardware
- [x] GitHub repo description and topics set
