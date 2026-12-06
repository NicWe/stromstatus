# Ladegrund-Codes (`NotChargingReason`)

Hängt ein Mac am Netzteil, lädt aber **nicht**, meldet der Ladechip den Grund als Bitmaske:
`ChargerData.NotChargingReason` am `AppleSmartBattery` in der IORegistry (derselbe Wert wie der SMC-Schlüssel `CHNC`).
Apple dokumentiert die Bits nicht. Diese Seite sammelt den Wissensstand über alle Mac-Modelle hinweg, bis jedes Bit
gedeutet ist.

Diese Tabelle ist **maßgeblich**: `ladeGrundBits` in [`stromstatus.swift`](../stromstatus.swift) spiegelt sie (beides
im selben Commit ändern). Stromstatus zeigt gesicherte Bedeutungen in Worten, Vermutungen mit „(vermutet)“ und
unbekannte Bits roh (`unbekannt 0x…`) – dann erscheint auch ⚠︎ am Akku in der Leiste.

**Status:** *gesichert* = Ursache gezielt per Einstellung oder Zustand herbeigeführt, der Code folgte ·
*vermutet* = mehrfach im selben Zustand gesehen, nicht gezielt geprüft · *offen* = Bedeutung unklar.

## Bit-Tabelle

| Bit(s) | Maske | Bedeutung | Status | Belege |
|---|---|---|---|---|
| — | `0x0` | kein Hinderungsgrund – der Mac lädt | gesichert | Laden unterhalb der Grenze (M4) |
| 7 | `0x80` | Akkubetrieb (kein Netzteil) | gesichert | abgesteckt (M4, M5 Pro), auch zusammen mit den Voll-Bits; kommt verzögert, siehe unten |
| 13 | `0x2000` | Netzteil wird ausgehandelt | vermutet | nur direkt nach dem Anstecken: M5 Pro mit 140-W-Netzteil als `0x2080` in der ersten Sekunde (zweimal), solange es noch die 20-V-Stufe (94 W) meldete, vor dem Wechsel auf 28 V; M4 mit 60-W-Netzteil (`0x2000`) und 18-W-Netzteil (`0x2080`). Jeweils nach Sekunden bis etwa einer Minute verschwunden – also nicht an die 20-V-Stufe gebunden |
| 0 + 22 | `0x400001` | Akku voll (Ladeende) | vermutet | nur bei 100 % gesehen, immer beide Bits zusammen (M4, M5 Pro). Gegenprobe: gleiche Laderegel bei 80 % → nur `0x1000000`, die Voll-Bits sind weg. Nach Abstecken bei 100 % bleiben sie gesetzt: `0x400081` |
| 24 | `0x1000000` | Ladegrenze erreicht – manuelle Ladegrenze **oder** Optimiertes Laden | gesichert | manuelle Grenze 80 % (M4), Optimiertes Laden hält bei 80 % (M5 Pro) |

Der Code hinkt beim Abstecken hinterher. Auf dem M5 Pro, an der Ladegrenze abgesteckt, war die Folge stets
`0x1000000` (noch ohne Bit 7) → nach etwa einer Minute `0x1000080` → einige Minuten später, wenn die Laderegel weg ist,
`0x80`. „Am Netz / auf Akku“ liest Stromstatus deshalb aus `ExternalConnected`, nie aus diesem Code.

Codes kombinieren sich: `0x1400001` = Ladegrenze erreicht + voll (bei 100 % gesehen, kurz bevor Optimiertes Laden auf
80 % entlud), `0x400081` = Akkubetrieb + voll.

Eine Mehrbit-Maske (wie `0x400001`) gilt nur, wenn **alle** ihre Bits gesetzt sind.

### Wer hat die Grenze gesetzt?

