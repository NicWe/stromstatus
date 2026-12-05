// Stromstatus – englische Übersetzungen. Copyright 2026 Nico Wulff (NicWe) · Apache License 2.0
//
// Schlüssel = deutscher Text aus L(…) in stromstatus.swift (exakt, inkl. Leerzeichen und %@/%%).
// Nach jeder Textänderung prüfen: ./stromstatus --i18n-check .  (muss ohne Befund sein)
// Sortiert wie die Ausgabe von --i18n-check.

let englisch: [String: String] = [
    "  (CPU+GPU %@ W abzüglich GPU)":
        "  (CPU+GPU %@ W minus GPU)",
    "  von %@ W Nennleistung":
        "  of %@ W rated",
    " (%@ %% des Vertrags)":
        " (%@ %% of contract)",
    " (Netzteil %@ W)":
        " (charger %@ W)",
    " (warm – Laden kann pausieren)":
        " (warm – charging may pause)",
    " · Abfall %@ V/A":
        " · drop %@ V/A",
    " · entlädt bis zur Grenze, falls darüber":
        " · drains to the limit if above",
    " · ohne %@ Schlaf":
        " · excl. %@ sleep",
    " – gewollt %@":
        " – on purpose %@",
    " ⚠︎ heiß":
        " ⚠︎ hot",
    "%@ (vermutet)":
        "%@ (suspected)",
    "%@ T %@ h":
        "%@ d %@ h",
    "%@ W (Mittel 10 s)":
        "%@ W (10 s average)",
    "%@ bis %@ · gilt nur aufgeklappt":
        "%@ until %@ · lid open only",
    "%@, bis du ausschaltest · gilt nur aufgeklappt":
        "%@ until you switch it off · lid open only",
    ", voll":
        ", full",
    "1 Stunde":
        "1 hour",
    "2 Stunden":
        "2 hours",
    "30 Minuten":
        "30 minutes",
    "4 Stunden":
        "4 hours",
    "; offen halten ihn gerade %@ Wachhalter wach":
        "; with the lid open, %@ sleep blockers keep it awake right now",
    "; offen hält ihn gerade ein Wachhalter wach":
        "; with the lid open, one sleep blocker keeps it awake right now",
    "AN – Mac schläft auch zugeklappt nicht (nicht in die Tasche!)":
        "ON – Mac doesn't sleep even with the lid closed (not in a bag!)",
    "AN ⚠︎":
        "ON ⚠︎",
    "Abbrechen":
        "Cancel",
    "Akku":
        "Battery",
    "Akku (Bilanz):      %@  (+ lädt, − entlädt)":
        "Battery (balance):  %@  (+ charging, − draining)",
    "Akku auf kritischem Stand":
        "Battery at critical level",
    "Akku heiß (%@ °C) – macOS bremst oder pausiert das Laden":
        "Battery hot (%@ °C) – macOS slows down or pauses charging",
    "Akku laut Akkuchip (verzögert):  %@ W":
        "Battery per gauge (delayed):  %@ W",
    "Akku laut Akkuchip: %@  (verzögert)":
        "Battery (gauge):    %@  (delayed)",
    "Akku meldet Defekt (PermanentFailureStatus %@) – Service":
        "Battery reports a failure (PermanentFailureStatus %@) – service",
    "Akku ↑ lädt · ↓ entlädt · 0 ruht (Bilanz unter 3 W) – der Umriss zeigt den Ladestand":
        "Battery ↑ charging · ↓ draining · 0 idle (balance below 3 W) – the outline shows the charge level",
    "Akku:  %@":
        "Battery:  %@",
    "Akkubetrieb":
        "on battery",
    "Akkuzustand laut macOS: %@":
        "Battery condition per macOS: %@",
    "Angebot:  %@":
        "Offered:  %@",
    "Aus der Quelle seit %@:  %@ Wh":
        "Drawn from source since %@:  %@ Wh",
    "Aus – Ruhezustand nach den pmset-Zeiten":
        "Off – sleeps according to the pmset timers",
    "Ausführliche Anleitung auf GitHub öffnen":
        "Open detailed guide on GitHub",
    "Ausschalten":
        "Turn off",
    "Ausschalten – normal schlafen":
        "Turn off – sleep normally",
    "Automatisch":
        "Automatic",
    "Befehl in die Zwischenablage":
        "Copy command to clipboard",
    "Bildschirm anlassen":
        "Keep display on",
    "Bildschirm aus (displaysleep):  am Netz %@ · auf Akku %@":
        "Display off (displaysleep):  on power %@ · on battery %@",
    "CPU ohne GPU":
        "CPU without GPU",
    "CPU:  %@ W":
        "CPU:  %@ W",
    "Code %@ · %@":
        "Code %@ · %@",
    "Deckel:  %@":
        "Lid:  %@",
    "Direkt ausführen (macOS fragt nach dem Passwort)":
        "Run directly (macOS asks for your password)",
    "Eingang:  %@ · %@ · %@ W":
        "Input:  %@ · %@ · %@ W",
    "Einschalten – zugeklappt wach bleiben":
        "Turn on – stay awake with the lid closed",
    "Energiemodus:  %@ · Thermik %@":
        "Energy mode:  %@ · thermal %@",
    "Erklärung der Anzeige":
        "Explanation of the display",
    "Fazit:  %@":
        "Verdict:  %@",
    "GPU (IOReport):     %@  (Mittel 3 s)":
        "GPU (IOReport):     %@  (3 s average)",
    "GPU, Mittel über 10 s":
        "GPU, 10 s average",
    "GPU:  %@":
        "GPU:  %@",
    "Gebaut: %@":
        "Built: %@",
    "Gestartet:  %@ (seit %@)":
        "Booted:  %@ (up %@)",
    "Hohe Leistung":
        "High Power",
    "IOPMAssertionCreateWithName ist fehlgeschlagen.":
        "IOPMAssertionCreateWithName failed.",
    "Kabel (PDTR):       %@":
        "Cable (PDTR):       %@",
    "Kapazität unter 80 % – Austausch empfohlen":
        "Capacity below 80 % – replacement recommended",
    "Kapazität:  %@ %% der Nennkapazität (%@/%@ mAh) · %@ Zyklen":
        "Capacity:  %@ %% of design capacity (%@/%@ mAh) · %@ cycles",
    "Ladebremse:  %@  (SlowChargingReason / TimeChargingThermallyLimited)":
        "Charge throttling:  %@  (SlowChargingReason / TimeChargingThermallyLimited)",
    "Ladechip-Grund:  %@ = %@  (NotChargingReason / SMC CHNC)":
        "Charger reason:  %@ = %@  (NotChargingReason / SMC CHNC)",
    "Ladegrenze":
        "charge limit",
    "Ladegrenze erreicht":
        "charge limit reached",
    "Ladegrund-Protokoll öffnen":
        "Open charge-reason log",
    "Laden wurde wegen Wärme gedrosselt (TimeChargingThermallyLimited %@)":
        "Charging was throttled due to heat (TimeChargingThermallyLimited %@)",
    "Laderegel:  %@":
        "Charge policy:  %@",
    "Ladezustand protokollieren":
        "Log charge state",
    "Ladezustand protokollieren …":
        "Log charge state …",
    "Ladezustand protokollieren: schreibt nach ~/Library/Logs/stromstatus/charge-reasons.log":
        "Log charge state: writes to ~/Library/Logs/stromstatus/charge-reasons.log",
    "Last:  %@ · Speicherdruck %@ · Swap %@ MB":
        "Load:  %@ · memory pressure %@ · swap %@ MB",
    "Leiste (von links)":
        "Menu bar (from the left)",
    "Leistung (2 s, geglättet)":
        "Power (2 s, smoothed)",
    "Leistung alle 2 s, leicht geglättet; darunter Diagnose zu Netzteil, Akku und System":
        "Power every 2 s, slightly smoothed; below it a diagnosis of charger, battery and system",
    "Leistungsaufnahme des Macs auf einen Blick: Netzteil, Akku, System, CPU und GPU in Watt, dazu Diagnose zu Netzteil, Ladezustand, Akku und Ruhezustand.":
        "Your Mac's power draw at a glance: charger, battery, system, CPU and GPU in watts, plus a diagnosis of charger, charge state, battery and sleep.",
    "Letzter Panik-Bericht:  %@":
        "Last panic report:  %@",
    "Liest Werte über teils undokumentierte Apple-Schnittstellen (SMC, IOReport, powerd) – ohne Root-Rechte, ohne Netzwerk, ohne Abhängigkeiten.":
        "Reads values through partly undocumented Apple interfaces (SMC, IOReport, powerd) – without root privileges, network access or dependencies.",
    "Mac bleibt auch zugeklappt an – nur auf dem Tisch, Akku/Wärme im Blick":
        "Mac stays on even with the lid closed – only on a desk, keep an eye on battery/heat",
    "Mac bleibt wach (Bildschirm darf ausgehen)":
        "Mac stays awake (display may turn off)",
    "Mac und Bildschirm bleiben wach":
        "Mac and display stay awake",
    "Menü":
        "Menu",
    "Netz %@":
        "AC %@",
    "Netzteil":
        "Charger",
    "Netzteil wird ausgehandelt":
        "charger negotiation in progress",
    "Netzteil liefert / Nennleistung in W – z. B. 34/36 = Netzteil am Anschlag":
        "Charger delivers / rated power in W – e.g. 34/36 = charger at its limit",
    "Netzteil:  %@":
        "Charger:  %@",
    "Netzteilspannung lag in der letzten Minute unter 95 % des Vertrags (nur dann sichtbar)":
        "Charger voltage was below 95 % of the contract within the last minute (only shown then)",
    "Normal":
        "Normal",
    "Optimiertes Laden":
        "Optimized Charging",
    "Optimiertes Laden:  %@":
        "Optimized Charging:  %@",
    "Protokollieren":
        "Log",
    "Quelle: %@":
        "Source: %@",
    "Restlaufzeit:  ~%@ (macOS-Schätzung)":
        "Time remaining:  ~%@ (macOS estimate)",
    "Ruhezustand bei Leerlauf (sleep):  am Netz %@ · auf Akku %@":
        "Idle sleep (sleep):  on power %@ · on battery %@",
    "Schlaf":
        "Sleep",
    "Schlafsperre (pmset disablesleep):  %@":
        "Sleep lock (pmset disablesleep):  %@",
    "Seit %@:  min %@ · max %@ · max %@ W · Warnungen %@":
        "Since %@:  min %@ · max %@ · max %@ W · warnings %@",
    "Spannung:  %@ %%%@ · %@":
        "Voltage:  %@ %%%@ · %@",
    "Status prüfen":
        "check status",
    "Stromsparen":
        "Low Power",
    "Stromstatus beenden":
        "Quit Stromstatus",
    "System":
        "System",
    "System (PSTR):      %@":
        "System (PSTR):      %@",
    "System gesamt:  %@ W":
        "System total:  %@ W",
    "Temperatur:  %@":
        "Temperature:  %@",
    "Unbegrenzt":
        "Indefinitely",
    "Vertrag:  %@ · %@ · max %@":
        "Contract:  %@ · %@ · max %@",
    "Voll in:  ~%@":
        "Full in:  ~%@",
    "Wach bleiben ist an – der Mac schläft im Leerlauf nicht":
        "Stay awake is on – the Mac won't idle-sleep",
    "Wach bleiben ließ sich nicht einschalten":
        "Could not turn on Stay awake",
    "Wach bleiben:  AN – noch %@":
        "Stay awake:  ON – %@ left",
    "Wach bleiben:  AN – unbegrenzt":
        "Stay awake:  ON – indefinitely",
    "Wach bleiben:  aus":
        "Stay awake:  off",
    "Wach bleiben: wie caffeinate, wirkt nur aufgeklappt · Zugeklappt wach bleiben: pmset disablesleep":
        "Stay awake: like caffeinate, lid open only · Stay awake with the lid closed: pmset disablesleep",
    "Wachhalter im Leerlauf:  %@  (wirken nicht bei zugeklapptem Deckel)":
        "Idle sleep blockers:  %@  (no effect with the lid closed)",
    "Wandlungsverlust:  %@ W · Telemetriefehler %@":
        "Conversion loss:  %@ W · telemetry errors %@",
    "Warnung ⚠︎":
        "warning ⚠︎",
    "Was ist in Systemeinstellungen → Batterie eingestellt, oder was ist gerade besonders? (optional)":
        "What is set in System Settings → Battery, or what is special right now? (optional)",
    "Werte kopieren":
        "Copy values",
    "Wärme %@":
        "heat %@",
    "Leistung und Diagnose oben sind reine Anzeige; anklickbar sind die Einträge darunter":
        "Power and diagnosis at the top are display only; the items below them can be clicked",
    "Zugeklappt wach bleiben:  %@":
        "Stay awake with the lid closed:  %@",
    "Zuklappen = Ruhezustand":
        "closing the lid = sleep",
    "Zustand:  %@ · Ausfallstatus %@":
        "Condition:  %@ · failure status %@",
    "aus":
        "off",
    "aus – Zuklappen schickt den Mac schlafen":
        "off – closing the lid puts the Mac to sleep",
    "ausschalten (normal schlafen)":
        "turn off (sleep normally)",
    "bis %@ %%%@":
        "to %@ %%%@",
    "einschalten (zugeklappt wach)":
        "turn on (awake with the lid closed)",
    "entlädt gewollt %@":
        "draining on purpose %@",
    "entlädt mit %@ W":
        "draining at %@ W",
    "erhöht":
        "elevated",
    "greift gerade":
        "active right now",
    "greift nicht":
        "not active",
    "hoch ⚠︎":
        "high ⚠︎",
    "keine":
        "none",
    "keiner":
        "none",
    "kritisch ⚠︎":
        "critical ⚠︎",
    "langsam laden %@":
        "slow charging %@",
    "lädt":
        "charging",
    "lädt bis %@ %%%@":
        "charging to %@ %%%@",
    "lädt gebremst (SlowChargingReason %@)":
        "charging slowed (SlowChargingReason %@)",
    "lädt mit %@ W":
        "charging at %@ W",
    "lädt nicht":
        "not charging",
    "nach %@ min":
        "after %@ min",
    "nicht angeschlossen":
        "not connected",
    "nicht lesbar":
        "not readable",
    "nie":
        "never",
    "normal":
        "normal",
    "offen":
        "open",
    "pausiert – %@":
        "paused – %@",
    "pausiert – %@ %% erreicht%@":
        "paused – %@ %% reached%@",
    "pausiert – %@ (%@)":
        "paused – %@ (%@)",
    "pausiert – Optimiertes Laden (lädt später fertig)":
        "paused – Optimized Charging (finishes later)",
    "pmset fehlgeschlagen":
        "pmset failed",
    "ruht (Bilanz ±3 W)":
        "idle (balance ±3 W)",
    "unbekannt":
        "unknown",
    "unbekannt %@":
        "unknown %@",
    "unbekannter Ladechip-Grund %@ – Menü „Ladezustand protokollieren …“":
        "unknown charger reason %@ – menu “Log charge state …”",
    "voll":
        "full",
    "wird gemessen …":
        "measuring …",
    "z. B. Ladegrenze 80 %, Optimiertes Laden an, 20-W-Netzteil":
        "e.g. charge limit 80 %, Optimized Charging on, 20 W charger",
    "zu":
        "closed",
    "Über Stromstatus":
        "About Stromstatus",
    "↓6 ⏸  entlädt gewollt bis zur Ladegrenze – kein Netzteilproblem":
        "↓6 ⏸  draining on purpose to the charge limit – not a charger problem",
    "⏸  am Netzteil, aber bewusst nicht geladen (Ladegrenze, Optimiertes Laden, voll)":
        "⏸  plugged in, but deliberately not charging (charge limit, Optimized Charging, full)",
    "⚠︎  mit dem Akku stimmt etwas nicht – Grund im Menü unter „Akku“":
        "⚠︎  something is off with the battery – reason in the menu under “Battery”",
    "⚠︎ Defekt gemeldet":
        "⚠︎ failure reported",
    "⚠︎ SMC nicht lesbar":
        "⚠︎ SMC not readable",
    "⚠︎ außerhalb Toleranz":
        "⚠︎ out of tolerance",
    "✓ in Toleranz (±5 %)":
        "✓ within tolerance (±5 %)",
    "%@:  %@ W · %@ · %@":
        "%@:  %@ W · %@ · %@",
    " (zugeteilt %@)":
        " (allocated %@)",
    "  (davon USB-Geräte %@ W)":
        "  (incl. USB devices %@ W)",
    "USB-Hub":
        "USB hub",
    "System gesamt (enthält CPU, GPU und USB-Geräte)":
        "System total (includes CPU, GPU and USB devices)",
    "USB-Geräte, die der Mac mit Strom versorgt – sichtbar ab 3 W, z. B. wenn ein iPhone lädt":
        "USB devices powered by the Mac – shown from 3 W, e.g. while an iPhone charges",
]
