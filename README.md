# Stromstatus

<img src="assets/icon-1024.png" alt="Stromstatus-Icon" width="128" align="right">

**Deutsch** · [English](README.en.md) · [الدارجة](README.ary.md)

**Die Leistungsaufnahme deines Macs auf einen Blick – direkt in der Menüleiste, ohne Klick.**

Stromstatus ist eine kleine Menüleisten-App für MacBooks mit Apple-Chip. Sie zeigt laufend in einer Zeile, wie viele
Watt über das Kabel hereinkommen, ob der Akku lädt oder sich entlädt, was System, CPU und GPU verbrauchen und wie viel
der Mac an USB-Geräte abgibt (z. B. ein iPhone, das lädt). Ein Klick öffnet die Diagnose: USB-C-Ladevertrag, gemessene Eingangsspannung, Ladegrenzen und *warum* macOS (nicht) lädt,
Akkuzustand und -temperatur, Schlafeinstellungen und mehr.

```text
⚡ 34/36   🔋↑10   Σ 24   🔌 11   ▣ 2   ⬡ 1 W
```

*(Skizze – die echte Leiste nutzt SF Symbols und passt sich heller und dunkler Menüleiste an)*

- **Nur lesend, kein Root, kein Netz, keine Abhängigkeiten.** Eine Swift-Datei, lokal kompiliert.
- **Oberfläche auf Deutsch, Englisch oder marokkanischem Darija** (Entwurf), je nach Systemsprache.
- **Frei und quelloffen** unter der Apache-Lizenz 2.0.

## Warum?

macOS zeigt einen Prozentwert und „Wird geladen“ – aber nicht, dass dein 140-W-Netzteil nur 34 W liefert, weil das
Kabel einen 36-W-Vertrag ausgehandelt hat; dass sich der Akku *gewollt* auf 80 % entlädt, weil Optimiertes Laden greift;
oder dass die Spannung einer billigen Powerbank unter die USB-PD-Toleranz sackt. Stromstatus macht das sichtbar.

Besonders irreführend ist das **intelligente Laden** bei der Fehlersuche: Man probiert ein neues Ladeumfeld aus –
anderes Netzteil, neues Kabel, Powerbank, Steckdose im Zug – und plötzlich zieht der Mac nur noch ein Watt. Verdächtig
sind sofort Quelle, Netzteil oder Kabel. Tatsächlich hat macOS (Ladegrenze oder Optimiertes Laden) nur für sich
beschlossen, gerade nicht laden zu wollen – und sagt das nirgends deutlich. Stromstatus zeigt dann ⏸ am Akku und im
Menü den Grund, zum Beispiel „pausiert – 80 % erreicht (Optimiertes Laden)“.

## Die Leiste

| Symbol | Bedeutung |
|---|---|
| ⚡ `34/36` | Leistung vom Kabel / Nennleistung des Netzteils (nur angesteckt). `34/36` = Netzteil am Anschlag. |
| 🔋 ↑ / ↓ / 0 | Akku lädt / entlädt / ruht (Bilanz unter 3 W). Der Umriss zeigt den Ladestand in 25-%-Stufen. |
| 🔋 ⏸ | Netzteil dran, aber macOS lädt **bewusst nicht** (Ladegrenze, Optimiertes Laden, voll). |
| 🔋 ↓6 ⏸ | Netzteil dran, aber macOS **entlädt gewollt** bis zur Grenze (z. B. Optimiertes Laden 100 → 80 %). Kein Netzteilproblem. |
| 🔋 ⚠︎ | Mit dem Akku stimmt etwas nicht – Details im Menü. |
| ☕ (vorn) | **Wach bleiben** ist an – der Mac schläft im Leerlauf nicht. |
| Σ | System gesamt (enthält CPU, GPU und USB-Geräte). |
| Stecker | USB-Geräte, die der Mac mit Strom versorgt (z. B. ein iPhone, das lädt). Erscheint ab 3 W, verschwindet unter 2 W. Bereits in Σ enthalten – nicht addieren. |
| CPU-Chip | CPU (Paketleistung minus GPU). |
| Würfel | GPU, Mittel über 10 Sekunden. |
| ⚠︎ (vorn) | Netzteilspannung lag in der letzten Minute unter 95 % des Vertrags (bei > 1 A) – außerhalb der USB-PD-Toleranz. |

