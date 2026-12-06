# AGENTS.md – Anleitung für KI-Agenten (und alle, die mitentwickeln)

Diese Datei ist die **einzige** Anweisungsquelle für Agenten in diesem Repo. Werkzeugspezifische Dateien (`CLAUDE.md`
usw.) verweisen nur hierher – so bleibt es, damit jeder Agent dieselben Regeln bekommt.

Gibt es im Repo-Wurzelordner eine Datei `UEBERGABE.local.md`, zuerst lesen: eine lokale, per `.gitignore`
ausgeschlossene Übergabenotiz vom Rechner des Maintainers. Nie committen, nie öffentlich zitieren.

## Was Stromstatus ist – und was nicht

Eine **kleine Menüleisten-App mit genau einem Zweck**: Leistungsaufnahme und Ladediagnose für MacBooks mit
Apple-Chip – dazu gehört auch die Leistung, die der Mac an USB-Geräte abgibt. Bewusst *keine* Mac-Werkzeugsammlung, kein Systemmonitor mit Diagrammen, kein Akku-Werkzeug, das das
Ladeverhalten ändert. Im Zweifel ein Feature weglassen.

## Gestaltungsregeln (bitte einhalten)

1. **Eine Swift-Datei** (`stromstatus.swift`) plus je Sprache eine Übersetzungstabelle (`strings-<code>.swift`). Kein
   Xcode-Projekt, keine Swift-Pakete, keine Fremdabhängigkeiten. Bauen = `swiftc -O stromstatus.swift strings-*.swift`.
2. **Nur lesen, kein Root.** Die App liest SMC, IORegistry, IOReport und Einstellungsdateien. Sie schreibt nur ihre
   eigene, befristete Energie-Zusicherung („Wach bleiben“) und – nur auf ausdrücklichen Klick – `pmset disablesleep`
   über den Passwortdialog von macOS (`do shell script … with administrator privileges`). Nie einen privilegierten
   Helfer einbauen.
3. **Kein Netz, keine Telemetrie, kein Auto-Update.** Nutzer kompilieren, was sie lesen können. (Ein Link, den der
   Browser auf Klick öffnet, ist kein Netzverkehr der App.)
4. **Deutsch ist die Quellsprache der Oberfläche.** Jeder sichtbare Text läuft über `L("deutscher Text")` oder
   `L("Text mit %@", wert)` (`String(format:)`). Der deutsche Text *ist* der Schlüssel. Übersetzungen:
   `strings-en.swift` (`englisch`) und `strings-ary.swift` (`darija`, marokkanisches Darija in arabischer Schrift,
   **Entwurf** – Begriffe nach dem Glossar in [`docs/darija.md`](docs/darija.md)). Neue Sprache: Datei
   `strings-<code>.swift`, Eintrag in `uebersetzungen` und in `enum Sprache`. Dabei:
   - keine String-Interpolation in `L("…")`-Schlüsseln – `%@`/`%d` und Argumente verwenden;
   - ein echtes Prozentzeichen in einem Format-Schlüssel ist `%%`;
   - nach Textänderungen `./stromstatus --i18n-check .` – meldet je Sprache fehlende, verwaiste und interpolierte
     Schlüssel sowie abweichende Platzhalter und muss vor jedem Commit ohne Befund sein;
   - eine fehlende Übersetzung fällt zurück (Darija → Englisch → Deutsch, nie Absturz), gilt aber als Fehler;
   - Darija läuft von rechts nach links: Menüs und Infozeilen werden gespiegelt (`rtl`), die Leiste mit den Zahlen
     nicht. Zahlwort-Kongruenz vermeiden (Zahl hinter Doppelpunkt oder Einheit wie „min“), Adjektive passend zum
     Bezugswort (الباطري ist weiblich).
