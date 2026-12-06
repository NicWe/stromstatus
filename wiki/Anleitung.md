**Deutsch** · [English](Guide) · [الدارجة](Darija)

Diese Anleitung erklärt jede Anzeige von Stromstatus. Installation und Überblick stehen in der
[README](https://github.com/NicWe/stromstatus#readme).

<!-- BILD:leiste -->

## Die Leiste

Die Leiste aktualisiert sich alle 2 Sekunden, leicht geglättet, damit die Zahlen nicht springen. Sie passt sich heller
und dunkler Menüleiste an. Von links nach rechts:

| Anzeige | Bedeutung |
|---|---|
| ⚠︎ (vorn) | Die Netzteilspannung lag in der letzten Minute unter 95 % des ausgehandelten Vertrags, bei mehr als 1 A. Das ist außerhalb der USB-PD-Toleranz – typisch für schwache Powerbanks oder schlechte Kabel. Nur dann sichtbar. |
| Tasse | **Wach bleiben** ist an. |
| Blitz `34/36` | Leistung, die gerade über das Kabel kommt / Nennleistung des Netzteils. `34/36` heißt: Das Netzteil liefert, was es kann. Nur sichtbar, wenn ein Netzteil steckt. |
| Akku `↑21` | Der Akku lädt mit 21 W. `↓6` = entlädt mit 6 W, `0` = ruht (Bilanz unter 3 W). Der Umriss zeigt den Ladestand in 25-%-Stufen. |
| Akku `⏸` | Netzteil steckt, aber macOS lädt **bewusst nicht** – Ladegrenze, Optimiertes Laden oder voll. |
| Akku `↓6 ⏸` | Netzteil steckt, aber macOS **entlädt gewollt** bis zur Grenze (z. B. Optimiertes Laden von 100 auf 80 %). Kein Netzteilproblem. |
| Akku `⚠︎` | Mit dem Akku stimmt etwas nicht – der Grund steht im Menü unter „Akku“. |
| Σ | Leistungsaufnahme des ganzen Systems – enthält CPU, GPU und USB-Geräte. |
| Stecker | USB-Geräte, die der Mac mit Strom versorgt, z. B. ein iPhone, das lädt. Erscheint ab 3 W und verschwindet unter 2 W – Maus, Tastatur oder ein Dock ohne Last bleiben so unsichtbar. |
| CPU-Chip | CPU allein (Paketleistung minus GPU). |
| Würfel | GPU, Mittel über 10 Sekunden (der Zähler springt sonst stark). |

<!-- BILD:menue -->

## Das Menü

Ein Klick öffnet das Menü. **Leistung und Diagnose oben sind reine Anzeige**, anklickbar sind die Einträge darunter.
„–“ heißt: Dieser Wert existiert auf diesem Mac-Modell nicht.

### Leistung

| Zeile | Bedeutung |
|---|---|
| Netzteil | Leistung vom Kabel, dahinter die Nennleistung des Netzteils. |
| Akku | Lädt/entlädt mit wie viel Watt, oder der Ladezustand in Worten (siehe unten), dazu der Ladestand. |
| System gesamt | Was der ganze Mac gerade verbraucht. |
| CPU | CPU ohne GPU; in Klammern der gemeinsame Wert von CPU und GPU. |
| GPU | Mittel über 10 Sekunden. „wird gemessen …“ in den ersten Sekunden nach dem Start. |
| USB-C 2 · iPhone | Eine Zeile je USB-C-Anschluss, an dem der Mac Strom abgibt: Leistung, Spannung und Strom sind *gemessen*; „zugeteilt“ (falls macOS es meldet) ist dagegen die Obergrenze, die macOS dem Gerät zugesagt hat – kein Messwert. Beispiel: `USB-C 2 · iPhone:  10,9 W · 5,20 V · 2,10 A (zugeteilt 2,40 A)`. Der Name kommt vom Gerät selbst; ein Dock meldet sich meist nur als „USB-Hub“. Diese Leistung steckt bereits in „System gesamt“ (dort „davon USB-Geräte“). |
| Akku laut Akkuchip | Was der Akku selbst meldet – zum Vergleich. Dieser Wert hinkt oft 30 Sekunden und mehr hinterher; deshalb rechnet Stromstatus die Akkubilanz als *Kabel minus System*. |

### Netzteil

| Zeile | Bedeutung |
|---|---|
| Vertrag | Was Mac und Netzteil per USB-PD ausgehandelt haben: Leistung, Spannung, maximaler Strom, Name des Netzteils. |
| Angebot | Alle Spannungsstufen, die das Netzteil anbietet. Fehlt eine hohe Stufe, liegt es oft am Kabel. |
| Eingang | Gemessene Spannung, Strom und Leistung am Eingang des Macs, in Klammern die Auslastung des Vertrags. |
| Spannung | Abweichung vom Vertrag in Prozent. Bei Last zusätzlich der **Abfall je Ampere**: gesund sind etwa 0,1–0,17 V/A, deutlich mehr deutet auf ein schwaches Netzteil oder Kabel. Dahinter „✓ in Toleranz (±5 %)“ oder „⚠︎ außerhalb Toleranz“. |
| Seit … | Seit dem Anstecken (oder dem letzten Vertragswechsel): niedrigste Spannung, höchster Strom, höchste Leistung, Zahl der Spannungswarnungen. |
| Aus der Quelle seit … | Energie, die seit dem Anstecken aus der Quelle kam, in Wh, mit Durchschnittsleistung. Praktisch, um den Rest einer Powerbank abzuschätzen. Schlafphasen werden nicht hochgerechnet, sondern ausgewiesen („ohne … Schlaf“). |
| Wandlungsverlust | Was im Mac bei der Spannungswandlung verloren geht, und Telemetriefehler. |

### Akku

| Zeile | Bedeutung |
|---|---|
| Zustandszeile | Ladestand · Zustand in Worten · Spannung des Akkus. Beispiele: „lädt bis 80 % (Ladegrenze)“, „entlädt gewollt bis 80 % (Optimiertes Laden)“, „pausiert – 80 % erreicht (Optimiertes Laden)“, „voll“. |
| Laderegel | Die aktive Regel von macOS: **Ladegrenze** (in den Systemeinstellungen gesetzt) oder **Optimiertes Laden**, mit Grenze und ob macOS bis dorthin entlädt. |
| Ladechip-Grund | Warum der Ladechip gerade nicht lädt, als Code und in Worten – siehe [Ladegrund-Codes](https://github.com/NicWe/stromstatus/blob/main/docs/charge-reason-codes.md). Unbekannte Bits erscheinen roh. |
| Restlaufzeit / Voll in | Schätzung von macOS. |
| Temperatur | Akkutemperatur. Ab 35 °C kann macOS das Laden pausieren, ab 40 °C gilt der Akku als heiß. |
| Ladebremse | Ob macOS das Laden gerade drosselt (langsam laden, Wärme). |
| Zustand | Zustand laut macOS und Ausfallstatus des Akkus. |
| Kapazität | Aktuelle Kapazität im Verhältnis zur Nennkapazität, Ladezyklen. Unter 80 % empfiehlt sich ein Austausch. |

Stimmt etwas nicht, steht hier eine Zeile mit ⚠︎ – und in der Leiste erscheint ⚠︎ am Akku.

### System

| Zeile | Bedeutung |
|---|---|
| Energiemodus | Automatisch, Stromsparen oder Hohe Leistung – für die gerade genutzte Stromquelle. Dazu der Thermik-Zustand. |
| Last | Durchschnittliche Last über 1, 5 und 15 Minuten, Speicherdruck, belegter Swap. |
| Gestartet | Wann der Mac zuletzt gestartet wurde. |
| Letzter Panik-Bericht | Wann der letzte Kernel-Panik-Bericht geschrieben wurde (nach dem Neustart, nicht der Absturz selbst). |

<!-- BILD:wach -->

## Wach bleiben

Wie `caffeinate` im Terminal: Der Mac geht im Leerlauf nicht in den Ruhezustand – für 30 Minuten, 1, 2 oder 4 Stunden
oder unbegrenzt. **Bildschirm anlassen** an = auch der Bildschirm bleibt an (`caffeinate -d`), aus = nur der Mac
bleibt wach (`caffeinate -i`). Es wirkt **nur bei aufgeklapptem Deckel**. Es endet bei Ablauf, beim Ausschalten oder
wenn Stromstatus beendet wird – es kann also nicht „hängen bleiben“. Solange es läuft, zeigt die Leiste eine Tasse.

<!-- BILD:zugeklappt -->

## Zugeklappt wach bleiben

Zeigt, ob der Mac bei zugeklapptem Deckel schläft, und schaltet das um (`pmset disablesleep`):

- **Schlafsperre:** AN heißt, der Mac schläft auch zugeklappt nicht – dann **nicht in die Tasche**, Akku und Wärme im
  Blick behalten.
- **Deckel, Ruhezustand, Bildschirm aus:** aktuelle Werte aus `pmset`.
- **Wachhalter im Leerlauf:** Programme, die den Ruhezustand gerade verhindern. Sie wirken nicht bei zugeklapptem
  Deckel.
- **Fazit** in einem Satz.
- **Befehl in die Zwischenablage:** die passenden Terminal-Befehle zum Kopieren.
- **Direkt ausführen:** macOS fragt im eigenen Dialog nach deinem Passwort; Stromstatus selbst läuft nie mit
  Root-Rechten und speichert nichts.

## Weitere Einträge

- **Ladezustand protokollieren …** (⌘L): schreibt eine Zeile ins Ladegrund-Protokoll, optional mit deiner Notiz
  (z. B. „Powerbank“, „Ladegrenze 80 %“). Automatisch passiert das bei jeder Änderung des Ladezustands.
- **Ladegrund-Protokoll öffnen:** `~/Library/Logs/stromstatus/charge-reasons.log`.
- **Werte kopieren** (⌘C): alle Zeilen als Text, z. B. für ein Issue.
- **Erklärung der Anzeige:** Kurzlegende direkt im Menü.
- **Über Stromstatus:** Version, Bauzeit, Lizenz.
- **Stromstatus beenden** (⌘Q): bleibt beendet bis zur nächsten Anmeldung.

## Häufige Fragen

**Mein Mac zieht am neuen Netzteil nur 1 W – ist das Netzteil kaputt?**
Meist nicht. Steht am Akku ⏸, hat macOS beschlossen, gerade nicht zu laden (Ladegrenze oder Optimiertes Laden). Der
Grund steht im Menü unter „Akku“. Erst wenn dort „lädt“ steht und trotzdem wenig ankommt, lohnt der Blick auf Vertrag,
Angebot und Spannung.

**Ich lade mein iPhone am Mac – wo sehe ich das?**
In der Leiste erscheint der Stecker mit den Watt (ab 3 W), im Menü unter „Leistung“ eine Zeile je USB-C-Anschluss.
Nach dem Anstecken pendelt der Wert einige Sekunden, bis sich iPhone und Mac geeinigt haben; deshalb ist er stärker
geglättet. Den Akkustand des iPhones kennt Stromstatus nicht.

**Was heißt `34/36`?**
34 W kommen an, das Netzteil ist mit 36 W angegeben – es läuft am Anschlag. Liegt die Nennleistung höher als der
Vertrag (z. B. 140-W-Netzteil, aber 36-W-Vertrag), begrenzt meist das Kabel.

**Warum entlädt sich der Akku, obwohl das Netzteil steckt?**
Entweder bewusst (`↓ ⏸` – Optimiertes Laden oder Ladegrenze entlädt bis zur Grenze) oder weil das Netzteil weniger
liefert, als der Mac gerade braucht. Im zweiten Fall fehlt das ⏸.

**Wie viel ist noch in meiner Powerbank?**
„Aus der Quelle seit …“ zeigt, wie viele Wh schon entnommen wurden. Mit der Kapazität der Powerbank (in Wh, nicht mAh)
lässt sich der Rest abschätzen.

**Warum steht bei manchen Werten „–“?**
Mac-Modelle unterscheiden sich; was es nicht gibt, zeigt Stromstatus ehrlich als „–“. Ausnahme USB-C-Anschlüsse: Hat
ein Port keine Messwerte oder gibt er fast nichts ab (unter 0,05 W), fehlt seine Zeile ganz.

## Wie es funktioniert

Alles wird ohne Root-Rechte gelesen:

| Quelle | Wofür |
|---|---|
| SMC-Schlüssel `PDTR`, `PSTR`, `PHPC` (auf dem M4 `PHPS`) | Kabel, System gesamt, CPU + GPU |
| SMC-Schlüssel `D<n>JV`, `D<n>JI` | Spannung und Strom, die USB-C-Anschluss n abgibt |
| IORegistry-Ebene `IOPort` (`Port-USB-C@n` → USB-Gerät) | Name und zugeteilter Strom des Geräts an Anschluss n |
| IOReport „Energy Model“ → `GPU Energy` | GPU-Leistung |
| IORegistry `AppleSmartBattery`, `AppleSmartBatteryPack`, `AppleChargerData` | Akku, Netzteil-Vertrag und Messwerte, Ladegrund-Codes |
| `/Library/Preferences/com.apple.powerd.charging.plist` | Aktive Ladegrenze / Optimiertes Laden |
| `pmset -g custom`, `IOPMCopySystemPowerSettings`, Zusicherungen | Energiemodus, Schlafeinstellungen, Wachhalter |
| `sysctl`, `ProcessInfo`, `/Library/Logs/DiagnosticReports` | Thermik, Last, Speicher, Laufzeit, Panik-Berichte |

**USB-C: Eingang und Ausgang.** Was über das Kabel *hereinkommt* (Netzteil, Powerbank), zeigt die Zeile „Netzteil“ –
egal ob an MagSafe oder an einem USB-C-Anschluss. Die USB-Zeilen zeigen nur, was der Mac *abgibt*. Ein Anschluss, über
den der Mac selbst geladen wird, erscheint dort nie: Er meldet dann eine Stromquelle, und seine Ausgangswerte bleiben
bei 0 (geprüft auf dem MacBook Pro M5 Pro). Die Zuordnung Messwert ↔ Anschluss ist auf dem MacBook Pro M5 Pro und dem
MacBook Air M4 bestätigt, auf anderen Modellen noch nicht – Beobachtungen bitte als Issue.

Der Strommesser des Akkus reagiert für eine Live-Anzeige viel zu träge. Deshalb ist die Akkubilanz *Kabel minus
System*; sie enthält Wandlungsverluste, daher gilt alles unter 3 W als Ruhe.

Stromstatus ändert nur zweierlei: seine eigene, befristete „Wach bleiben“-Zusicherung und – nur auf Klick und mit
deinem Passwort im macOS-Dialog – `pmset disablesleep`.

## Deinstallieren

```bash
cd stromstatus && ./install.sh remove
```

Das entfernt Programm und Anmeldeobjekt. Das Ladegrund-Protokoll unter `~/Library/Logs/stromstatus/` bleibt; es kann
von Hand gelöscht werden.
