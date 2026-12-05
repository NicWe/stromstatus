# Darija-Übersetzung – Glossar und Schreibregeln

Die Darija-Oberfläche (`strings-ary.swift`, `README.ary.md`, Wiki-Seite `Darija`) ist ein **Entwurf**: im Lektormodus
übersetzt, aber noch nicht von einer Muttersprachlerin oder einem Muttersprachler geprüft. Korrekturen sind sehr
willkommen (siehe [`CONTRIBUTING.md`](../CONTRIBUTING.md)). Wer etwas ändert, hält sich an dieses Glossar – oder ändert
das Glossar und alle betroffenen Stellen im selben Pull-Request.

## Wer Darija bekommt

Automatisch bei Systemsprache Arabisch mit Region Marokko (`ar-MA`); andere arabische Varianten bekommen Englisch,
nicht den marokkanischen Dialekt. Erzwingen: `STROMSTATUS_LANG=ary`.

## Schreibregeln

- **Arabische Schrift**, von rechts nach links. Menüs und Infozeilen werden gespiegelt; die Menüleiste (Zahlen und
  Symbole) bleibt links nach rechts.
- **Ziffern 0–9** (wie in Marokko üblich), **Dezimalkomma** (`12,5 W`), Datum `TT/MM HH:mm`.
- **Lateinisch bleiben:** Einheiten (W, V, A, Wh, mAh, MB, min, h), Fachnamen (CPU, GPU, SMC, USB-PD, pmset,
  caffeinate, macOS, Stromstatus) und Schlüsselnamen in Klammern (`NotChargingReason` …).
- **Zahlwort-Kongruenz vermeiden:** Nach 3–10 verlangt das Arabische den Plural, nach 11+ den Singular. Daher die
  Zahl hinter einen Doppelpunkt stellen („الدورات: 9“) oder eine Einheit verwenden („من بعد 2 min“).
- **Bezugswort beachten:** الباطري ist weiblich → كتشارجي، كتخوا، عامرة، واقفة، مرتاحة. Thermik und Speicherdruck
  stehen mit männlichem Bezugswort (وضع الحرارة، ضغط الذاكرة) → عادي، طالع شوية، عالي، خطير.
- **Apples eigene Begriffe**, wo der Text auf macOS-Einstellungen verweist (إعدادات النظام ← البطارية, الشحن المحسّن) –
  so findet man sie im arabischen System wieder. Pfeile in RTL-Text zeigen nach links (←).
- Lieber verständlich als dialektal-exotisch: gängige Fachwörter (الشحن، الشاشة، كلمة السر) statt seltener Formen.

## Glossar

| Deutsch | Darija | Anmerkung |
|---|---|---|
| Akku | الباطري | weiblich; in Apple-Begriffen البطارية |
| Netzteil | الشارجور | |
| lädt / lädt nicht | كتشارجي / ما كتشارجيش | auf den Akku bezogen |
| entlädt | كتخوا | |
| voll | عامرة | |
| pausiert | واقفة | |
| ruht | مرتاحة | |
| Ladegrenze | حد الشحن | |
| Optimiertes Laden | الشحن المحسّن | Apples Begriff |
| Laderegel | قاعدة الشحن | |
| Ladechip | شريحة الشحن / شريحة الباطري | nicht „شيپ“ |
| Warum lädt er nicht (Ladechip-Grund) | علاش ما كتشارجيش | |
| Vertrag (USB-PD) | العقد | |
| Angebot | العرض | |
| Eingang | الداخل | |
| Spannung | الفولطاج | |
| Toleranz: in / außerhalb | فالحدود / برا الحدود | |
| System | السيستيم | |
| Leistung | الطاقة | |
| Mittel (Durchschnitt) | المعدل | |
| geglättet | معدّلة | |
| Wach bleiben | بقا فايق | Funktionsname |
| schlafen / Ruhezustand | ينعس / النعاس | |
| Deckel offen / zu | الغطا محلول / مسدود | |
| an / aus | شاعل / طافي | |
| einschalten / ausschalten | شعل / طفي | |
| Bildschirm | الشاشة | |
| Wachhalter | اللي مخليين الماك فايق | |
| Temperatur / Wärme | الحرارة / السخانة | |
| heiß / warm | سخونة / دافية | auf den Akku bezogen |
| Energiemodus | وضع الطاقة | |
| Automatisch / Stromsparen / Hohe Leistung | أوتوماتيك / طاقة منخفضة / طاقة عالية | |
| Last | الحمولة | nicht „الضغط“ (Verwechslung mit Speicherdruck) |
| Speicherdruck | ضغط الذاكرة | |
| Protokoll | السجل | |
| protokollieren | سجّل | |
| öffnen | حل | |
| kopieren | نسخ | |
| beenden | سد | |
| Über … | على … | |
| keine / keiner | والو | |
| unbekannt | ما معروفش | |
| (vermutet) | (غالبا) | |
| nie | أبدا | |
| Defekt / Ausfallstatus | عطب / حالة العطب | |
| Kapazität / Zyklen | السعة / الدورات | |
| Restlaufzeit / voll in | الوقت اللي باقي / غادي تعمر فـ | |
| gewollt | بالقصد | |
