# Charge-reason codes (`NotChargingReason`)

When a Mac is plugged in but **not charging**, the charger chip reports why as a bit mask:
`ChargerData.NotChargingReason` on `AppleSmartBattery` in the IORegistry (the same value as the SMC key `CHNC`).
Apple does not document these bits. This page collects what is known, across Mac models, until every bit has a
meaning.

This table is the **authoritative source**: `ladeGrundBits` in [`stromstatus.swift`](../stromstatus.swift) mirrors
it. Stromstatus shows confirmed meanings in plain words, suspected ones with "(suspected)", and unknown bits as a raw
hex value (`unknown 0x…`), which also puts a ⚠︎ on the battery in the menu bar.

**Status:** *confirmed* = the cause was produced deliberately by a setting or state and the code followed ·
*suspected* = seen repeatedly in the same state, not tested deliberately · *open* = meaning unclear.

## Bit table

| Bit(s) | Mask | Meaning | Status | Evidence |
|---|---|---|---|---|
| — | `0x0` | no reason — the Mac is charging | confirmed | charging below the limit (M4) |
| 7 | `0x80` | on battery (no charger connected) | confirmed | unplugged (M4, M5 Pro), also together with the "full" bits; set with a delay, see below |
| 13 | `0x2000` | charger negotiation in progress | suspected | only as `0x2080` within the first second after plugging in a 140 W charger (M5 Pro, twice), while it still reported the 20 V level (94 W) before switching to 28 V. Gone a moment later |
| 0 + 22 | `0x400001` | battery full (end of charge) | suspected | only ever seen at 100 %, always both bits together (M4, M5 Pro). Counter-check: same charge policy at 80 % → only `0x1000000`, the "full" bits are gone. After unplugging at 100 % they stay set: `0x400081` |
| 24 | `0x1000000` | charge limit reached — manual charge limit **or** Optimized Charging | confirmed | manual 80 % limit (M4), Optimized Charging holding at 80 % (M5 Pro) |

The code lags behind when unplugging. On M5 Pro, unplugged at the charge limit, the sequence was always
`0x1000000` (no bit 7 yet) → about a minute later `0x1000080` → a few minutes later, once the charge policy is gone,
`0x80`. Stromstatus therefore takes "on battery" from `ExternalConnected`, never from this code.

Codes combine: `0x1400001` = charge limit reached + full (seen at 100 % while Optimized Charging was about to drain
to 80 %), `0x400081` = on battery + full.

A multi-bit mask (like `0x400001`) only counts as matched when **all** of its bits are set.

### Who set the limit?

Bit 24 alone does not tell a manual charge limit from Optimized Charging. The powerd charge policy does:
`/Library/Preferences/com.apple.powerd.charging.plist` (readable without root) holds an archived `ChargeCtrlPolicy`
with `reason` = `manualChargeLimit` (charge limit in System Settings) or `optimizedChargeLimit` (Optimized Charging;
also seen as `optimizedBatteryCharging` on macOS 27.2.1, both shown as "Optimized Charging"),
plus `soclimit` (e.g. 80) and `drain` (macOS discharges down to the limit while plugged in if the battery is above
it). The file is only valid if its `bootSessionUUID` matches `sysctl kern.bootsessionuuid`. Stromstatus shows it as
"Charge policy" in the menu and in the log.

### Second raw value: `ChargerInhibitReason`

Logged as `inhibit` in the *Raw* column. On M5 Pro it is only complete in the `AppleChargerData` object (the copy on
`AppleSmartBattery` may be truncated). Seen so far (M5 Pro):

| Value | When | Status |
|---|---|---|
| `0x0` | charging, holding at the limit, on battery | — |
| `0x10001000` | plugged in above the Optimized Charging limit (80 %) while macOS drains on purpose — every time, in separate sessions, also during the first minute after unplugging; back to `0x0` at the limit | suspected: "charging inhibited, drain phase" |
| `0x10` | once, for a moment right after plugging in, before charging started | open |

Not decoded in the UI yet.

## States not observed yet

Especially valuable observations:

- **Optimized Charging holds at 80 % and finishes later** (policy `optimizedChargeLimit`, battery ≤ 80 %) without a
  previous drain from 100 % — would show whether there is a separate "optimized" bit.
- **Charge limit 100 %, Optimized Charging off**, full on AC — confirms or refutes `0x400001` = full.
- **Heat:** charging throttled or paused because of temperature (`TimeChargingThermallyLimited` > 0).
- **Weak charger** (less than the system draws, e.g. a 20 W USB-C charger or a car charger under load) — please
  include `SlowChargingReason`.
- **Third-party charge control** (apps that limit charging themselves).
- **Other Macs** (M1–M3, Pro/Max/Ultra, other macOS versions): same state → same code?

## How to contribute an observation

1. Get the Mac into the state you want to document (see the list above).
2. Run

   ```bash
   stromstatus --charge-reason
   ```

   or use **Log charge state …** (⌘L) in the menu. Stromstatus also appends a line automatically whenever the
   charging state changes; the log is `~/Library/Logs/stromstatus/charge-reasons.log` (menu: **Open charge-reason
   log**).
3. Fill in the last column by hand: what is set in *System Settings → Battery* (charge limit, Optimized Charging) and
   anything special (power bank, hot battery, weak charger). It cannot be read reliably.
4. Open an issue with the row(s). The row contains the Mac model identifier, chip and macOS version, but nothing
   personal — please check before posting.

Columns of a row (the log adds *Source* and *Raw*):

| Time | Mac | macOS | Battery | Power | Charging | Charge policy | Code | Meaning | Settings |
|---|---|---|---|---|---|---|---|---|---|

A bit gets a meaning once two independent observations point to the same cause; then this table and `ladeGrundBits`
are updated together.
