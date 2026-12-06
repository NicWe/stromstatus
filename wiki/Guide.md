[Deutsch](Anleitung) · **English** · [الدارجة](Darija)

This guide explains every part of Stromstatus. Installation and overview are in the
[README](https://github.com/NicWe/stromstatus/blob/main/README.en.md).

<!-- BILD:leiste -->

## The menu bar

The bar updates every 2 seconds, slightly smoothed so the numbers don't jump. It adapts to light and dark menu bars.
From left to right:

| Display | Meaning |
|---|---|
| ⚠︎ (front) | The charger voltage was below 95 % of the negotiated contract within the last minute, at more than 1 A. That is outside the USB-PD tolerance — typical for weak power banks or poor cables. Only shown then. |
| Cup | **Stay awake** is on. |
| Bolt `34/36` | Power currently coming through the cable / rated power of the charger. `34/36` means the charger delivers all it can. Only shown when a charger is connected. |
| Battery `↑21` | The battery is charging at 21 W. `↓6` = draining at 6 W, `0` = idle (balance below 3 W). The outline shows the charge level in 25 % steps. |
| Battery `⏸` | Charger connected, but macOS **deliberately doesn't charge** — charge limit, Optimized Charging or full. |
| Battery `↓6 ⏸` | Charger connected, but macOS **drains on purpose** down to the limit (e.g. Optimized Charging from 100 to 80 %). Not a charger problem. |
| Battery `⚠︎` | Something is off with the battery — the reason is in the menu under "Battery". |
| Σ | Power draw of the whole system — includes CPU, GPU and USB devices. |
| Connector | USB devices powered by the Mac, e.g. a charging iPhone. Appears from 3 W and disappears below 2 W — so a mouse, keyboard or idle dock stays invisible. |
| CPU chip | CPU alone (package power minus GPU). |
| Cube | GPU, 10-second average (the counter jumps a lot otherwise). |

<!-- BILD:menue -->

## The menu

Click to open the menu. **Power and diagnosis at the top are display only**; the items below them can be clicked.
"–" means the value doesn't exist on this Mac model.

### Power

| Line | Meaning |
|---|---|
| Charger | Power from the cable, followed by the charger's rated power. |
| Battery | Charging/draining at how many watts, or the charge state in words (see below), plus the charge level. |
| System total | What the whole Mac draws right now. |
| CPU | CPU without GPU; in brackets the combined CPU and GPU value. |
| GPU | 10-second average. "measuring …" during the first seconds after start. |
| USB-C 2 · iPhone | One line per USB-C port the Mac is supplying power to: power, voltage and current are *measured*; "allocated" (if macOS reports it) is the upper limit macOS has granted the device — not a measurement. Example: `USB-C 2 · iPhone:  10.9 W · 5.20 V · 2.10 A (allocated 2.40 A)`. The name comes from the device itself; a dock usually only reports itself as "USB hub". This power is already part of "System total" (shown there as "incl. USB devices"). |
| Battery per gauge | What the battery itself reports — for comparison. It often lags 30 seconds or more, so Stromstatus computes the battery balance as *cable minus system*. |

### Charger

| Line | Meaning |
|---|---|
| Contract | What the Mac and the charger negotiated via USB-PD: power, voltage, maximum current, charger name. |
| Offered | All voltage levels the charger offers. If a high level is missing, the cable is often the cause. |
| Input | Measured voltage, current and power at the Mac's input; in brackets the share of the contract in use. |
| Voltage | Deviation from the contract in percent. Under load also the **drop per ampere**: about 0.1–0.17 V/A is healthy, much more points to a weak charger or cable. Followed by "✓ within tolerance (±5 %)" or "⚠︎ out of tolerance". |
| Since … | Since plugging in (or the last contract change): lowest voltage, highest current, highest power, number of voltage warnings. |
| Drawn from source since … | Energy taken from the source since plugging in, in Wh, with the average power. Handy for estimating what's left in a power bank. Sleep phases are not extrapolated but shown ("excl. … sleep"). |
| Conversion loss | What the Mac loses converting voltage, and telemetry errors. |

### Battery

| Line | Meaning |
|---|---|
| State line | Charge level · state in words · battery voltage. Examples: "charging to 80 % (charge limit)", "draining on purpose to 80 % (Optimized Charging)", "paused – 80 % reached (Optimized Charging)", "full". |
| Charge policy | The active macOS rule: **charge limit** (set in System Settings) or **Optimized Charging**, with the limit and whether macOS drains down to it. |
| Charger reason | Why the charger chip isn't charging right now, as a code and in words — see [charge-reason codes](https://github.com/NicWe/stromstatus/blob/main/docs/charge-reason-codes.md) (German). Unknown bits are shown raw. |
| Time remaining / Full in | macOS's estimate. |
| Temperature | Battery temperature. From 35 °C macOS may pause charging; from 40 °C the battery counts as hot. |
| Charge throttling | Whether macOS is currently slowing down charging (slow charging, heat). |
| Condition | Condition according to macOS and the battery's failure status. |
| Capacity | Current capacity relative to the design capacity, charge cycles. Below 80 % a replacement is recommended. |

If something is wrong, a line with ⚠︎ appears here — and ⚠︎ shows on the battery in the menu bar.

### System

| Line | Meaning |
|---|---|
| Energy mode | Automatic, Low Power or High Power — for the power source in use. Plus the thermal state. |
| Load | Average load over 1, 5 and 15 minutes, memory pressure, swap in use. |
| Booted | When the Mac was last started. |
| Last panic report | When the last kernel panic report was written (after the restart, not the crash itself). |

<!-- BILD:wach -->

## Stay awake

Like `caffeinate` in Terminal: the Mac doesn't go to sleep when idle — for 30 minutes, 1, 2 or 4 hours or
indefinitely. **Keep display on** on = the display stays on too (`caffeinate -d`), off = only the Mac stays awake
(`caffeinate -i`). It works **only with the lid open**. It ends when the time is up, when you switch it off or when
Stromstatus quits — so it can't get "stuck". While it runs, the menu bar shows a cup.

<!-- BILD:zugeklappt -->

## Stay awake with the lid closed

Shows whether the Mac sleeps with the lid closed, and switches it (`pmset disablesleep`):

- **Sleep lock:** ON means the Mac doesn't sleep even with the lid closed — then **don't put it in a bag**, keep an eye
  on battery and heat.
- **Lid, idle sleep, display off:** current values from `pmset`.
- **Idle sleep blockers:** programs currently preventing sleep. They have no effect with the lid closed.
- **Verdict** in one sentence.
- **Copy command to clipboard:** the matching Terminal commands.
- **Run directly:** macOS asks for your password in its own dialog; Stromstatus itself never runs as root and stores
  nothing.

## Other items

- **Log charge state …** (⌘L): writes a line to the charge-reason log, optionally with your note (e.g. "power bank",
  "charge limit 80 %"). This also happens automatically whenever the charging state changes.
- **Open charge-reason log:** `~/Library/Logs/stromstatus/charge-reasons.log`.
- **Copy values** (⌘C): all lines as text, e.g. for an issue.
- **Explanation of the display:** a short legend right in the menu.
- **About Stromstatus:** version, build time, license.
- **Quit Stromstatus** (⌘Q): stays quit until the next login.

## FAQ

**My Mac draws only 1 W from the new charger — is the charger broken?**
Usually not. If the battery shows ⏸, macOS has decided not to charge right now (charge limit or Optimized Charging).
The reason is in the menu under "Battery". Only if it says "charging" and little arrives anyway is it worth looking at
contract, offered levels and voltage.

**I'm charging my iPhone from the Mac — where do I see that?**
The bar shows the connector with the watts (from 3 W), the menu shows one line per USB-C port under "Power". Right
after plugging in, the value swings for a few seconds until iPhone and Mac have agreed, so it is smoothed more
strongly. Stromstatus does not know the iPhone's battery level.

**What does `34/36` mean?**
34 W arrive, the charger is rated at 36 W — it is running at its limit. If the rated power is higher than the contract
(e.g. a 140 W charger but a 36 W contract), the cable is usually the limit.

**Why is the battery draining although the charger is connected?**
Either on purpose (`↓ ⏸` — Optimized Charging or the charge limit drains down to the limit) or because the charger
delivers less than the Mac needs right now. In the second case there is no ⏸.

**How much is left in my power bank?**
"Drawn from source since …" shows how many Wh have been taken. With the power bank's capacity (in Wh, not mAh) you can
estimate the rest.

**Why do some values show "–"?**
Mac models differ; what doesn't exist, Stromstatus honestly shows as "–". Exception for USB-C ports: if a port has no
measurements or supplies almost nothing (below 0.05 W), its line is left out entirely.

## How it works

Everything is read without root privileges:

| Source | Used for |
|---|---|
| SMC keys `PDTR`, `PSTR`, `PHPC` (`PHPS` on M4) | Cable, system total, CPU + GPU |
| SMC keys `D<n>JV`, `D<n>JI` | Voltage and current supplied by USB-C port n |
| IORegistry plane `IOPort` (`Port-USB-C@n` → USB device) | Name and allocated current of the device on port n |
| IOReport "Energy Model" → `GPU Energy` | GPU power |
| IORegistry `AppleSmartBattery`, `AppleSmartBatteryPack`, `AppleChargerData` | Battery, charger contract and telemetry, charge-reason codes |
| `/Library/Preferences/com.apple.powerd.charging.plist` | Active charge limit / Optimized Charging |
| `pmset -g custom`, `IOPMCopySystemPowerSettings`, assertions | Energy mode, sleep settings, sleep blockers |
| `sysctl`, `ProcessInfo`, `/Library/Logs/DiagnosticReports` | Thermal state, load, memory, uptime, panic reports |

**USB-C: input and output.** What comes *in* through the cable (charger, power bank) is shown in the "Charger" line —
whether on MagSafe or a USB-C port. The USB lines only show what the Mac *supplies*. A port the Mac is charging through
never appears there: it then reports a power source, and its output values stay at 0 (verified on a MacBook Pro M5 Pro).
The mapping between measurement and port is confirmed on the MacBook Pro M5 Pro and the MacBook Air M4, not yet on
other models — please report observations as an issue.

The battery's own current sensor is far too slow for a live display. So the battery balance is *cable minus system*;
it includes conversion losses, hence anything below 3 W counts as idle.

Stromstatus changes only two things: its own temporary "stay awake" assertion and — only when you click it and enter
your password in the macOS dialog — `pmset disablesleep`.

## Uninstall

```bash
cd stromstatus && ./install.sh remove
```

This removes the program and the login item. The charge-reason log in `~/Library/Logs/stromstatus/` stays; delete it by
hand if you like.
