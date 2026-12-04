#!/bin/bash
# Stromstatus bauen und als Anmeldeobjekt (LaunchAgent) starten.
#   ./install.sh                     bauen + (neu) starten
#   ./install.sh remove|entfernen    stoppen + LaunchAgent und Programm löschen
# Löst eine frühere private Fassung ab (LaunchAgent local.powerbar, ~/.local/bin/powerbar).
set -euo pipefail

dir="$(cd "$(dirname "$0")" && pwd)"
bin="${HOME}/.local/bin/stromstatus"
label="io.github.nicwe.stromstatus"
plist="${HOME}/Library/LaunchAgents/${label}.plist"
domain="gui/$(id -u)"

stop() {   # $1 = Label
    launchctl bootout "${domain}/$1" 2>/dev/null || true
    # bootout arbeitet asynchron – warten, bis der Dienst wirklich weg ist (sonst „Bootstrap failed: 5“)
    for _ in $(seq 1 50); do
        launchctl print "${domain}/$1" >/dev/null 2>&1 || return 0
        sleep 0.1
    done
}

case "${1:-}" in
    remove|entfernen)
        stop "${label}"
        rm -f "${plist}" "${bin}"
        echo "Stromstatus removed / entfernt."
        exit 0 ;;
    "") ;;
    *) echo "usage: $0 [remove]" >&2; exit 2 ;;
esac

command -v swiftc >/dev/null || { echo "swiftc not found – run: xcode-select --install" >&2; exit 1; }
mkdir -p "$(dirname "${bin}")" "$(dirname "${plist}")"
tmp="$(mktemp -d)"; trap 'rm -rf "${tmp}"' EXIT
swiftc -O -o "${tmp}/stromstatus" "${dir}/stromstatus.swift" "${dir}/strings-en.swift"

# Übersetzungen prüfen (nur Warnung, Installation läuft weiter)
"${tmp}/stromstatus" --i18n-check "${dir}" || echo "warning: --i18n-check found problems (see above)" >&2
install -m 755 "${tmp}/stromstatus" "${bin}"

# Ältere private Fassung „powerbar“ ablösen, falls vorhanden
old="${HOME}/Library/LaunchAgents/local.powerbar.plist"
if [ -f "${old}" ]; then
    stop local.powerbar
    rm -f "${old}" "${HOME}/.local/bin/powerbar"
    echo "old powerbar LaunchAgent removed."
fi

# Bauinfo für „Über Stromstatus“ (Umgebungsvariablen im LaunchAgent, s. Bauinfo in stromstatus.swift)
version="$(git -C "${dir}" describe --tags --always --dirty 2>/dev/null || echo unknown)"
gebaut="$(date '+%Y-%m-%d %H:%M')"

cat > "${plist}" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>${label}</string>
    <key>ProgramArguments</key><array><string>${bin}</string></array>
    <key>EnvironmentVariables</key><dict>
        <key>STROMSTATUS_VERSION</key><string>${version}</string>
        <key>STROMSTATUS_GEBAUT</key><string>${gebaut}</string>
        <key>STROMSTATUS_QUELLE</key><string>${dir}</string>
    </dict>
    <key>RunAtLoad</key><true/>
    <!-- Neustart nur nach Absturz; „Stromstatus beenden“ im Menü bleibt beendet (bis zur nächsten Anmeldung) -->
    <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
    <key>ProcessType</key><string>Interactive</string>
</dict>
</plist>
PLIST

stop "${label}"
launchctl bootstrap "${domain}" "${plist}"
echo "Stromstatus running (${bin}, LaunchAgent ${label})."
