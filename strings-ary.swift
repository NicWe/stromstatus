// Stromstatus – marokkanisches Darija (arabische Schrift, rechts nach links). Copyright 2026 Nico Wulff (NicWe) ·
// Apache License 2.0
//
// ENTWURF: von Claude im Lektormodus übersetzt, noch nicht muttersprachlich geprüft – Korrekturen willkommen.
// Begriffe einheitlich nach dem Glossar in docs/darija.md. Schlüssel = deutscher Text aus L(…) (exakt).
// Prüfen: ./stromstatus --i18n-check .   Testen: STROMSTATUS_LANG=ary ./stromstatus --print

let darija: [String: String] = [
    "  (CPU+GPU %@ W abzüglich GPU)":
        "  (CPU+GPU %@ W ناقص GPU)",
    "  (davon USB-Geräte %@ W)":
        "  (منها أجهزة USB: %@ W)",
    "  von %@ W Nennleistung":
        "  من أصل %@ W",
    " (%@ %% des Vertrags)":
        " (%@ %% من العقد)",
    " (Netzteil %@ W)":
        " (الشارجور %@ W)",
    " (warm – Laden kann pausieren)":
        " (دافية – الشحن يقدر يوقف)",
    " (zugeteilt %@)":
        " (المخصص: %@)",
    " · Abfall %@ V/A":
        " · هبوط %@ V/A",
    " · entlädt bis zur Grenze, falls darüber":
        " · كتخوا حتى للحد إلا كانت فوقو",
    " · ohne %@ Schlaf":
        " · بلا %@ ديال النعاس",
    " – gewollt %@":
        " – بالقصد %@",
    " ⚠︎ heiß":
        " ⚠︎ سخونة",
    "%@ (vermutet)":
        "%@ (غالبا)",
    "%@ T %@ h":
        "%@ يوم %@ h",
    "%@ W (Mittel 10 s)":
        "%@ W (المعدل ديال 10 ثواني)",
    "%@ bis %@ · gilt nur aufgeklappt":
        "%@ حتى %@ · غير والغطا محلول",
    "%@, bis du ausschaltest · gilt nur aufgeklappt":
        "%@، حتى تطفيه · غير والغطا محلول",
    "%@:  %@ W · %@ · %@":
        "%@:  %@ W · %@ · %@",
    ", voll":
        "، عامرة",
    "1 Stunde":
        "ساعة",
    "2 Stunden":
        "جوج سوايع",
    "30 Minuten":
        "30 دقيقة",
    "4 Stunden":
        "4 سوايع",
    "; offen halten ihn gerade %@ Wachhalter wach":
        "؛ والغطا محلول، برامج مخليينو فايق دابا (%@)",
    "; offen hält ihn gerade ein Wachhalter wach":
        "؛ والغطا محلول، برنامج واحد مخليه فايق دابا",
    "AN – Mac schläft auch zugeklappt nicht (nicht in die Tasche!)":
        "شاعل – الماك ما كينعسش حتى والغطا مسدود (ماشي فالصاك!)",
    "AN ⚠︎":
        "شاعل ⚠︎",
    "Abbrechen":
        "إلغاء",
    "Akku":
        "الباطري",
    "Akku (Bilanz):      %@  (+ lädt, − entlädt)":
        "الباطري (الحصيلة):  %@  (+ كتشارجي، − كتخوا)",
    "Akku auf kritischem Stand":
        "الباطري فمستوى خطير",
    "Akku heiß (%@ °C) – macOS bremst oder pausiert das Laden":
        "الباطري سخونة (%@ °C) – macOS كيبطّأ ولا كيوقف الشحن",
    "Akku laut Akkuchip (verzögert):  %@ W":
        "حسب شريحة الباطري (متأخر):  %@ W",
    "Akku laut Akkuchip: %@  (verzögert)":
        "شريحة الباطري:     %@  (متأخر)",
    "Akku meldet Defekt (PermanentFailureStatus %@) – Service":
        "الباطري كتبلّغ على عطب (PermanentFailureStatus %@) – سير للصيانة",
    "Akku ↑ lädt · ↓ entlädt · 0 ruht (Bilanz unter 3 W) – der Umriss zeigt den Ladestand":
        "الباطري ↑ كتشارجي · ↓ كتخوا · 0 مرتاحة (الحصيلة تحت 3 W) – الشكل كيبيّن شحال عامرة",
    "Akku:  %@":
        "الباطري:  %@",
    "Akkubetrieb":
        "خدّام بالباطري",
    "Akkuzustand laut macOS: %@":
        "حالة الباطري حسب macOS: %@",
    "Angebot:  %@":
        "العرض:  %@",
    "Aus der Quelle seit %@:  %@ Wh":
        "اللي تاخذ من المصدر من %@:  %@ Wh",
    "Aus – Ruhezustand nach den pmset-Zeiten":
        "طافي – كينعس حسب الأوقات ديال pmset",
    "Ausführliche Anleitung auf GitHub öffnen":
        "حل الدليل الكامل فـ GitHub",
    "Ausschalten":
        "طفي",
    "Ausschalten – normal schlafen":
        "طفي – ينعس عادي",
    "Automatisch":
        "أوتوماتيك",
    "Befehl in die Zwischenablage":
        "نسخ الأمر",
    "Bildschirm anlassen":
        "خلي الشاشة شاعلة",
    "Bildschirm aus (displaysleep):  am Netz %@ · auf Akku %@":
        "الشاشة كتطفا (displaysleep):  فالشارجور %@ · بالباطري %@",
    "CPU ohne GPU":
        "CPU بلا GPU",
    "CPU:  %@ W":
        "CPU:  %@ W",
    "Code %@ · %@":
        "الكود %@ · %@",
    "Deckel:  %@":
        "الغطا:  %@",
    "Direkt ausführen (macOS fragt nach dem Passwort)":
        "نفّذ مباشرة (macOS غادي يطلب كلمة السر)",
    "Eingang:  %@ · %@ · %@ W":
        "الداخل:  %@ · %@ · %@ W",
    "Einschalten – zugeklappt wach bleiben":
        "شعل – يبقى فايق والغطا مسدود",
    "Energiemodus:  %@ · Thermik %@":
        "وضع الطاقة:  %@ · وضع الحرارة %@",
    "Erklärung der Anzeige":
        "شرح الأرقام والرموز",
    "Fazit:  %@":
        "الخلاصة:  %@",
    "GPU (IOReport):     %@  (Mittel 3 s)":
        "GPU (IOReport):     %@  (معدل 3 ثواني)",
    "GPU, Mittel über 10 s":
        "GPU، المعدل ديال 10 ثواني",
    "GPU:  %@":
        "GPU:  %@",
    "Gebaut: %@":
        "تبنى: %@",
    "Gestartet:  %@ (seit %@)":
        "تشعل:  %@ (هادي %@)",
    "Hohe Leistung":
        "طاقة عالية",
    "IOPMAssertionCreateWithName ist fehlgeschlagen.":
        "IOPMAssertionCreateWithName ما خدماتش.",
    "Kabel (PDTR):       %@":
        "الكابل (PDTR):      %@",
    "Kapazität unter 80 % – Austausch empfohlen":
        "السعة تحت 80 % – مزيان تبدلها",
    "Kapazität:  %@ %% der Nennkapazität (%@/%@ mAh) · %@ Zyklen":
        "السعة:  %@ %% من السعة الأصلية (%@/%@ mAh) · الدورات: %@",
    "Ladebremse:  %@  (SlowChargingReason / TimeChargingThermallyLimited)":
        "تبطيء الشحن:  %@  (SlowChargingReason / TimeChargingThermallyLimited)",
    "Ladechip-Grund:  %@ = %@  (NotChargingReason / SMC CHNC)":
        "علاش ما كتشارجيش:  %@ = %@  (NotChargingReason / SMC CHNC)",
    "Ladegrenze":
        "حد الشحن",
    "Ladegrenze erreicht":
        "وصلات لحد الشحن",
    "Ladegrund-Protokoll öffnen":
        "حل سجل أسباب الشحن",
    "Laden wurde wegen Wärme gedrosselt (TimeChargingThermallyLimited %@)":
        "الشحن تبطّأ بسبب السخانة (TimeChargingThermallyLimited %@)",
    "Laderegel:  %@":
        "قاعدة الشحن:  %@",
    "Ladezustand protokollieren":
        "سجّل حالة الشحن",
    "Ladezustand protokollieren …":
        "سجّل حالة الشحن …",
    "Ladezustand protokollieren: schreibt nach ~/Library/Logs/stromstatus/charge-reasons.log":
        "سجّل حالة الشحن: كيكتب فـ ~/Library/Logs/stromstatus/charge-reasons.log",
    "Last:  %@ · Speicherdruck %@ · Swap %@ MB":
        "الحمولة:  %@ · ضغط الذاكرة %@ · Swap %@ MB",
    "Leiste (von links)":
        "الشريط (من اليسار)",
    "Leistung (2 s, geglättet)":
        "الطاقة (كل 2 ثواني، معدّلة)",
    "Leistung alle 2 s, leicht geglättet; darunter Diagnose zu Netzteil, Akku und System":
        "الطاقة كل 2 ثواني، معدّلة شوية؛ ومن تحتها التشخيص ديال الشارجور والباطري والسيستيم",
    "Leistung und Diagnose oben sind reine Anzeige; anklickbar sind die Einträge darunter":
        "الطاقة والتشخيص لفوق غير للعرض؛ اللي تقدر تكليكي عليه هوما اللي لتحت",
    "Leistungsaufnahme des Macs auf einen Blick: Netzteil, Akku, System, CPU und GPU in Watt, dazu Diagnose zu Netzteil, Ladezustand, Akku und Ruhezustand.":
        "استهلاك الطاقة ديال الماك ديالك بنظرة وحدة: الشارجور، الباطري، السيستيم، CPU و GPU بالواط، ومعاهم تشخيص ديال الشارجور، حالة الشحن، الباطري والنعاس.",
    "Letzter Panik-Bericht:  %@":
        "آخر تقرير ديال kernel panic:  %@",
    "Liest Werte über teils undokumentierte Apple-Schnittstellen (SMC, IOReport, powerd) – ohne Root-Rechte, ohne Netzwerk, ohne Abhängigkeiten.":
        "كيقرا القيم من واجهات ديال Apple، شي منها ما موثقاش (SMC، IOReport، powerd) – بلا صلاحيات root، بلا أنترنيت، بلا مكتبات خارجية.",
    "Mac bleibt auch zugeklappt an – nur auf dem Tisch, Akku/Wärme im Blick":
        "الماك كيبقى شاعل حتى والغطا مسدود – غير فوق الطبلة، وعينك على الباطري والسخانة",
    "Mac bleibt wach (Bildschirm darf ausgehen)":
        "الماك كيبقى فايق (الشاشة تقدر تطفا)",
    "Mac und Bildschirm bleiben wach":
        "الماك والشاشة كيبقاو فايقين",
    "Menü":
        "المينيو",
    "Netz %@":
        "شارجور %@",
    "Netzteil":
        "الشارجور",
    "Netzteil liefert / Nennleistung in W – z. B. 34/36 = Netzteil am Anschlag":
        "اللي كيعطي الشارجور / القوة ديالو بالواط – مثلا 34/36 = الشارجور واصل للحد ديالو",
    "Netzteil wird ausgehandelt":
        "كيتفاهم مع الشارجور",
    "Netzteil:  %@":
        "الشارجور:  %@",
    "Netzteilspannung lag in der letzten Minute unter 95 % des Vertrags (nur dann sichtbar)":
        "الفولطاج ديال الشارجور هبط تحت 95 % من العقد فالدقيقة اللخرة (كيبان غير ساعتها)",
    "Normal":
        "عادية",
    "Optimiertes Laden":
        "الشحن المحسّن",
    "Optimiertes Laden:  %@":
        "الشحن المحسّن:  %@",
    "Protokollieren":
        "سجّل",
    "Quelle: %@":
        "المصدر: %@",
    "Restlaufzeit:  ~%@ (macOS-Schätzung)":
        "الوقت اللي باقي:  ~%@ (تقدير ديال macOS)",
    "Ruhezustand bei Leerlauf (sleep):  am Netz %@ · auf Akku %@":
        "النعاس ملي يكون بلا خدمة (sleep):  فالشارجور %@ · بالباطري %@",
    "Schlaf":
        "النعاس",
    "Schlafsperre (pmset disablesleep):  %@":
        "منع النعاس (pmset disablesleep):  %@",
    "Seit %@:  min %@ · max %@ · max %@ W · Warnungen %@":
        "من %@:  min %@ · max %@ · max %@ W · تنبيهات %@",
    "Spannung:  %@ %%%@ · %@":
        "الفولطاج:  %@ %%%@ · %@",
    "Status prüfen":
        "شوف الحالة",
    "Stromsparen":
        "طاقة منخفضة",
    "Stromstatus beenden":
        "سد Stromstatus",
    "System":
        "السيستيم",
    "System (PSTR):      %@":
        "السيستيم (PSTR):    %@",
    "System gesamt (enthält CPU, GPU und USB-Geräte)":
        "السيستيم كامل (فيه CPU و GPU وأجهزة USB)",
    "System gesamt:  %@ W":
        "السيستيم كامل:  %@ W",
    "Temperatur:  %@":
        "الحرارة:  %@",
    "USB-Geräte, die der Mac mit Strom versorgt – sichtbar ab 3 W, z. B. wenn ein iPhone lädt":
        "أجهزة USB اللي كيعطيها الماك الضو – كتبان من 3 W، مثلا ملي كيتشارجا آيفون",
    "USB-Hub":
        "موزع USB",
    "Unbegrenzt":
        "بلا حد",
    "Vertrag:  %@ · %@ · max %@":
        "العقد:  %@ · %@ · max %@",
    "Voll in:  ~%@":
        "غادي تعمر فـ:  ~%@",
    "Wach bleiben ist an – der Mac schläft im Leerlauf nicht":
        "بقا فايق شاعل – الماك ما كينعسش ملي يكون بلا خدمة",
    "Wach bleiben ließ sich nicht einschalten":
        "ما قدرناش نشعلو بقا فايق",
    "Wach bleiben:  AN – noch %@":
        "بقا فايق:  شاعل – باقي %@",
    "Wach bleiben:  AN – unbegrenzt":
        "بقا فايق:  شاعل – بلا حد",
    "Wach bleiben:  aus":
        "بقا فايق:  طافي",
    "Wach bleiben: wie caffeinate, wirkt nur aufgeklappt · Zugeklappt wach bleiben: pmset disablesleep":
        "بقا فايق: بحال caffeinate، كيخدم غير والغطا محلول · فايق والغطا مسدود: pmset disablesleep",
    "Wachhalter im Leerlauf:  %@  (wirken nicht bei zugeklapptem Deckel)":
        "اللي مخليين الماك فايق:  %@  (ما كيخدموش والغطا مسدود)",
    "Wandlungsverlust:  %@ W · Telemetriefehler %@":
        "الضياع فالتحويل:  %@ W · أخطاء القياس %@",
    "Warnung ⚠︎":
        "تنبيه ⚠︎",
    "Was ist in Systemeinstellungen → Batterie eingestellt, oder was ist gerade besonders? (optional)":
        "شنو مدير فـ إعدادات النظام ← البطارية، ولا شنو كاين خاص دابا؟ (اختياري)",
    "Werte kopieren":
        "نسخ القيم",
    "Wärme %@":
        "السخانة %@",
    "Zugeklappt wach bleiben:  %@":
        "فايق والغطا مسدود:  %@",
    "Zuklappen = Ruhezustand":
        "سد الغطا = النعاس",
    "Zustand:  %@ · Ausfallstatus %@":
        "الحالة:  %@ · حالة العطب %@",
    "aus":
        "طافي",
    "aus – Zuklappen schickt den Mac schlafen":
        "طافي – ملي تسد الغطا الماك كينعس",
    "ausschalten (normal schlafen)":
        "طفي (ينعس عادي)",
    "bis %@ %%%@":
        "حتى %@ %%%@",
    "einschalten (zugeklappt wach)":
        "شعل (فايق والغطا مسدود)",
    "entlädt gewollt %@":
        "كتخوا بالقصد %@",
    "entlädt mit %@ W":
        "كتخوا ب %@ W",
    "erhöht":
        "طالع شوية",
    "greift gerade":
        "خدّام دابا",
    "greift nicht":
        "ما خدّامش",
    "hoch ⚠︎":
        "عالي ⚠︎",
    "keine":
        "والو",
    "keiner":
        "والو",
    "kritisch ⚠︎":
        "خطير ⚠︎",
    "langsam laden %@":
        "شحن بشوية %@",
    "lädt":
        "كتشارجي",
    "lädt bis %@ %%%@":
        "كتشارجي حتى %@ %%%@",
    "lädt gebremst (SlowChargingReason %@)":
        "كتشارجي بشوية (SlowChargingReason %@)",
    "lädt mit %@ W":
        "كتشارجي ب %@ W",
    "lädt nicht":
        "ما كتشارجيش",
    "nach %@ min":
        "من بعد %@ min",
    "nicht angeschlossen":
        "ماشي مربوط",
    "nicht lesbar":
        "ما كيتقراش",
    "nie":
        "أبدا",
    "normal":
        "عادي",
    "offen":
        "محلول",
    "pausiert – %@":
        "واقفة – %@",
    "pausiert – %@ %% erreicht%@":
        "واقفة – وصلات %@ %%%@",
    "pausiert – %@ (%@)":
        "واقفة – %@ (%@)",
    "pausiert – Optimiertes Laden (lädt später fertig)":
        "واقفة – الشحن المحسّن (غادي تكمّل من بعد)",
    "pmset fehlgeschlagen":
        "pmset ما خدمش",
    "ruht (Bilanz ±3 W)":
        "مرتاحة (الحصيلة ±3 W)",
    "unbekannt":
        "ما معروفش",
    "unbekannt %@":
        "ما معروفش %@",
    "unbekannter Ladechip-Grund %@ – Menü „Ladezustand protokollieren …“":
        "سبب ما معروفش من شريحة الشحن %@ – المينيو «سجّل حالة الشحن …»",
    "voll":
        "عامرة",
    "wird gemessen …":
        "كنقيسو …",
    "z. B. Ladegrenze 80 %, Optimiertes Laden an, 20-W-Netzteil":
        "مثلا حد الشحن 80 %، الشحن المحسّن شاعل، شارجور 20 W",
    "zu":
        "مسدود",
    "Über Stromstatus":
        "على Stromstatus",
    "↓6 ⏸  entlädt gewollt bis zur Ladegrenze – kein Netzteilproblem":
        "↓6 ⏸  كتخوا بالقصد حتى لحد الشحن – ماشي مشكل فالشارجور",
    "⏸  am Netzteil, aber bewusst nicht geladen (Ladegrenze, Optimiertes Laden, voll)":
        "⏸  مربوطة بالشارجور، ولكن ما كتشارجيش بالقصد (حد الشحن، الشحن المحسّن، عامرة)",
    "⚠︎  mit dem Akku stimmt etwas nicht – Grund im Menü unter „Akku“":
        "⚠︎  كاين شي مشكل فالباطري – السبب فالمينيو تحت «الباطري»",
    "⚠︎ Defekt gemeldet":
        "⚠︎ تبلّغ على عطب",
    "⚠︎ SMC nicht lesbar":
        "⚠︎ SMC ما كيتقراش",
    "⚠︎ außerhalb Toleranz":
        "⚠︎ برا الحدود",
    "✓ in Toleranz (±5 %)":
        "✓ فالحدود (±5 %)",
]