Bit 24 allein unterscheidet manuelle Ladegrenze und Optimiertes Laden nicht. Das leistet die Laderegel von powerd:
`/Library/Preferences/com.apple.powerd.charging.plist` (ohne Root lesbar) enthält ein archiviertes `ChargeCtrlPolicy`
mit `reason` = `manualChargeLimit` (Ladegrenze in den Systemeinstellungen) oder `optimizedChargeLimit` (Optimiertes
Laden; unter macOS 27.2.1 auch als `optimizedBatteryCharging` gesehen – beides wird als „Optimiertes Laden“ angezeigt),
dazu `soclimit` (z. B. 80) und `drain` (macOS entlädt am Netzteil bis zur Grenze, wenn der Akku darüber liegt). Die
Datei gilt nur, wenn ihre `bootSessionUUID` zu `sysctl kern.bootsessionuuid` passt. Stromstatus zeigt sie im Menü und
im Protokoll als „Laderegel“.

### Zweiter Rohwert: `ChargerInhibitReason`

Im Protokoll als `inhibit` in der Spalte *Raw*. Auf dem M5 Pro nur im Objekt `AppleChargerData` vollständig (die Kopie
am `AppleSmartBattery` kann gekürzt sein). Bisher gesehen (M5 Pro):

| Wert | Wann | Status |
|---|---|---|
| `0x0` | beim Laden, beim Halten an der Grenze, auf Akku | — |
| `0x10001000` | am Netzteil über der Grenze von Optimiertes Laden (80 %), während macOS gewollt entlädt – jedes Mal, in getrennten Sitzungen, auch in der ersten Minute nach dem Abstecken; an der Grenze wieder `0x0` | vermutet: „Laden unterbunden, Entladephase“ |
| `0x10` | einmal, kurz direkt nach dem Anstecken, bevor das Laden begann | offen |

In der Oberfläche noch nicht gedeutet.

## Noch nicht beobachtete Zustände

Besonders wertvoll:

- **Optimiertes Laden hält bei 80 % und lädt *später* fertig** (Regel `optimizedChargeLimit`, Akku ≤ 80 %), ohne
  vorheriges Entladen von 100 % – zeigt, ob es ein eigenes „optimiert“-Bit gibt.
- **Ladegrenze 100 %, Optimiertes Laden aus**, voll am Netz – bestätigt oder widerlegt `0x400001` = voll.
- **Wärme:** Laden wegen Temperatur gedrosselt oder angehalten (`TimeChargingThermallyLimited` > 0).
- **Schwaches Netzteil** (weniger als das System braucht, z. B. 20-W-USB-C- oder Kfz-Netzteil unter Last) – bitte
  `SlowChargingReason` mit angeben.
- **Fremde Ladesteuerung** (Apps, die das Laden selbst begrenzen).
- **Andere Macs** (M1–M3, Pro/Max/Ultra, andere macOS-Versionen): gleicher Zustand → gleicher Code?

## Eine Beobachtung beitragen

1. Den Mac in den Zustand bringen, der dokumentiert werden soll (siehe Liste oben).
2. Ausführen:

   ```bash
   stromstatus --charge-reason
   ```

   oder im Menü **Ladezustand protokollieren …** (⌘L). Stromstatus schreibt außerdem bei jeder Änderung des
   Ladezustands automatisch eine Zeile nach `~/Library/Logs/stromstatus/charge-reasons.log` (Menü:
   **Ladegrund-Protokoll öffnen**).
3. Die letzte Spalte von Hand ergänzen: was unter *Systemeinstellungen → Batterie* eingestellt ist (Ladegrenze,
   Optimiertes Laden) und Besonderheiten (Powerbank, heißer Akku, schwaches Netzteil). Das ist nicht zuverlässig
   auslesbar.
4. Ein Issue mit der Zeile bzw. den Zeilen öffnen. Die Zeile enthält Modellkennung, Chip und macOS-Version, aber nichts
   Persönliches – trotzdem vor dem Absenden prüfen.

Spalten einer Zeile (Kopfzeile im Protokoll englisch; das Protokoll ergänzt *Source* und *Raw*):

| Time | Mac | macOS | Battery | Power | Charging | Charge policy | Code | Meaning | Settings |
|---|---|---|---|---|---|---|---|---|---|

Ein Bit bekommt eine Bedeutung, sobald zwei unabhängige Beobachtungen auf dieselbe Ursache zeigen; dann werden diese
Tabelle und `ladeGrundBits` gemeinsam angepasst.