5. **Sprache der Dateien** – Grundsatz: *was Nutzer lesen, dreisprachig (DE/EN/Darija); was Agenten und Entwickler
   lesen, deutsch.*
   Siehe [Doku-Landkarte](#doku-landkarte). Kommentare und Bezeichner im Code sind deutsch.
6. **Sanft scheitern:** ein fehlender SMC-Schlüssel oder eine fehlende IORegistry-Eigenschaft zeigt „–“, nie einen
   Fehler oder Absturz. Mac-Modelle unterscheiden sich. Ausnahme: Zeilen, die es nur je Anschluss gibt (USB-C-Ausgang),
   entfallen ganz, wenn ein Port keine Messwerte hat oder unter 0,05 W liegt.
7. **Unbekanntes ehrlich zeigen:** bekannte Ladegrund-Bits in Worten, Vermutungen mit „(vermutet)“/„(suspected)“,
   unbekannte Bits roh. Keine Bedeutungen erfinden.
8. **Symbole:** SF Symbols nur per API in Menüleiste und Menü. Nie als App-Icon, Logo oder in Bildern für README/Wiki
   (Apples SF-Symbols-Lizenz verbietet das). Das App-Icon ist das eigene Monogramm in `assets/`.
9. **Lizenz:** Apache-2.0. `NOTICE` und den Copyright-Kopf in `stromstatus.swift` erhalten.

## Doku-Landkarte

| Wo | Sprache | Für wen | Inhalt |
|---|---|---|---|
| `README.md` / `README.en.md` / `README.ary.md` | DE / EN / Darija | Besucher | Kurz: was, warum, Leiste, Sicherheit, Installation, Links. Alle inhaltsgleich halten. |
| `wiki/` → Wiki `Anleitung` / `Guide` / `Darija` (+ `Home`, `_Sidebar`) | DE / EN / Darija | Nutzer | Ausführlich: jede Menüzeile, Untermenüs, FAQ, Bildschirmfotos. Der Menüpunkt „Ausführliche Anleitung“ öffnet die Seite in der UI-Sprache. |
| `CONTRIBUTING.md` | DE + EN | Beitragende | Fork → Branch → Pull-Request, Ladegrund-Beobachtungen als Issue. |
| `AGENTS.md` (diese Datei) | DE | Agenten, Entwickler | Regeln, Arbeitsweise, Sackgassen. |
| `docs/charge-reason-codes.md` | DE | Entwickler | Maßgebliche Bit-Tabelle; `ladeGrundBits` im Code spiegelt sie. |
| `docs/darija.md` | DE + Darija | Übersetzer | Glossar und Schreibregeln für `strings-ary.swift`. |

**Sync-Regel:** Wer etwas Sichtbares ändert (Menü, Leiste, Verhalten), zieht im selben Arbeitsschritt nach:
alle `strings-*.swift`, alle `README*.md` und die Wiki-Seiten `wiki/Anleitung.md`, `wiki/Guide.md`, `wiki/Darija.md`. Ändert sich die
Bit-Tabelle, ändern sich `docs/charge-reason-codes.md` und `ladeGrundBits` im selben Commit.

**Wiki-Quellen liegen in `wiki/`** und werden wie Code per Pull-Request geändert. Nach dem Merge überträgt die Action
`.github/workflows/wiki.yml` den Ordner ins GitHub-Wiki (eigenes Git-Repo `stromstatus.wiki.git`, Branch `master`);
Dateien, die in `wiki/` fehlen, löscht sie dort. Deshalb **nie direkt im Wiki bearbeiten** – der nächste Lauf
überschreibt es. Links zwischen Wiki-Seiten ohne `.md` (`[Guide](Guide)`), Bilder unter `wiki/bilder/`. Im Wiki steht
nur Erklärtext für Nutzer – nichts, wovon Code oder Build abhängen.

Die Action braucht das Repo-Secret `WIKI_TOKEN` (`GITHUB_TOKEN` darf nicht ins Wiki schreiben): ein fein granuliertes
Token des Maintainers, nur für `NicWe/stromstatus`, Recht *Contents: Read and write*, mit Ablaufdatum. Falls es ins
Wiki nicht pushen darf (Fehler 403 im Lauf): klassisches Token mit Scope `public_repo`. Fehlt das Secret, endet der
Lauf grün mit Hinweis; manuell starten: Actions → Wiki → *Run workflow*.

## Arbeitsweise mit Git und GitHub

- **`main` ist geschützt** (Ruleset): Änderungen nur per Pull-Request, kein Force-Push, kein Löschen. Wer keine
  Schreibrechte hat, forkt, arbeitet auf einem Branch im Fork und stellt einen Pull-Request gegen `main`.
- **Ausnahme:** der Maintainer (Admin) – und Agenten in seinem Auftrag – dürfen direkt nach `main` pushen. Nur für
  kleine Änderungen, die lokal die Prüfungen unter [Testen](#testen) bestanden haben. Größeres über einen Branch mit
  Pull-Request.
- **CI** (`.github/workflows/check.yml`, macOS): kompiliert mit `-warnings-as-errors`, führt `--i18n-check` und einen
  Rauchtest (`--print` de/en/ary, `--charge-reason`) aus. Muss vor dem Merge grün sein. Der Rauchtest läuft ohne Akku und
  SMC – er prüft also Regel 6.
- **Commits:** Nachrichten auf Englisch (öffentliches Projekt), keine privaten E-Mail-Adressen als Autor – die
  GitHub-noreply-Adresse verwenden. Keine Secrets, keine Beobachtungsdaten mit Zeitstempeln einzelner Macs (die bleiben
  privat beim Maintainer; in die Doku nur verallgemeinert).

## Testen

Es gibt keine Unit-Tests; die Hardware ist der Test. Vor einem Commit:

```bash
swiftc -O -warnings-as-errors -o /tmp/stromstatus stromstatus.swift strings-*.swift
/tmp/stromstatus --i18n-check .                    # muss ohne Befund sein
/tmp/stromstatus --print                           # Deutsch (bei deutschem System)
STROMSTATUS_LANG=en /tmp/stromstatus --print       # Englisch
STROMSTATUS_LANG=ary /tmp/stromstatus --print      # Darija
/tmp/stromstatus --charge-reason
```

Dann `./install.sh` und Menüleiste plus jedes Untermenü in jeder Sprache ansehen (laufende Instanz z. B. auf Darija:
`launchctl setenv STROMSTATUS_LANG ary && launchctl kickstart -k gui/$(id -u)/io.github.nicwe.stromstatus`, zurück mit
`launchctl unsetenv STROMSTATUS_LANG` und erneutem `kickstart -k`). Nur live prüfbar (Nutzer fragen): Energiemodi inkl.
Hohe Leistung, Wach bleiben mit/ohne Bildschirm, Ladegrenze / Optimiertes Laden / voll / Powerbank, Schlafsperre bei
zugeklapptem Deckel, USB-Geräte (iPhone am Mac laden, Dock), Laden über einen USB-C-Port statt MagSafe (Port darf nicht als USB-Gerät erscheinen).

## Was NICHT funktioniert hat (nicht ohne neue Belege wieder versuchen)

- **Akkuleistung aus dem Akkuchip** (`InstantAmperage × Voltage`): hinkt 30 s und mehr hinterher, zeigte −66 W,
  während 34 W hereinkamen und macOS „lädt“ meldete. Akkuleistung ist daher `PDTR − PSTR`; der Akkuchip-Wert steht
  nur zum Vergleich im Menü.
- **SMC `PPBR` als Akkuleistung:** bleibt lastunabhängig bei ~0,6 W.
- **SMC `PCPC`/`PCPG`** (CPU/GPU, von anderen Tools auf älteren Macs genutzt): gibt es auf dem M5 Pro nicht.
- **IOReport-CPU-Kanäle** in der Gruppe „Energy Model“: bleiben auf dem M5 Pro bei 0 → CPU = `PHPC − GPU`. `PHPC`
  enthält die GPU bereits (beides addiert läge über der Systemleistung).
- **`PHPC` auf dem M4 (MacBook Air):** existiert, bleibt aber bei ~0 W → Ersatz `PHPS`, wenn `PHPC` < 0,1 W.
- **GPU-Energie als 1-s-Werte:** der Zähler springt in Schüben (3–66 W bei konstanter Last) → Mittel über 10 s.
- **IOPS-Zustand „Optimized Battery Charging“:** nie gemeldet; die echte Quelle ist die powerd-Regeldatei
  (`ChargeCtrlPolicy`, `reason`, `soclimit`, `drain`), nur gültig, wenn ihre `bootSessionUUID` zu
  `kern.bootsessionuuid` passt. Bekannte `reason`-Werte: `manualChargeLimit`, `optimizedChargeLimit`,
  `optimizedBatteryCharging`.
- **USB-Geräte über Akku- oder Systemwerte:** geht nicht. Die echte Quelle ist SMC `D<n>JV × D<n>JI` (Ausgangsspannung
  × -strom von USB-C-Port n, n = `PortNumber` von `Port-USB-C@n`; auf M5 Pro und M4 (MacBook Air) geprüft, `D<n>VD` bleibt 0). Name und
  zugeteilter Strom kommen aus der IORegistry-Ebene `IOPort` (Port → Transport USB2/USB3 → `IOUSBHostDevice`,
  `SOPMfgString`, `UsbPowerSinkAllocation`). `PSTR` enthält diese Leistung bereits (nicht addieren, ~3 W Aufwand des
  Macs kommen hinzu). Ein ladendes iPhone pendelt nach dem Anstecken ~10 s zwischen 4 und 14 W → stärker glätten.
  Kein iPhone-Akkustand, keine PDO/RDO ohne Fremdwerkzeug. Lädt der Mac über einen USB-C-Port, bleiben dessen
  `D<n>JV/JI` bei 0 (nur Ausgang, auf dem M5 Pro geprüft); zusätzlich hängt dann eine Stromquelle („USB-PD [*]“)
  unter seinem „Power In“ → Port wird ausgeschlossen (Stromquelle unter „Power In“ oder > 6 V).
- **`PSTR` gegen `PDTR`:** `PSTR` ist ungefähr `PDTR` der Vorsekunde – die Akkubilanz mischt daher Zeitpunkte und
  zeigt bei Lastsprüngen kurze Ausreißer; die Glättung dämpft das.
- **Akkutemperatur / `PermanentFailureStatus` am `AppleSmartBattery`:** auf dem M5 Pro nur eine Ebene tiefer im Kind
  `AppleSmartBatteryPack` (`BatteryData`). Ältere Modelle haben sie direkt. Beides lesen.
- **`ChargerInhibitReason`** ist nur in `AppleChargerData` (`ChargerData`) vollständig, nicht in der Kopie am Akku.
- **`AvgTimeToEmpty/Full`:** 65535 heißt „unbekannt“, nicht 45 Tage.
- **IOPS `BatteryHealth`:** fehlt auf dem MacBook Pro M5 → Zustand kommt aus der IORegistry.
- **`NotChargingReason` als Quelle für „am Netz / auf Akku“:** das Register hinkt nach dem Abstecken bis zu Minuten
  hinterher → Netzstatus immer aus `ExternalConnected`.
- **Deaktivierte `NSMenuItem`s als Infozeilen:** macOS zeichnet sie zu blass, auch mit eigener Farbe → Infozeilen sind
  eigene Views in voller Textfarbe.
- **SF Symbol als App-Icon:** Lizenzverstoß, entfernt.
- **Top-Level-Code in `stromstatus.swift`:** mit zwei Quelldateien erlaubt `swiftc` Top-Level-Anweisungen nur in einer
  Datei namens `main.swift` → Einstieg ist `@main enum Start` am Ende von `stromstatus.swift`.
- **Lokale `README.md` aus dem Menü öffnen:** macOS öffnet sie im Texteditor; der Anker `#readme` auf der Projektseite
  springt nicht mehr → der Menüpunkt öffnet die Wiki-Seite.

## Offene Fragen / Ideen (keine Versprechen)

- Weitere Ladegrund-Bits (`NotChargingReason`, `ChargerInhibitReason`) über das Ladegrund-Protokoll sammeln; Stand in
  [`docs/charge-reason-codes.md`](docs/charge-reason-codes.md). Kandidaten für die Anzeige, sobald ein zweiter Mac sie
  bestätigt: `ChargerInhibitReason 0x10001000` (Entladephase), `NotChargingReason 0x2000` (Aushandlung beim Anstecken,
  derzeit „vermutet“; auf M5 Pro und M4 jeweils direkt nach dem Anstecken gesehen, Bedeutung noch nicht gezielt geprüft).
- Weitere SMC-Schlüssel-Varianten anderer Modelle (M1–M3, Pro/Max/Ultra, Desktops) – auch, ob `D<n>` dort ebenfalls
  zur `PortNumber` passt (auf M5 Pro und M4 bestätigt).
- Notarisierter Release-Build – nur, wenn er Regel 3 nicht dem Sinn nach bricht.