Das Menü zeigt dieselben Werte genauer, dazu die Diagnose zu **Netzteil**, **Akku** und **System**, die Funktionen
**Wach bleiben** (wie `caffeinate`) und **Zugeklappt wach bleiben** (`pmset disablesleep`, mit Passwortdialog von
macOS) sowie das **Ladegrund-Protokoll**. Jede Zeile erklärt die **[ausführliche Anleitung im
Wiki](https://github.com/NicWe/stromstatus/wiki/Anleitung)**.

## Voraussetzungen

- Mac mit Apple-Chip (getestet auf MacBook Pro M5 Pro und MacBook Air M4, macOS 27.2). Intel-Macs werden nicht
  unterstützt.
- Xcode Command Line Tools (`xcode-select --install`) für `swiftc`.

Desktop-Macs ohne Akku funktionieren, aber das meiste Interessante dreht sich ums Laden.

## Installation

```bash
git clone https://github.com/NicWe/stromstatus.git
cd stromstatus
./install.sh            # kompiliert nach ~/.local/bin/stromstatus und startet es bei der Anmeldung (LaunchAgent)
./install.sh remove     # stoppt es und entfernt Programm und LaunchAgent
```

Nach einem `git pull` einfach `./install.sh` erneut ausführen. Ein fertiges Programm gibt es mit Absicht nicht: Du
kompilierst, was du lesen kannst.

## Kommandozeile

```bash
stromstatus --print            # alle Werte und die Diagnose einmal ausgeben, ohne Menüleiste
stromstatus --charge-reason    # eine Markdown-Tabellenzeile zum aktuellen Ladezustand (auch: --ladegrund)
stromstatus --i18n-check .     # für Entwickler: ist jeder Text in allen Übersetzungen (en, ary) vorhanden? (siehe AGENTS.md)
STROMSTATUS_LANG=en stromstatus --print   # Sprache erzwingen (de, en oder ary)
```

## Was Stromstatus liest – und was es ändert

Alles wird ohne Root-Rechte gelesen: SMC-Schlüssel (Kabel, System, CPU+GPU, USB-C-Ports), IOReport (GPU-Energie), IORegistry
(Akku, Netzteil-Vertrag, Ladegrund-Codes, USB-Geräte), die Laderegeln von powerd, `pmset`, `sysctl`. Fehlt auf einem Modell ein Wert,
steht dort „–“; ein USB-C-Anschluss ohne Messwerte bekommt gar keine Zeile. Einzelheiten in der [Anleitung](https://github.com/NicWe/stromstatus/wiki/Anleitung#wie-es-funktioniert).

Stromstatus ändert nur zweierlei: seine eigene, befristete „Wach bleiben“-Zusicherung – und, nur wenn du klickst und
im macOS-Dialog dein Passwort eingibst, `pmset disablesleep`.

## Ladegründe

Warum macOS *nicht* lädt, verrät es nur als undokumentierte Bitmaske. Stromstatus deutet die bekannten Bits und zeigt
unbekannte roh; bei jeder Änderung schreibt es eine Zeile nach `~/Library/Logs/stromstatus/charge-reasons.log`. Der
Wissensstand steht in [`docs/charge-reason-codes.md`](docs/charge-reason-codes.md). Beobachtungen von anderen Macs sind
sehr willkommen – siehe [Mitmachen](CONTRIBUTING.md).

## Mitmachen

Issues und Pull-Requests sind willkommen: Repo forken, auf einem Branch arbeiten, Pull-Request gegen `main` stellen.
Details in [`CONTRIBUTING.md`](CONTRIBUTING.md); die Entwicklungsregeln stehen in [`AGENTS.md`](AGENTS.md).

## Lizenz

Copyright 2026 Nico Wulff (NicWe). Lizenziert unter der [Apache License 2.0](LICENSE); siehe [`NOTICE`](NOTICE). Wer
Stromstatus weitergibt oder forkt, behält die NOTICE-Datei und ihre Namensnennung.

Das Icon (Monogramm „N über W“) gehört zum Projekt und steht unter derselben Lizenz; SF Symbols werden nur über Apples
API in der Oberfläche verwendet, nicht als Icon.
