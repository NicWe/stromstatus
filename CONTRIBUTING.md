# Mitmachen · Contributing

[Deutsch](#deutsch) · [English](#english)

## Deutsch

Danke fürs Mitmachen! Stromstatus ist bewusst klein – bitte vorher [`AGENTS.md`](AGENTS.md) lesen (Gestaltungsregeln,
Sackgassen, Testen). Bei größeren Ideen zuerst ein Issue öffnen.

**Code oder Doku ändern**

1. Repo forken, im Fork einen Branch anlegen.
2. Ändern; vor dem Pull-Request lokal prüfen:

   ```bash
   swiftc -O -warnings-as-errors -o /tmp/stromstatus stromstatus.swift strings-*.swift
   /tmp/stromstatus --i18n-check .
   /tmp/stromstatus --print && STROMSTATUS_LANG=en /tmp/stromstatus --print
   ```

3. Pull-Request gegen `main` stellen. Direkt nach `main` geht nichts; der automatische Prüflauf (CI) muss grün sein.
   Bei Erst-Beitragenden startet er nach einer Freigabe durch den Maintainer.

Sichtbare Texte immer über `L("…")` auf Deutsch, mit Übersetzungen in `strings-en.swift` (Englisch) und
`strings-ary.swift` (Darija; wer kein Darija kann, trägt vorläufig den englischen Text ein und vermerkt das im
Pull-Request). Ändert sich etwas Sichtbares, bitte alle `README*.md` und die Wiki-Seiten im Ordner `wiki/` mitpflegen –
das Wiki wird nach dem Merge automatisch daraus aktualisiert, Korrekturen am Wiki also ebenfalls per Pull-Request.

**Darija-Muttersprachler gesucht:** Die Darija-Übersetzung ist ein Entwurf. Korrekturen an `strings-ary.swift` und
`README.ary.md` sind sehr willkommen – Begriffe und Schreibregeln stehen in [`docs/darija.md`](docs/darija.md).

**Ladegrund beobachtet?** Besonders wertvoll, vor allem von anderen Mac-Modellen: `stromstatus --charge-reason`
ausführen (oder im Menü „Ladezustand protokollieren …“), die Zeile in ein Issue kopieren und die letzte Spalte ergänzen
(Einstellungen unter Systemeinstellungen → Batterie, Besonderheiten). Die Zeile enthält Modellkennung, Chip und
macOS-Version, aber nichts Persönliches – trotzdem vor dem Absenden kurz prüfen. Hintergrund:
[`docs/charge-reason-codes.md`](docs/charge-reason-codes.md).

## English

Thanks for contributing! Stromstatus is small on purpose — please read [`AGENTS.md`](AGENTS.md) first (design rules,
dead ends, testing; written in German, the project's source language). For bigger ideas, open an issue first.

**Changing code or docs**

1. Fork the repository and create a branch in your fork.
2. Make your change; check locally before opening the pull request:

   ```bash
   swiftc -O -warnings-as-errors -o /tmp/stromstatus stromstatus.swift strings-*.swift
   /tmp/stromstatus --i18n-check .
   /tmp/stromstatus --print && STROMSTATUS_LANG=en /tmp/stromstatus --print
   ```

3. Open a pull request against `main`. Nothing goes to `main` directly; the automatic check (CI) must pass. For
   first-time contributors it starts once the maintainer approves it.

User-visible texts always go through `L("…")` in German, with translations in `strings-en.swift` (English) and
`strings-ary.swift` (Moroccan Darija; if you don't speak Darija, put the English text there for now and mention it in
the pull request). If you change something visible, please update all `README*.md` files and the wiki pages in the
`wiki/` folder too – the wiki is updated from there automatically after the merge, so wiki fixes are pull requests as well.

**Darija native speakers wanted:** the Darija translation is a draft. Corrections to `strings-ary.swift` and
`README.ary.md` are very welcome — terms and spelling rules are in [`docs/darija.md`](docs/darija.md).

**Observed a charge reason?** Especially valuable from other Mac models: run `stromstatus --charge-reason` (or use
"Log charge state …" in the menu), paste the row into an issue and fill in the last column (settings in System Settings
→ Battery, anything special). The row contains the model identifier, chip and macOS version, but nothing personal —
please check before posting anyway. Background: [`docs/charge-reason-codes.md`](docs/charge-reason-codes.md) (German).
