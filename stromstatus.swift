// Stromstatus – Leistungsaufnahme des Macs auf einen Blick in der Menüleiste, Diagnose im Klickmenü.
// Copyright 2026 Nico Wulff (NicWe) · Apache License 2.0 (siehe LICENSE und NOTICE)
//
//   Leiste (SF Symbols, als ein Template-Bild): bolt.fill Netzteil · battery.N Akku (↑ lädt / ↓ entlädt /
//   ⏸ Netz da, Laden angehalten / ⚠︎ Akku auffällig) · sum System gesamt · cpu CPU · cube GPU (Watt)
//   ⚠︎ vorn = Netzteilspannung in der letzten Minute unter 95 % des Vertrags (bei > 1 A) · Tasse = Wach bleiben an
//
// Quellen (nur lesend, ohne Root):
//   SMC  PDTR = Netzteil (DC In), PSTR = System gesamt, PHPC = CPU+GPU (M5 Pro); auf dem M4 bleibt PHPC bei 0 → PHPS
//   IOReport „Energy Model“ → GPU Energy · AppleSmartBattery / AppleSmartBatteryPack / AppleChargerData (IORegistry)
//   powerd-Laderegeln (/Library/Preferences/com.apple.powerd.charging.plist) · pmset -g custom · sysctl · ProcessInfo
//
// Sprache: Deutsch ist führend. Alle sichtbaren Texte laufen über L(…); Übersetzungen in strings-<code>.swift
// (en Englisch, ary marokkanisches Darija).
// Prüfen: ./stromstatus --i18n-check .   Bauen/Installieren: ./install.sh   (siehe README.md, AGENTS.md)

import AppKit
import IOKit
import IOKit.ps
import IOKit.pwr_mgt

// MARK: - Sprache

/// UI-Sprache: Deutsch (de), Englisch (en) oder marokkanisches Darija (ary, arabische Schrift, von rechts nach links).
/// Automatisch aus der bevorzugten Systemsprache: Deutsch → de; Arabisch mit Region Marokko (ar-MA) → ary – andere
/// arabische Varianten bekommen Englisch, nicht den marokkanischen Dialekt; alles andere → en.
/// Zum Testen überschreibbar: STROMSTATUS_LANG=de|en|ary.
enum Sprache { case de, en, ary }
let sprache: Sprache = {
    if let s = ProcessInfo.processInfo.environment["STROMSTATUS_LANG"]?.lowercased() {
        return s.hasPrefix("de") ? .de : (s.hasPrefix("ar") ? .ary : .en)
    }
    let l = Locale(identifier: Locale.preferredLanguages.first ?? "en")
    let region = l.region?.identifier ?? Locale.current.region?.identifier
    switch l.language.languageCode?.identifier {
    case "de": return .de
    case "ary": return .ary
    case "ar" where region == "MA": return .ary
    default: return .en
    }
}()
let deutsch = sprache == .de
/// Darija läuft von rechts nach links: Menüs und Infozeilen werden gespiegelt (die Leiste mit Zahlen bleibt).
let rtl = sprache == .ary

/// Text übersetzen: Schlüssel ist der deutsche Text. Fehlt eine Übersetzung, Ersatz Englisch, dann Deutsch (nie kaputt).
func L(_ de: String) -> String {
    switch sprache {
    case .de: return de
    case .en: return englisch[de] ?? de
    case .ary: return darija[de] ?? englisch[de] ?? de
    }
}
/// Mit Platzhaltern (%@, Werte vorher als Text formatieren; ein Prozentzeichen im Text als %% schreiben).
func L(_ de: String, _ werte: CVarArg...) -> String { String(format: L(de), arguments: werte) }

// MARK: - SMC (Struktur wie AppleSMC sie erwartet, 80 Byte)

typealias SMCBytes = (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                      UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                      UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8,
                      UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8)
struct SMCVers { var major: UInt8 = 0, minor: UInt8 = 0, build: UInt8 = 0, reserved: UInt8 = 0; var release: UInt16 = 0 }
struct SMCPLimit { var version: UInt16 = 0, length: UInt16 = 0; var cpu: UInt32 = 0, gpu: UInt32 = 0, mem: UInt32 = 0 }
struct SMCKeyInfo { var dataSize: UInt32 = 0, dataType: UInt32 = 0; var dataAttributes: UInt8 = 0 }
struct SMCParam {
    var key: UInt32 = 0
    var vers = SMCVers()
    var pLimit = SMCPLimit()
    var keyInfo = SMCKeyInfo()
    var padding: UInt16 = 0
    var result: UInt8 = 0, status: UInt8 = 0, data8: UInt8 = 0
    var data32: UInt32 = 0
    var bytes: SMCBytes = (0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0)
}

final class SMC {
    private var conn: io_connect_t = 0
    private var infoCache: [UInt32: SMCKeyInfo] = [:]
    init?() {
        guard MemoryLayout<SMCParam>.stride == 80 else { return nil }
        let svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
        guard svc != 0 else { return nil }
        defer { IOObjectRelease(svc) }
        guard IOServiceOpen(svc, mach_task_self_, 0, &conn) == kIOReturnSuccess else { return nil }
    }
    deinit { IOServiceClose(conn) }
    private static func code(_ s: String) -> UInt32 { s.utf8.reduce(0) { $0 << 8 | UInt32($1) } }
    private func call(_ p: inout SMCParam) -> SMCParam? {
        var out = SMCParam(); var size = MemoryLayout<SMCParam>.stride
        let r = IOConnectCallStructMethod(conn, 2, &p, MemoryLayout<SMCParam>.stride, &out, &size)
        return (r == kIOReturnSuccess && out.result == 0) ? out : nil
    }
    /// Liest einen Schlüssel vom Typ `flt ` (Float, little endian). nil, wenn es ihn nicht gibt.
    func watts(_ key: String) -> Double? {
        let k = SMC.code(key)
        if infoCache[k] == nil {
            var p = SMCParam(); p.key = k; p.data8 = 9
            guard let i = call(&p)?.keyInfo, i.dataType == SMC.code("flt "), i.dataSize == 4 else { return nil }
            infoCache[k] = i
        }
        var p = SMCParam(); p.key = k; p.keyInfo.dataSize = 4; p.data8 = 5
        guard let o = call(&p) else { return nil }
        let v = withUnsafeBytes(of: o.bytes) { $0.load(as: Float.self) }
        return v.isFinite ? Double(v) : nil
    }
    /// CPU + GPU: der M5 Pro liefert `PHPC`; auf dem M4 gibt es `PHPC` zwar, er bleibt aber bei ~0 –
    /// dort trägt `PHPS` denselben Wert. Ersatz nur, wenn `PHPC` < 0,1 W.
    func cpuGpu() -> (watts: Double?, key: String) {
        let c = watts("PHPC")
        if (c ?? 0) < 0.1, let s = watts("PHPS") { return (s, "PHPS") }
        return (c, "PHPC")
    }
    /// Ports mit Ausgangsmessung `D<n>JV`/`D<n>JI` – einmal ermittelt, damit fehlende Schlüssel nicht jeden Takt
    /// erneut abgefragt werden.
    lazy var ausgangsPorts: [Int] = (1...8).filter { watts("D\($0)JV") != nil && watts("D\($0)JI") != nil }
}

// MARK: - GPU-Energie (IOReport „Energy Model“, ohne Root)

/// GPU-Leistung aus dem Energiezähler „GPU Energy“ von IOReport (private Bibliothek libIOReport, per dlsym – so lesen
/// auch andere Monitoring-Tools ohne sudo). Der Zähler springt in Schüben (1-s-Werte schwanken stark), daher Mittel über
/// `fenster` s. Der SMC-Wert PHPC enthält die GPU mit → CPU = PHPC − GPU.
final class GPUEnergie {
    private typealias CopyCh = @convention(c) (CFString, CFString?, UInt64, UInt64, UInt64) -> Unmanaged<CFMutableDictionary>?
    private typealias Sub = @convention(c) (UnsafeRawPointer?, CFMutableDictionary,
                                            UnsafeMutablePointer<Unmanaged<CFMutableDictionary>?>, UInt64, CFTypeRef?) -> OpaquePointer?
    private typealias Samp = @convention(c) (OpaquePointer, CFMutableDictionary, CFTypeRef?) -> Unmanaged<CFDictionary>?
    private typealias Delta = @convention(c) (CFDictionary, CFDictionary, CFTypeRef?) -> Unmanaged<CFDictionary>?
    private typealias Str = @convention(c) (CFDictionary) -> Unmanaged<CFString>?
    private typealias IntV = @convention(c) (CFDictionary, Int32) -> Int64
    private let samp: Samp, delta: Delta, name: Str, unit: Str, val: IntV
    private let sub: OpaquePointer, kanaele: CFMutableDictionary
    private var vorher: CFDictionary?, vorherZeit = Date()
    private var verlauf: [(zeit: Date, sek: Double, joule: Double)] = []
    let fenster: Double

    init?(fenster: Double = 10) {
        self.fenster = fenster
        guard let h = dlopen("/usr/lib/libIOReport.dylib", RTLD_NOW) else { return nil }
        func f<T>(_ n: String, _ t: T.Type) -> T? { dlsym(h, n).map { unsafeBitCast($0, to: t) } }
        guard let copy = f("IOReportCopyChannelsInGroup", CopyCh.self), let subF = f("IOReportCreateSubscription", Sub.self),
              let samp = f("IOReportCreateSamples", Samp.self), let delta = f("IOReportCreateSamplesDelta", Delta.self),
              let name = f("IOReportChannelGetChannelName", Str.self), let unit = f("IOReportChannelGetUnitLabel", Str.self),
              let val = f("IOReportSimpleGetIntegerValue", IntV.self),
              let ch = copy("Energy Model" as CFString, nil, 0, 0, 0)?.takeRetainedValue() else { return nil }
        var subbed: Unmanaged<CFMutableDictionary>?
        guard let s = subF(nil, ch, &subbed, 0, nil), let k = subbed?.takeRetainedValue() else { return nil }
        (self.samp, self.delta, self.name, self.unit, self.val, self.sub, self.kanaele) = (samp, delta, name, unit, val, s, k)
        vorher = samp(s, k, nil)?.takeRetainedValue()
    }

    /// Neue Probe nehmen; liefert die mittlere GPU-Leistung in W über das Fenster (nil, solange zu wenig Daten).
    func watts() -> Double? {
        guard let neu = samp(sub, kanaele, nil)?.takeRetainedValue() else { return nil }
        let jetzt = Date()
        defer { vorher = neu; vorherZeit = jetzt }
        guard let alt = vorher, let d = delta(alt, neu, nil)?.takeRetainedValue() as NSDictionary?,
              let liste = d["IOReportChannels"] as? [NSDictionary] else { return nil }
        var joule = 0.0
        for c in liste where (name(c)?.takeUnretainedValue() as String?) == "GPU Energy" {
            let faktor: Double
            switch unit(c)?.takeUnretainedValue() as String? ?? "" {
            case "mJ": faktor = 1e-3
            case "uJ", "µJ": faktor = 1e-6
            case "nJ": faktor = 1e-9
            default: faktor = 1e-3
            }
            joule += Double(val(c, 0)) * faktor
        }
        verlauf.append((jetzt, jetzt.timeIntervalSince(vorherZeit), joule))
        verlauf.removeAll { jetzt.timeIntervalSince($0.zeit) > fenster }
        let sek = verlauf.reduce(0) { $0 + $1.sek }
        return sek >= 1.5 ? verlauf.reduce(0) { $0 + $1.joule } / sek : nil
    }
}

// MARK: - Akku und Netzteil (IOKit-Registry, ohne Root)

/// Zahl aus der Registry; negative Werte kommen dort als 2^64-Rest.
func i64(_ v: Any?) -> Int64? { (v as? NSNumber).map { Int64(bitPattern: $0.uint64Value) } }
func hex(_ v: Int64) -> String { "0x" + String(v, radix: 16) }

struct BatteryState {
    var watts: Double?                       // Akku-Elektronik: InstantAmperage × Voltage (träge)
    var percent: Int?
    var external = false
    var charging = false
    var adapterWatts: Int?
    var contractMV: Int64?, contractMA: Int64?    // ausgehandelter USB-PD-Vertrag
    var adapterName: String?
    var offer: [(mv: Int64, ma: Int64)] = []      // vom Netzteil angebotene Stufen
    var inMV: Int64?, inMA: Int64?, inMW: Int64?  // gemessen am Eingang
    var lossMW: Int64?, telemetryErrors: Int64?
    var packMV: Int64?, rawMax: Int64?, design: Int64?, cycles: Int64?
    var fully = false
    var notChargingReason: Int64?                 // ChargerData.NotChargingReason (= SMC CHNC), Bitmaske
    var optimized: Bool?                          // IOPS „Optimized Battery Charging Engaged“, falls gemeldet
    var tempC: Double?                            // Akkutemperatur (Temperature, 1/100 °C)
    var slowReason: Int64?                        // ChargerData.SlowChargingReason, 0 = keine Bremse
    var thermLimited: Int64?                      // ChargerData.TimeChargingThermallyLimited (> 0 = Wärme bremste)
    var pfStatus: Int64?                          // PermanentFailureStatus, 0 = kein Defekt
    var health: String?                           // IOPS BatteryHealth/BatteryHealthCondition, falls gemeldet
    var critical = false                          // AtCriticalLevel
    var inhibit: Int64?                           // ChargerData.ChargerInhibitReason (Bedeutung unbelegt, nur Rohwert)
    var minLeer: Int?, minVoll: Int?              // AvgTimeToEmpty/-Full in Minuten (65535 = unbekannt)
}

// MARK: - Ladegrenze / Optimiertes Laden (powerd)

/// Lade-Richtlinie von powerd (NSKeyedArchiver-Klasse `ChargeCtrlPolicy`). Beobachtet: Ladegrenze 80 % →
/// reason = manualChargeLimit, soclimit = 80, drain = true; Optimiertes Laden → reason = optimizedChargeLimit,
/// soclimit = 80, drain = true – macOS entlädt dann am Netzteil von 100 % gewollt auf 80 % (Kabel ≈ 0 W).
final class LadePolitik: NSObject, NSCoding {
    var grund = "", grenze: Int?, entladen = false
    func encode(with c: NSCoder) {}
    init?(coder c: NSCoder) {
        grund = (c.decodeObject(forKey: "reason") as? String) ?? ""
        grenze = c.containsValue(forKey: "soclimit") ? Int(c.decodeInt64(forKey: "soclimit")) : nil
        entladen = c.decodeBool(forKey: "drain")
    }
    var name: String {
        switch grund {
        case "manualChargeLimit": return L("Ladegrenze")
        case "optimizedChargeLimit": return L("Optimiertes Laden")
        case "optimizedBatteryCharging": return L("Optimiertes Laden")   // seit macOS 27.2.1 auch so benannt
        default: return grund.isEmpty ? L("unbekannt") : grund
        }
    }
}

/// Aktive Lade-Richtlinien aus /Library/Preferences/com.apple.powerd.charging.plist (ohne Root lesbar).
/// Nur gültig, wenn die Datei zur laufenden Boot-Sitzung gehört.
func ladePolitiken() -> [LadePolitik] {
    guard let d = NSDictionary(contentsOfFile: "/Library/Preferences/com.apple.powerd.charging.plist"),
          let data = d["policies"] as? Data,
          let u = try? NSKeyedUnarchiver(forReadingFrom: data) else { return [] }
    if let sitzung = d["bootSessionUUID"] as? String, let aktuell = sysctlString("kern.bootsessionuuid"),
       sitzung != aktuell { return [] }
    u.requiresSecureCoding = false
    u.setClass(LadePolitik.self, forClassName: "ChargeCtrlPolicy")
    defer { u.finishDecoding() }
    return (u.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? [Any])?.compactMap { $0 as? LadePolitik } ?? []
}

/// Ladezustand in Worten; `pausiert` = Netzteil da, aber bewusst nicht geladen; `entlaedt` = Netzteil da, aber
/// powerd entlädt gewollt bis zur Grenze (Regel mit `drain`), `ziel` dann z. B. „bis 80 % (Optimiertes Laden)“.
func ladeZustand(_ b: BatteryState, _ pol: [LadePolitik])
    -> (text: String, pausiert: Bool, entlaedt: Bool, ziel: String) {
    guard b.external else { return (L("Akkubetrieb"), false, false, "") }
    let regel = pol.filter { $0.grenze != nil }.min { ($0.grenze ?? 0) < ($1.grenze ?? 0) }
    let wer = regel.map { " (\($0.name))" } ?? ""
    if b.charging {
        return (regel?.grenze.map { L("lädt bis %@ %%%@", "\($0)", wer) } ?? L("lädt"), false, false, "")
    }
    let pct = b.percent ?? 0
    if let r = regel, let g = r.grenze, r.entladen, pct > g {
        let ziel = L("bis %@ %%%@", "\(g)", wer)
        return (L("entlädt gewollt %@", ziel), true, true, ziel)
    }
    if b.fully || pct >= 100 { return (L("voll"), true, false, "") }
    if let g = regel?.grenze, pct >= g - 1 { return (L("pausiert – %@ %% erreicht%@", "\(g)", wer), true, false, "") }
    if b.optimized == true { return (L("pausiert – Optimiertes Laden (lädt später fertig)"), true, false, "") }
    if let p = pol.first { return (L("pausiert – %@", p.name), true, false, "") }
    if let r = b.notChargingReason, r != 0 { return (L("pausiert – %@ (%@)", ladeGrundText(r), hex(r)), true, false, "") }
    return (L("lädt nicht"), true, false, "")
}

/// NotChargingReason (= SMC CHNC): Bitmaske, warum am Netzteil nicht geladen wird. Maßgeblich ist die Bit-Tabelle in
/// docs/charge-reason-codes.md – diese Liste spiegelt sie. `sicher = false` → Vermutung, Anzeige mit „(vermutet)“.
/// Mehrbit-Masken gelten nur, wenn alle Bits gesetzt sind.
let ladeGrundBits: [(maske: Int64, name: String, sicher: Bool)] = [
    (0x1000000, "Ladegrenze erreicht", true),   // Ladegrenze manuell oder Optimiertes Laden
    (0x80, "Akkubetrieb", true),                // kein Netzteil
    (0x400001, "voll", false),                  // nur bei 100 % gesehen, verschwindet unter 100 %
    (0x2000, "Netzteil wird ausgehandelt", false),  // nur kurz nach dem Anstecken (M5 Pro, M4; unabhängig von der Netzteilleistung)
]

func ladeGrundText(_ r: Int64) -> String {
    var rest = r, teile: [String] = []
    for e in ladeGrundBits where r & e.maske == e.maske {
        teile.append(e.sicher ? L(e.name) : L("%@ (vermutet)", L(e.name))); rest &= ~e.maske
    }
    if rest != 0 { teile.append(L("unbekannt %@", hex(rest))) }
    return teile.isEmpty ? "–" : teile.joined(separator: " + ")
}

/// Alle Eigenschaften des ersten IORegistry-Dienstes einer Klasse (leer, wenn es ihn nicht gibt).
func ioEigenschaften(_ klasse: String) -> [String: Any] {
    let svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(klasse))
    guard svc != 0 else { return [:] }
    defer { IOObjectRelease(svc) }
    return ioEigenschaften(svc)
}

func readBattery() -> BatteryState {
    var s = BatteryState()
    let d = ioEigenschaften("AppleSmartBattery")
    guard !d.isEmpty else { return s }

    if let ma = i64(d["InstantAmperage"]) ?? i64(d["Amperage"]), let mv = i64(d["Voltage"]) {
        s.watts = Double(ma) * Double(mv) / 1_000_000   // > 0 lädt, < 0 entlädt
    }
    s.percent = i64(d["CurrentCapacity"]).map(Int.init)
    s.external = (i64(d["ExternalConnected"]) ?? 0) != 0
    s.charging = (i64(d["IsCharging"]) ?? 0) != 0
    s.fully = (i64(d["FullyCharged"]) ?? 0) != 0
    let cd = d["ChargerData"] as? [String: Any] ?? [:]
    s.notChargingReason = i64(cd["NotChargingReason"])
    s.slowReason = i64(cd["SlowChargingReason"]); s.thermLimited = i64(cd["TimeChargingThermallyLimited"])
    s.critical = (i64(d["AtCriticalLevel"]) ?? 0) != 0
    // ChargerInhibitReason: am AppleSmartBattery teils nur gekürzte ChargerData; vollständig im Objekt AppleChargerData
    let cdVoll = ioEigenschaften("AppleChargerData")["ChargerData"] as? [String: Any] ?? [:]
    s.inhibit = i64(cd["ChargerInhibitReason"]) ?? i64(cdVoll["ChargerInhibitReason"])
    let zeit = { (v: Int64?) -> Int? in v.flatMap { $0 > 0 && $0 < 65535 ? Int($0) : nil } }
    s.minLeer = zeit(i64(d["AvgTimeToEmpty"])); s.minVoll = zeit(i64(d["AvgTimeToFull"]))
    s.packMV = i64(d["Voltage"])
    let bd = d["BatteryData"] as? [String: Any] ?? [:]      // Kapazitäten liegen auf neueren Macs dort
    s.rawMax = i64(d["AppleRawMaxCapacity"]) ?? i64(bd["AppleRawMaxCapacity"])
    s.design = i64(d["DesignCapacity"]) ?? i64(bd["DesignCapacity"])
    s.cycles = i64(d["CycleCount"]) ?? i64(bd["CycleCount"])
    // Temperatur/Ausfallstatus: ältere Macs direkt am AppleSmartBattery, der M5 Pro nur im Kind AppleSmartBatteryPack
    let pack = ioEigenschaften("AppleSmartBatteryPack")["BatteryData"] as? [String: Any] ?? [:]
    s.tempC = (i64(d["Temperature"]) ?? i64(bd["Temperature"]) ?? i64(pack["Temperature"])).map { Double($0) / 100 }
    s.pfStatus = i64(d["PermanentFailureStatus"]) ?? i64(bd["PermanentFailureStatus"]) ?? i64(pack["PermanentFailureStatus"])
    if let a = d["AdapterDetails"] as? [String: Any] {
        s.contractMV = i64(a["AdapterVoltage"])
        s.contractMA = i64(a["Current"])
        s.adapterName = a["Description"] as? String ?? a["Name"] as? String
        if let menu = a["UsbHvcMenu"] as? [[String: Any]] {
            s.offer = menu.compactMap { e in i64(e["MaxVoltage"]).flatMap { mv in i64(e["MaxCurrent"]).map { (mv, $0) } } }
        }
    }
    if let t = d["PowerTelemetryData"] as? [String: Any] {
        s.inMV = i64(t["SystemVoltageIn"]); s.inMA = i64(t["SystemCurrentIn"]); s.inMW = i64(t["SystemPowerIn"])
        s.lossMW = i64(t["AdapterEfficiencyLoss"]); s.telemetryErrors = i64(t["PowerTelemetryErrorCount"])
    }
    if let a = IOPSCopyExternalPowerAdapterDetails()?.takeRetainedValue() as? [String: Any] {
        s.adapterWatts = a[kIOPSPowerAdapterWattsKey] as? Int
    }
    // Optimiertes Laden: IOPS meldet den Schlüssel nur, wenn macOS ihn setzt (bisher nie live beobachtet)
    let info = IOPSCopyPowerSourcesInfo().takeRetainedValue()
    for q in IOPSCopyPowerSourcesList(info).takeRetainedValue() as Array {
        guard let e = IOPSGetPowerSourceDescription(info, q)?.takeUnretainedValue() as? [String: Any] else { continue }
        if let v = e.first(where: { $0.key.contains("Optimized") })?.value { s.optimized = i64(v).map { $0 != 0 } }
        s.health = (e["BatteryHealthCondition"] as? String) ?? (e["BatteryHealth"] as? String)
    }
    return s
}

// MARK: - USB-Geräte, die der Mac versorgt (SMC + IORegistry-Ebene „IOPort“, ohne Root)

/// Ein USB-C-Anschluss, an dem der Mac Strom abgibt. SMC `D<n>JV`/`D<n>JI` = Ausgangsspannung/-strom von Port n;
/// n ist die `PortNumber` des Knotens `Port-USB-C@n` (auf dem M5 Pro geprüft: Port 2 = iPhone, Port 3 = Dock).
/// `PSTR` (System gesamt) enthält diese Leistung bereits.
struct UsbPort {
    var nummer: Int
    var volt: Double, ampere: Double, watt: Double
    var name: String?                  // SOPMfgString (USB-PD) oder Produktname des angesteckten USB-Geräts
    var zugeteiltMA: Int64?            // UsbPowerSinkAllocation: Strom, den macOS dem Gerät zugesagt hat
}

/// Eigenschaften eines IORegistry-Eintrags.
func ioEigenschaften(_ e: io_registry_entry_t) -> [String: Any] {
    var props: Unmanaged<CFMutableDictionary>?
    guard IORegistryEntryCreateCFProperties(e, &props, kCFAllocatorDefault, 0) == kIOReturnSuccess else { return [:] }
    return props?.takeRetainedValue() as? [String: Any] ?? [:]
}

/// Ruft `f` für jedes Kind eines Eintrags in der Ebene `ebene` auf (das Kind wird danach freigegeben).
func ioKinder(_ e: io_registry_entry_t, _ ebene: String, _ f: (io_registry_entry_t) -> Void) {
    var it: io_iterator_t = 0
    guard IORegistryEntryGetChildIterator(e, ebene, &it) == KERN_SUCCESS else { return }
    defer { IOObjectRelease(it) }
    while case let k = IOIteratorNext(it), k != 0 { f(k); IOObjectRelease(k) }
}

/// Gerätename, zugeteilter Strom und „lädt den Mac“ je USB-C-Port aus der Ebene IOPort:
/// Port-USB-C@n → Transport (USB2/USB3) → IOUSBHostDevice, sowie Port → Power In → Stromquelle.
func usbPortInfos() -> [Int: (name: String?, zugeteiltMA: Int64?, eingang: Bool)] {
    var out: [Int: (name: String?, zugeteiltMA: Int64?, eingang: Bool)] = [:]
    let wurzel = IORegistryGetRootEntry(kIOMainPortDefault)
    defer { IOObjectRelease(wurzel) }
    ioKinder(wurzel, "IOPort") { port in
        let p = ioEigenschaften(port)
        guard (p["PortDescription"] as? String)?.hasPrefix("Port-USB-C") == true,
              let n = (p["PortNumber"] as? NSNumber)?.intValue else { return }
        var geraete: [String] = [], zugeteilt: Int64?, eingang = false
        ioKinder(port, "IOPort") { k in
            if IOObjectConformsTo(k, "IOPortFeaturePowerIn") != 0 {
                ioKinder(k, "IOPort") { q in if IOObjectConformsTo(q, "IOPortFeaturePowerSource") != 0 { eingang = true } }
            }
            ioKinder(k, "IOPort") { g in
                guard IOObjectConformsTo(g, "IOUSBHostDevice") != 0 else { return }
                let d = ioEigenschaften(g)
                if let name = d["USB Product Name"] as? String, !geraete.contains(name) { geraete.append(name) }
                if let a = i64(d["UsbPowerSinkAllocation"]), a > 0 { zugeteilt = (zugeteilt ?? 0) + a }
            }
        }
        // Hubs (Docks) nennen sich nur „USB… Hub“ – dann ein Name statt zweier Hub-Bezeichnungen
        let ohneHub = geraete.filter { !$0.localizedCaseInsensitiveContains("hub") }
        let sop = (p["SOPMfgString"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let name = sop ?? (ohneHub.isEmpty ? (geraete.isEmpty ? nil : L("USB-Hub")) : ohneHub.joined(separator: ", "))
        out[n] = (name, zugeteilt, eingang)
    }
    return out
}

/// USB-C-Ports, an denen der Mac gerade Strom abgibt (ab 0,05 W). Ein Port, über den der Mac selbst geladen wird
/// (Stromquelle unter „Power In“ oder mehr als 6 V – die Ports geben nur 5 V ab), zählt nicht.
func usbPorts(_ smc: SMC?) -> [UsbPort] {
    guard let smc, !smc.ausgangsPorts.isEmpty else { return [] }
    let infos = usbPortInfos()
    return smc.ausgangsPorts.compactMap { n in
        guard let v = smc.watts("D\(n)JV"), let i = smc.watts("D\(n)JI"), v <= 6, infos[n]?.eingang != true else { return nil }
        let w = v * max(0, i)
        return w >= 0.05 ? UsbPort(nummer: n, volt: v, ampere: max(0, i), watt: w, name: infos[n]?.name ?? nil,
                                   zugeteiltMA: infos[n]?.zugeteiltMA ?? nil) : nil
    }
}

/// Menüzeile zu einem Port, z. B. „USB-C 2 · iPhone:  10,9 W · 5,20 V · 2,10 A (zugeteilt 2,40 A)“.
func usbZeile(_ p: UsbPort) -> String {
    let titel = "USB-C \(p.nummer)" + (p.name.map { " · \($0)" } ?? "")
    return mitSym(Sym.usb, L("%@:  %@ W · %@ · %@", titel, num(p.watt, 1), num(p.volt, 2) + " V", num(p.ampere, 2) + " A")
                  + (p.zugeteiltMA.map { L(" (zugeteilt %@)", amp($0)) } ?? ""))
}

// MARK: - System (sysctl, ProcessInfo, DiagnosticReports)

func sysctlInt(_ name: String) -> Int? {
    var v: Int32 = 0; var size = MemoryLayout<Int32>.size
    return sysctlbyname(name, &v, &size, nil, 0) == 0 ? Int(v) : nil
}
func sysctlString(_ name: String) -> String? {
    var size = 0
    guard sysctlbyname(name, nil, &size, nil, 0) == 0, size > 0 else { return nil }
    var buf = [CChar](repeating: 0, count: size)
    return sysctlbyname(name, &buf, &size, nil, 0) == 0 ? String(cString: buf) : nil
}
func bootTime() -> Date? {
    var tv = timeval(); var size = MemoryLayout<timeval>.size
    guard sysctlbyname("kern.boottime", &tv, &size, nil, 0) == 0 else { return nil }
    return Date(timeIntervalSince1970: TimeInterval(tv.tv_sec))
}
func swapUsedMB() -> Double? {
    var u = xsw_usage(); var size = MemoryLayout<xsw_usage>.size
    guard sysctlbyname("vm.swapusage", &u, &size, nil, 0) == 0 else { return nil }
    return Double(u.xsu_used) / 1_048_576
}
/// Jüngster Kernel-Panik-Bericht (Datei *.panic, lesbar ohne Root).
func lastPanic() -> Date? {
    let dir = URL(fileURLWithPath: "/Library/Logs/DiagnosticReports")
    let files = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.contentModificationDateKey],
                                                              options: [.skipsHiddenFiles])) ?? []
    return files.filter { $0.pathExtension == "panic" }
        .compactMap { try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate }
        .max()
}

// MARK: - Schlaf bei zugeklapptem Deckel (pmset disablesleep), ohne Root lesbar

/// `sudo pmset -a disablesleep 1` → SleepDisabled = 1: der Mac schläft auch zugeklappt nicht.
/// Quelle wie bei `pmset -g`: IOPMCopySystemPowerSettings (in IOKit exportiert, aber ohne Swift-Deklaration →
/// per dlsym); ersatzweise die Eigenschaft SleepDisabled am IOPMrootDomain.
func schlafGesperrt() -> Bool? {
    typealias Kopie = @convention(c) () -> Unmanaged<CFDictionary>?
    if let h = dlopen("/System/Library/Frameworks/IOKit.framework/IOKit", RTLD_NOW),
       let f = dlsym(h, "IOPMCopySystemPowerSettings"),
       let d = unsafeBitCast(f, to: Kopie.self)()?.takeRetainedValue() as? [String: Any],
       let v = i64(d["SleepDisabled"]) {
        return v != 0
    }
    return (ioEigenschaften("IOPMrootDomain")["SleepDisabled"] as? NSNumber)?.boolValue
}
/// Deckel zu? (AppleClamshellState am IOPMrootDomain)
func deckelZu() -> Bool? { (ioEigenschaften("IOPMrootDomain")["AppleClamshellState"] as? NSNumber)?.boolValue }

/// Prozesse, die gerade den Ruhezustand verhindern (Zusicherungen wie bei `pmset -g assertions`), mit Anzahl.
func wachhalter() -> [String] {
    var out: Unmanaged<CFDictionary>?
    guard IOPMCopyAssertionsByProcess(&out) == kIOReturnSuccess,
          let d = out?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else { return [] }
    let typen: Set<String> = ["PreventUserIdleSystemSleep", "PreventSystemSleep", "NoIdleSleepAssertion"]
    var zahl: [String: Int] = [:]
    for (pid, liste) in d {
        let n = liste.filter { typen.contains($0["AssertType"] as? String ?? "") && (i64($0["AssertLevel"]) ?? 255) > 0 }.count
        guard n > 0 else { continue }
        zahl[prozessName(pid.int32Value), default: 0] += n
    }
    return zahl.sorted { $0.key < $1.key }.map { $0.value > 1 ? "\($0.key) ×\($0.value)" : $0.key }
}
/// Kurzname eines Prozesses über sysctl (klappt anders als proc_name auch für Root-Prozesse wie powerd).
func prozessName(_ pid: pid_t) -> String {
    var info = kinfo_proc(); var size = MemoryLayout<kinfo_proc>.stride
    var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, pid]
    guard sysctl(&mib, 4, &info, &size, nil, 0) == 0, size > 0 else { return "pid \(pid)" }
    return withUnsafeBytes(of: info.kp_proc.p_comm) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
}
let schlafBefehle: [(titel: String, befehl: String)] = [
    (L("einschalten (zugeklappt wach)"), "sudo pmset -a disablesleep 1"),
    (L("ausschalten (normal schlafen)"), "sudo pmset -a disablesleep 0"),
    (L("Status prüfen"), "pmset -g custom; pmset -g | grep SleepDisabled"),
]

/// `pmset -g custom` ausführen (ohne Root) und lesen: "netz.sleep" → "0", "akku.displaysleep" → "2" usw.
func pmsetWerte() -> [String: String] {
    let p = Process(), pipe = Pipe()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset"); p.arguments = ["-g", "custom"]
    p.standardOutput = pipe; p.standardError = FileHandle.nullDevice
    guard (try? p.run()) != nil else { return [:] }
    let data = pipe.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit()
    var w: [String: String] = [:], quelle = ""
    for zeile in String(decoding: data, as: UTF8.self).split(separator: "\n") {
        if !zeile.hasPrefix(" ") { quelle = zeile.hasPrefix("AC") ? "netz." : (zeile.hasPrefix("Battery") ? "akku." : ""); continue }
        let teile = zeile.trimmingCharacters(in: .whitespaces).split(maxSplits: 1, whereSeparator: { $0 == " " || $0 == "\t" })
        if teile.count == 2 { w[quelle + String(teile[0])] = teile[1].trimmingCharacters(in: .whitespaces) }
    }
    return w
}
/// Minutenwert aus pmset lesbar machen: "0 (…)" → „nie“, "15" → „nach 15 min“.
func minuten(_ v: String?) -> String {
    guard let v, let n = Int(v.prefix { $0.isNumber }) else { return "–" }
    return n == 0 ? L("nie") : L("nach %@ min", "\(n)")
}

/// Zustandszeilen für das Untermenü (und `--print`), gedeutet aus pmset-Einstellungen und Zusicherungen.
func schlafZeilen(_ pm: [String: String] = pmsetWerte()) -> [String] {
    let gesperrt = schlafGesperrt()
    let sperre: String
    switch gesperrt {
    case true?:  sperre = L("AN – Mac schläft auch zugeklappt nicht (nicht in die Tasche!)")
    case false?: sperre = L("aus – Zuklappen schickt den Mac schlafen")
    case nil:    sperre = L("unbekannt")
    }
    let w = wachhalter()
    let offen = w.isEmpty ? "" : (w.count == 1 ? L("; offen hält ihn gerade ein Wachhalter wach")
                                               : L("; offen halten ihn gerade %@ Wachhalter wach", "\(w.count)"))
    return [
        L("Schlafsperre (pmset disablesleep):  %@", sperre),
        L("Deckel:  %@", deckelZu().map { $0 ? L("zu") : L("offen") } ?? "–"),
        L("Ruhezustand bei Leerlauf (sleep):  am Netz %@ · auf Akku %@", minuten(pm["netz.sleep"]), minuten(pm["akku.sleep"])),
        L("Bildschirm aus (displaysleep):  am Netz %@ · auf Akku %@", minuten(pm["netz.displaysleep"]), minuten(pm["akku.displaysleep"])),
        L("Wachhalter im Leerlauf:  %@  (wirken nicht bei zugeklapptem Deckel)", w.isEmpty ? L("keine") : w.joined(separator: ", ")),
        L("Fazit:  %@", gesperrt == true ? L("Mac bleibt auch zugeklappt an – nur auf dem Tisch, Akku/Wärme im Blick")
                                         : L("Zuklappen = Ruhezustand") + offen),
    ]
}

// MARK: - Formatierung (Dezimaltrennzeichen und Datum folgen der UI-Sprache)

func num(_ v: Double?, _ digits: Int = 0) -> String {
    guard let v else { return "–" }
    let s = String(format: "%.\(digits)f", v)
    return sprache == .en ? s : s.replacingOccurrences(of: ".", with: ",")   // Marokko: Komma wie Deutsch
}
func volt(_ mv: Int64?) -> String { num(mv.map { Double($0) / 1000 }, 2) + " V" }
func amp(_ ma: Int64?) -> String { num(ma.map { Double($0) / 1000 }, 2) + " A" }
let datum: DateFormatter = {
    // Darija: Ziffern 0–9 wie in Marokko üblich (en_US_POSIX erzwingt sie), Tag/Monat numerisch
    let f = DateFormatter(); f.locale = Locale(identifier: deutsch ? "de_DE" : "en_US_POSIX")
    f.dateFormat = [Sprache.de: "dd.MM. HH:mm", .en: "MMM d, HH:mm", .ary: "dd/MM HH:mm"][sprache]; return f
}()
let uhrzeit: DateFormatter = { let f = DateFormatter(); f.dateFormat = "HH:mm"; return f }()
/// Minuten kompakt: 388 → „6 h 28 min“.
func hm(_ m: Int) -> String { m >= 60 ? "\(m / 60) h \(m % 60) min" : "\(m) min" }
func dauer(seit d: Date) -> String {
    let m = Int(Date().timeIntervalSince(d) / 60)
    return m >= 1440 ? L("%@ T %@ h", "\(m / 1440)", "\(m % 1440 / 60)") : hm(m)
}

/// Ist die Eingangsspannung außerhalb der USB-PD-Toleranz (< 95 % des Vertrags bei > 1 A)?
func spannungZuNiedrig(_ b: BatteryState) -> Bool {
    guard b.external, let v = b.inMV, let soll = b.contractMV, soll > 0, (b.inMA ?? 0) > 1000 else { return false }
    return v * 100 < soll * 95
}

/// Akku-Auffälligkeiten, die ein ⚠︎ an der Akku-Anzeige in der Leiste auslösen (leer = alles in Ordnung).
func akkuWarnungen(_ b: BatteryState) -> [String] {
    var w: [String] = []
    if let p = b.pfStatus, p != 0 { w.append(L("Akku meldet Defekt (PermanentFailureStatus %@) – Service", hex(p))) }
    if let h = b.health, !["Good", "Normal", ""].contains(h) { w.append(L("Akkuzustand laut macOS: %@", h)) }
    if let r = b.rawMax, let d = b.design, d > 0, r * 100 < d * 80 { w.append(L("Kapazität unter 80 % – Austausch empfohlen")) }
    if let t = b.tempC, t >= 40 { w.append(L("Akku heiß (%@ °C) – macOS bremst oder pausiert das Laden", num(t, 1))) }
    if b.external, b.charging, let r = b.slowReason, r != 0 { w.append(L("lädt gebremst (SlowChargingReason %@)", hex(r))) }
    if b.external, let t = b.thermLimited, t > 0 {
        w.append(L("Laden wurde wegen Wärme gedrosselt (TimeChargingThermallyLimited %@)", "\(t)"))
    }
    if b.external, !b.charging, let r = b.notChargingReason, ladeGrundUnbekannt(r) {
        w.append(L("unbekannter Ladechip-Grund %@ – Menü „Ladezustand protokollieren …“", hex(r)))
    }
    if b.critical { w.append(L("Akku auf kritischem Stand")) }
    return w
}
/// Enthält der Code Bits, die ladeGrundBits nicht kennt?
func ladeGrundUnbekannt(_ r: Int64) -> Bool {
    ladeGrundBits.reduce(r) { rest, e in r & e.maske == e.maske ? rest & ~e.maske : rest } != 0
}

/// Energiemodus aus `pmset -g custom` (powermode der aktuellen Stromquelle): 0 Automatisch, 1 Stromsparen, 2 Hohe Leistung.
func energieModus(_ pm: [String: String], extern: Bool) -> String {
    let lpm = ProcessInfo.processInfo.isLowPowerModeEnabled
    switch pm[(extern ? "netz." : "akku.") + "powermode"].flatMap({ Int($0.prefix { $0.isNumber }) }) {
    case 0?: return lpm ? L("Stromsparen") : L("Automatisch")
    case 1?: return L("Stromsparen")
    case 2?: return L("Hohe Leistung")
    case let n?: return "powermode \(n)"
    case nil: return lpm ? L("Stromsparen") : L("normal")
    }
}

/// Diagnosezeilen für Netzteil, Akku und System (Klickmenü und `--print`). "" = Trenner, "#…" = Überschrift.
func diagnose(_ b: BatteryState, sitzung: String? = nil, quelle: String? = nil, pm: [String: String] = [:],
              entlaedt: Bool = false) -> [String] {
    var z: [String] = ["#" + L("Netzteil")]
    if b.external {
        let w = b.adapterWatts.map { "\($0) W" } ?? "–"
        z.append(L("Vertrag:  %@ · %@ · max %@", w, volt(b.contractMV), amp(b.contractMA)) + (b.adapterName.map { "  (\($0))" } ?? ""))
        if !b.offer.isEmpty {
            z.append(L("Angebot:  %@", b.offer.map { "\(num(Double($0.mv) / 1000)) V/\(num(Double($0.ma) / 1000, 2)) A" }
                .joined(separator: " · ")))
        }
        if let v = b.inMV, let i = b.inMA {
            let last = b.adapterWatts.flatMap { aw in b.inMW.map { L(" (%@ %% des Vertrags)", "\(Int(Double($0) / 10 / Double(max(aw, 1))))") } } ?? ""
            z.append(L("Eingang:  %@ · %@ · %@ W", volt(v), amp(i), num(b.inMW.map { Double($0) / 1000 }, 1)) + last)
            if let soll = b.contractMV, soll > 0 {
                let abw = Double(v - soll) / Double(soll) * 100
                // Abfall je Ampere: gesund ≈ 0,1–0,17 V/A; ein defektes Netzteil zeigte ≈ 1,4 V/A
                let abfall = i > 300 && v < soll ? L(" · Abfall %@ V/A", num(Double(soll - v) / Double(i), 2)) : ""
                let urteil = spannungZuNiedrig(b) ? L("⚠︎ außerhalb Toleranz") : L("✓ in Toleranz (±5 %)")
                z.append(L("Spannung:  %@ %%%@ · %@", (abw >= 0 ? "+" : "") + num(abw, 1), abfall, urteil))
            }
        }
        if let sitzung { z.append(sitzung) }
        if let quelle { z.append(quelle) }
        if let l = b.lossMW {
            z.append(L("Wandlungsverlust:  %@ W · Telemetriefehler %@", num(Double(l) / 1000, 1), "\(b.telemetryErrors ?? 0)"))
        }
    } else {
        z.append(L("nicht angeschlossen"))
    }

    z += ["", "#" + L("Akku")]
    let pol = ladePolitiken()
    z.append("\(b.percent.map { "\($0) %" } ?? "–") · \(ladeZustand(b, pol).text) · \(volt(b.packMV))")
    for p in pol {
        z.append(L("Laderegel:  %@", p.name) + (p.grenze.map { " · \($0) %" } ?? "")
                 + (p.entladen ? L(" · entlädt bis zur Grenze, falls darüber") : ""))
    }
    if let o = b.optimized { z.append(L("Optimiertes Laden:  %@", o ? L("greift gerade") : L("greift nicht"))) }
    if b.external, !b.charging, let r = b.notChargingReason, r != 0 {
        z.append(L("Ladechip-Grund:  %@ = %@  (NotChargingReason / SMC CHNC)", hex(r), ladeGrundText(r)))
    }
    if entlaedt || !b.external, let m = b.minLeer { z.append(L("Restlaufzeit:  ~%@ (macOS-Schätzung)", hm(m))) }
    else if b.charging, let m = b.minVoll { z.append(L("Voll in:  ~%@", hm(m))) }
    z.append(L("Temperatur:  %@", b.tempC.map {
        "\(num($0, 1)) °C" + ($0 >= 40 ? L(" ⚠︎ heiß") : $0 >= 35 ? L(" (warm – Laden kann pausieren)") : "") } ?? "–"))
    if b.external {
        var bremse: [String] = []
        if let r = b.slowReason, r != 0 { bremse.append(L("langsam laden %@", hex(r))) }
        if let t = b.thermLimited, t > 0 { bremse.append(L("Wärme %@", "\(t)")) }
        z.append(L("Ladebremse:  %@  (SlowChargingReason / TimeChargingThermallyLimited)",
                   bremse.isEmpty ? L("keine") : bremse.joined(separator: " · ")))
    }
    let defekt = (b.pfStatus ?? 0) != 0
    z.append(L("Zustand:  %@ · Ausfallstatus %@", defekt ? L("⚠︎ Defekt gemeldet") : (b.health ?? L("Normal")),
               b.pfStatus.map(hex) ?? "–"))
    for w in akkuWarnungen(b) { z.append("⚠︎ \(w)") }
    if let r = b.rawMax, let d = b.design, d > 0 {
        z.append(L("Kapazität:  %@ %% der Nennkapazität (%@/%@ mAh) · %@ Zyklen",
                   "\(Int((Double(r) / Double(d) * 100).rounded()))", "\(r)", "\(d)", "\(b.cycles ?? 0)"))
    }

    z += ["", "#" + L("System")]
    let p = ProcessInfo.processInfo
    let thermik = [L("normal"), L("erhöht"), L("hoch ⚠︎"), L("kritisch ⚠︎")][min(p.thermalState.rawValue, 3)]
    z.append(L("Energiemodus:  %@ · Thermik %@", energieModus(pm, extern: b.external), thermik))
    var la = [Double](repeating: 0, count: 3)
    let druck = sysctlInt("kern.memorystatus_vm_pressure_level").map {
        [1: L("normal"), 2: L("Warnung ⚠︎"), 4: L("kritisch ⚠︎")][$0] ?? "\($0)" } ?? "–"
    z.append(L("Last:  %@ · Speicherdruck %@ · Swap %@ MB",
               getloadavg(&la, 3) == 3 ? la.map { num($0, 1) }.joined(separator: " · ") : "–", druck, num(swapUsedMB())))
    if let bt = bootTime() { z.append(L("Gestartet:  %@ (seit %@)", datum.string(from: bt), dauer(seit: bt))) }
    // Zeit = Bericht geschrieben (nach dem Neustart), nicht der Panik-Zeitpunkt selbst
    z.append(L("Letzter Panik-Bericht:  %@", lastPanic().map { datum.string(from: $0) } ?? L("keiner")))
    return z
}

// MARK: - Symbole (SF Symbols – in der Leiste und im Menü per API erlaubt, NICHT als App-Icon/Logo)

enum Sym {
    static let netz = "bolt.fill", system = "sum", cpu = "cpu", gpu = "cube", warnung = "exclamationmark.triangle"
    static let wach = "cup.and.saucer.fill", usb = "cable.connector"
    /// Akku-Umriss mit Füllstand in 25-%-Stufen
    static func akku(_ pct: Int?) -> String {
        let stufe = min(100, max(0, Int((Double(pct ?? 100) / 25).rounded()) * 25))
        return "battery.\(stufe)percent"
    }
}

/// Menüzeilen tragen ihr Symbol als Präfix „sym:NAME|Text“; kopiert wird nur der Text.
func zerlege(_ t: String) -> (sym: String?, text: String) {
    guard t.hasPrefix("sym:"), let bar = t.firstIndex(of: "|") else { return (nil, t) }
    return (String(t[t.index(t.startIndex, offsetBy: 4)..<bar]), String(t[t.index(after: bar)...]))
}
func mitSym(_ sym: String, _ t: String) -> String { "sym:\(sym)|\(t)" }

/// Ein Stück der Menüleiste: SF Symbol (optional) und Text dahinter.
struct Segment { var sym: String?; var text: String }

/// Zeichnet die Leiste als ein Template-Bild: macOS färbt es dann passend zur hellen/dunklen Menüleiste.
func leistenBild(_ segs: [Segment], font: NSFont) -> NSImage {
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.black]
    let cfg = NSImage.SymbolConfiguration(pointSize: font.pointSize, weight: .regular)
    let teile = segs.map { s in
        (s.sym.flatMap { NSImage(systemSymbolName: $0, accessibilityDescription: nil)?.withSymbolConfiguration(cfg) },
         NSAttributedString(string: s.text, attributes: attrs))
    }
    let abstandSym: CGFloat = 2, abstandSeg: CGFloat = 8
    var breite: CGFloat = 0, hoehe: CGFloat = ceil(font.ascender - font.descender)
    for (i, (bild, text)) in teile.enumerated() {
        if i > 0 { breite += abstandSeg }
        if let bild { breite += bild.size.width + (text.length > 0 ? abstandSym : 0); hoehe = max(hoehe, bild.size.height) }
        breite += ceil(text.size().width)
    }
    let ergebnis = NSImage(size: NSSize(width: ceil(breite), height: ceil(hoehe)), flipped: false) { r in
        var x: CGFloat = 0
        for (i, (bild, text)) in teile.enumerated() {
            if i > 0 { x += abstandSeg }
            if let bild {
                bild.draw(in: NSRect(x: x, y: ((r.height - bild.size.height) / 2).rounded(), width: bild.size.width, height: bild.size.height))
                x += bild.size.width + (text.length > 0 ? abstandSym : 0)
            }
            let s = text.size()
            text.draw(at: NSPoint(x: x, y: ((r.height - s.height) / 2).rounded()))
            x += ceil(s.width)
        }
        return true
    }
    ergebnis.isTemplate = true
    return ergebnis
}

// MARK: - Menüzeilen

/// Infozeile als eigene Ansicht: deaktivierte Menüpunkte zeichnet macOS blass grau (auch mit eigener Textfarbe),
/// eine Ansicht dagegen in voller Textfarbe – ohne Hervorhebung beim Überfahren, Dunkelmodus inklusive.
final class Zeile: NSView {
    private let label = NSTextField(labelWithString: "")
    private let bild = NSImageView()
    private var letzter = "\u{0}", mitBild = false
    init(fett: Bool = false) {
        super.init(frame: NSRect(x: 0, y: 0, width: 200, height: fett ? 20 : 19))
        label.font = fett ? NSFont.boldSystemFont(ofSize: NSFont.smallSystemFontSize) : NSFont.menuFont(ofSize: 0)
        label.textColor = .labelColor
        label.lineBreakMode = .byClipping
        if rtl { label.baseWritingDirection = .rightToLeft; label.alignment = .right }
        bild.contentTintColor = .labelColor
        bild.imageScaling = .scaleProportionallyDown
        bild.isHidden = true
        addSubview(bild)
        addSubview(label)
        autoresizingMask = [.width]
    }
    required init?(coder: NSCoder) { nil }
    func setze(_ t: String) {
        guard letzter != t else { return }
        letzter = t
        let (sym, text) = zerlege(t)
        label.stringValue = text
        label.sizeToFit()
        if let sym, let img = NSImage(systemSymbolName: sym, accessibilityDescription: nil)?
            .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 12, weight: .regular)) {
            bild.image = img
            mitBild = true
        } else {
            mitBild = false
        }
        bild.isHidden = !mitBild
        let breite = 14 + (mitBild ? 26 : 0) + label.frame.width + 14
        if frame.width < breite { setFrameSize(NSSize(width: breite, height: frame.height)) }
        anordnen()
    }
    /// Symbol und Text platzieren – bei Darija von rechts. Auch nach jeder Breitenänderung durch das Menü.
    private func anordnen() {
        let w = bounds.width
        var x: CGFloat = 14
        if mitBild {
            bild.frame = NSRect(x: rtl ? w - x - 22 : x, y: ((bounds.height - 16) / 2).rounded(), width: 22, height: 16)
            x += 26
        }
        label.setFrameOrigin(NSPoint(x: rtl ? w - x - label.frame.width : x,
                                     y: ((bounds.height - label.frame.height) / 2).rounded()))
    }
    override func resizeSubviews(withOldSize alt: NSSize) { super.resizeSubviews(withOldSize: alt); anordnen() }
}
func zeilenItem(_ t: String, fett: Bool = false) -> NSMenuItem {
    let z = Zeile(fett: fett); z.setze(t)
    let m = NSMenuItem(); m.view = z
    return m
}
/// Anklickbarer Eintrag mit Symbol davor – so von den Infozeilen zu unterscheiden.
func aktion(_ titel: String, _ symbol: String, _ sel: Selector, _ ziel: AnyObject?, taste: String = "") -> NSMenuItem {
    let m = NSMenuItem(title: titel, action: sel, keyEquivalent: taste)
    m.target = ziel
    m.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
    return m
}

// MARK: - App

final class Stromstatus: NSObject, NSApplicationDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let smc = SMC()
    private let gpuE = GPUEnergie()
    private var smoothed: [String: Double] = [:]
    private let menu = NSMenu()
    private var lines: [NSMenuItem] = []
    private var lastTexts: [String] = []
    private let font = NSFont.monospacedDigitSystemFont(ofSize: NSFont.systemFontSize - 1, weight: .regular)
    private let schlafItem = NSMenuItem()
    private let erklaerItem = NSMenuItem()
    private var schlafLines: [NSMenuItem] = []
    private var pm: [String: String] = [:], pmTakt = 0
    private var usbSichtbar = false                 // Leistensegment USB-Geräte (Hysterese: an ab 3 W, aus unter 2 W)

    // Wach bleiben (wie `caffeinate -d` bzw. `-i`): eigene Zusicherung bei powerd. Endet bei Ablauf, Ausschalten oder
    // Beenden von Stromstatus (macOS räumt Zusicherungen eines beendeten Prozesses selbst ab) – nie „vergessen“.
    private var wachID: IOPMAssertionID = 0
    private var wachBis: Date?                      // nil bei aktiver Zusicherung = unbegrenzt
    private var wachBildschirm = UserDefaults.standard.object(forKey: "wachBildschirm") as? Bool ?? true
    private let wachItem = NSMenuItem()
    private let wachStatus = zeilenItem("")
    private let wachBildschirmItem = NSMenuItem()

    // Netzteil-Sitzung: Extremwerte seit Anstecken bzw. Vertragswechsel
    private var sitzungKey = "", sitzungStart = Date()
    private var vMin: Int64?, iMax: Int64 = 0, pMax: Int64 = 0, warnungen = 0, letzteWarnung: Date?

    // Entnommene Energie seit Anstecken (bleibt bei Vertragswechsel erhalten, z. B. um den Rest einer Powerbank zu
    // schätzen). Nur gemessene Takte zählen: Lücken > 10 s (Schlaf, Hänger) werden nicht hochgerechnet, sondern ausgewiesen.
    private var quelleStart: Date?, quelleWh = 0.0, quelleSek = 0.0, quelleLueckeSek = 0.0
    private var quelleZuletzt: Date?, quelleLetztW: Double?

    func applicationDidFinishLaunching(_ n: Notification) {
        item.menu = menu
        let sub = NSMenu()
        for _ in 0..<6 { let l = zeilenItem(""); schlafLines.append(l); sub.addItem(l) }
        sub.addItem(.separator())
        sub.addItem(zeilenItem(L("Befehl in die Zwischenablage"), fett: true))
        for b in schlafBefehle {
            let m = aktion("\(b.titel):  \(b.befehl)", "doc.on.clipboard", #selector(befehlKopieren(_:)), self)
            m.representedObject = b.befehl
            sub.addItem(m)
        }
        sub.addItem(.separator())
        sub.addItem(zeilenItem(L("Direkt ausführen (macOS fragt nach dem Passwort)"), fett: true))
        for (titel, wert) in [(L("Einschalten – zugeklappt wach bleiben"), "1"), (L("Ausschalten – normal schlafen"), "0")] {
            let m = aktion(titel + " …", "key.fill", #selector(sperreSetzen(_:)), self)
            m.representedObject = wert
            sub.addItem(m)
        }
        schlafItem.submenu = sub
        schlafItem.image = NSImage(systemSymbolName: "moon.zzz", accessibilityDescription: nil)

        let wach = NSMenu()
        wach.addItem(wachStatus)
        wach.addItem(.separator())
        for (titel, min) in [(L("30 Minuten"), 30), (L("1 Stunde"), 60), (L("2 Stunden"), 120), (L("4 Stunden"), 240),
                             (L("Unbegrenzt"), 0)] {
            let m = aktion(titel, min == 0 ? "infinity" : "timer", #selector(wachEin(_:)), self)
            m.representedObject = min
            wach.addItem(m)
        }
        wach.addItem(.separator())
        wachBildschirmItem.title = L("Bildschirm anlassen")
        wachBildschirmItem.action = #selector(wachBildschirmUmschalten); wachBildschirmItem.target = self
        wach.addItem(wachBildschirmItem)
        wach.addItem(aktion(L("Ausschalten"), "moon", #selector(wachAus), self))
        wachItem.submenu = wach
        wachItem.image = NSImage(systemSymbolName: "cup.and.saucer", accessibilityDescription: nil)

        let erk = NSMenu()
        for t in erklaerZeilen() {
            erk.addItem(t.isEmpty ? .separator() : (t.hasPrefix("#") ? zeilenItem(String(t.dropFirst()), fett: true) : zeilenItem(t)))
        }
        erk.addItem(.separator())
        erk.addItem(aktion(L("Ausführliche Anleitung auf GitHub öffnen"), "book", #selector(anleitungOeffnen), self))
        erklaerItem.title = L("Erklärung der Anzeige")
        erklaerItem.image = NSImage(systemSymbolName: "questionmark.circle", accessibilityDescription: nil)
        erklaerItem.submenu = erk
        for m in [menu, sub, wach, erk] { m.userInterfaceLayoutDirection = rtl ? .rightToLeft : .leftToRight }
        tick()
        // .common: auch bei geöffnetem Menü weiter aktualisieren
        let t = Timer(timeInterval: 2, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
    }

    /// Exponentielle Glättung, damit die Anzeige nicht im Sekundentakt springt. `neu` = Gewicht des neuen Werts.
    private func smooth(_ key: String, _ v: Double?, neu: Double = 0.6) -> Double? {
        guard let v else { return nil }
        let s = smoothed[key].map { $0 * (1 - neu) + v * neu } ?? v
        smoothed[key] = s
        return s
    }

    private func sitzung(_ b: BatteryState) -> String {
        let key = b.external ? "\(b.adapterWatts ?? 0)/\(b.contractMV ?? 0)" : ""
        if key != sitzungKey {
            sitzungKey = key; sitzungStart = Date(); vMin = nil; iMax = 0; pMax = 0; warnungen = 0; letzteWarnung = nil
        }
        if let v = b.inMV, (b.inMA ?? 0) > 300 { vMin = min(vMin ?? v, v) }
        iMax = max(iMax, b.inMA ?? 0); pMax = max(pMax, b.inMW ?? 0)
        if spannungZuNiedrig(b), letzteWarnung.map({ Date().timeIntervalSince($0) >= 60 }) ?? true {
            warnungen += 1; letzteWarnung = Date()
        }
        return L("Seit %@:  min %@ · max %@ · max %@ W · Warnungen %@",
                 datum.string(from: sitzungStart), volt(vMin), amp(iMax), num(Double(pMax) / 1000), "\(warnungen)")
    }

    /// Energie aus der Quelle seit Anstecken (Trapezregel über die 2-s-Takte). w: Eingangsleistung in W.
    private func quelle(_ b: BatteryState, _ w: Double?) -> String? {
        let jetzt = Date()
        guard b.external else { quelleStart = nil; quelleZuletzt = nil; quelleLetztW = nil; return nil }
        if quelleStart == nil { quelleStart = jetzt; quelleWh = 0; quelleSek = 0; quelleLueckeSek = 0 }
        if let w {
            let p = max(0, w)
            if let z = quelleZuletzt, let vorher = quelleLetztW {
                let dt = jetzt.timeIntervalSince(z)
                if dt > 0, dt <= 10 { quelleWh += (p + vorher) / 2 * dt / 3600; quelleSek += dt }
                else if dt > 10 { quelleLueckeSek += dt }
            }
            quelleZuletzt = jetzt; quelleLetztW = p
        }
        guard let start = quelleStart else { return nil }
        let mittel = quelleSek >= 10 ? " · Ø \(num(quelleWh * 3600 / quelleSek)) W" : ""
        let luecke = quelleLueckeSek >= 60 ? L(" · ohne %@ Schlaf", hm(Int(quelleLueckeSek / 60))) : ""
        return L("Aus der Quelle seit %@:  %@ Wh", datum.string(from: start), num(quelleWh, quelleWh < 10 ? 2 : 1)) + mittel + luecke
    }

    private func tick() {
        // pmset -g startet einen Prozess – nur alle 10 s (und sofort nach dem Umschalten)
        if pmTakt % 5 == 0 { pm = pmsetWerte() }
        pmTakt += 1
        let dc  = smooth("dc", smc?.watts("PDTR"))
        let sys = smooth("sys", smc?.watts("PSTR"))
        let soc = smooth("cpu", smc?.cpuGpu().watts)      // CPU + GPU (SMC: PHPC bzw. PHPS)
        let gpu = gpuE?.watts()                            // Mittel 10 s (IOReport)
        let cpu: Double? = soc.map { s in gpu.map { max(0, s - $0) } ?? s }
        // USB-Geräte: ein ladendes iPhone pendelt nach dem Anstecken ~10 s zwischen 4 und 14 W → stärker glätten;
        // abgesteckte Ports fallen aus der Liste und verlieren ihren Glättungswert (beim nächsten Mal frisch).
        let usb = usbPorts(smc).map { p -> UsbPort in
            var q = p; q.watt = smooth("usb\(p.nummer)", p.watt, neu: 0.3) ?? p.watt; return q
        }
        for k in smoothed.keys where k.hasPrefix("usb") && !usb.contains(where: { "usb\($0.nummer)" == k }) {
            smoothed[k] = nil
        }
        let usbW = usb.reduce(0) { $0 + $1.watt }
        usbSichtbar = usbW >= 3 || (usbSichtbar && usbW >= 2)
        let b = readBattery()
        let sitzungText = sitzung(b)
        // Eingangsleistung: SMC (2 s) bevorzugt, sonst PowerTelemetryData (~20 s)
        let quelleText = quelle(b, dc ?? b.inMW.map { Double($0) / 1000 })
        // Akku-Bilanz aus den schnellen SMC-Werten: Kabel − System (> 0 lädt, < 0 entlädt).
        // Die Akku-Elektronik (b.watts) hinkt teils Minuten hinterher und dient nur noch zum Vergleich.
        let bat: Double? = sys.map { (b.external ? (dc ?? 0) : 0) - $0 }
        let gauge = smooth("gauge", b.watts)

        // Akku: unter 3 W gilt als Ruhe (Wandlungsverluste, Ladegrenze, Messrauschen)
        let lade = ladeZustand(b, ladePolitiken())
        var batShort = lade.pausiert ? "⏸" : "0", batLong = lade.pausiert ? lade.text : L("ruht (Bilanz ±3 W)")
        if let bat, abs(bat) >= 3 {
            // ⏸ hinter ↓ = Netzteil da, Entladen ist gewollt (Ladegrenze/Optimiertes Laden), kein Netzteilproblem
            let gewollt = bat < 0 && lade.entlaedt
            batShort = bat > 0 ? "↑\(num(bat))" : "↓\(num(-bat))" + (gewollt ? "\u{2009}⏸" : "")  // schmales Leerzeichen
            batLong = bat > 0 ? L("lädt mit %@ W", num(bat, 1))
                : L("entlädt mit %@ W", num(-bat, 1)) + (gewollt ? L(" – gewollt %@", lade.ziel) : "")
        }
        ladegrundAuto(b)
        if let bis = wachBis, Date() >= bis { wachLoesen() }
        wachAnzeigen()
        var segs: [Segment] = []
        if let l = letzteWarnung, Date().timeIntervalSince(l) < 60 { segs.append(Segment(sym: Sym.warnung, text: "")) }
        if wachID != 0 { segs.append(Segment(sym: Sym.wach, text: "")) }   // Tasse = Wach bleiben ist an
        // Kabel: Ist-Leistung / Nennleistung des Netzteils (z. B. 34/36 = Netzteil am Anschlag)
        if b.external { segs.append(Segment(sym: Sym.netz, text: num(dc) + (b.adapterWatts.map { "/\($0)" } ?? ""))) }
        let warn = akkuWarnungen(b)
        segs.append(Segment(sym: Sym.akku(b.percent), text: batShort + (warn.isEmpty ? "" : "\u{2009}⚠︎")))
        segs.append(Segment(sym: Sym.system, text: num(sys)))
        if usbSichtbar { segs.append(Segment(sym: Sym.usb, text: num(usbW))) }   // Teil von „System gesamt“
        segs.append(Segment(sym: Sym.cpu, text: num(cpu) + (gpu == nil ? " W" : "")))
        if let gpu { segs.append(Segment(sym: Sym.gpu, text: num(gpu) + " W")) }
        if let knopf = item.button {
            knopf.title = ""
            knopf.image = leistenBild(segs, font: font)
            knopf.imagePosition = .imageOnly
            knopf.setAccessibilityLabel("Stromstatus: " + segs.map(\.text).joined(separator: ", "))
        }

        let adapter = b.adapterWatts.map { L(" (Netzteil %@ W)", "\($0)") } ?? ""
        let texts = [
            "#" + L("Leistung (2 s, geglättet)"),
            mitSym(Sym.netz, L("Netzteil:  %@", b.external ? "\(num(dc, 1)) W\(adapter)" : L("nicht angeschlossen"))),
            mitSym(Sym.akku(b.percent), L("Akku:  %@", batLong) + (b.percent.map { " · \($0) %" } ?? "")),
            mitSym(Sym.system, L("System gesamt:  %@ W", num(sys, 1))
                   + (usbW >= 0.5 ? L("  (davon USB-Geräte %@ W)", num(usbW, 1)) : "")),
            mitSym(Sym.cpu, L("CPU:  %@ W", num(cpu, 1)) + (gpu == nil ? "" : L("  (CPU+GPU %@ W abzüglich GPU)", num(soc, 1)))),
            mitSym(Sym.gpu, L("GPU:  %@", gpu.map { L("%@ W (Mittel 10 s)", num($0, 1)) }
                                            ?? (gpuE == nil ? L("nicht lesbar") : L("wird gemessen …")))),
        ] + usb.map(usbZeile) + [
            smc == nil ? L("⚠︎ SMC nicht lesbar") : L("Akku laut Akkuchip (verzögert):  %@ W", num(gauge, 1)),
            "",
        ] + diagnose(b, sitzung: sitzungText, quelle: quelleText, pm: pm, entlaedt: (bat ?? 0) <= -3)
        render(texts)
        let z = schlafZeilen(pm)
        for (l, t) in zip(schlafLines, z) { (l.view as? Zeile)?.setze(t) }
        schlafItem.title = L("Zugeklappt wach bleiben:  %@", schlafGesperrt().map { $0 ? L("AN ⚠︎") : L("aus") } ?? "–")
    }

    /// Menü füllen; bei gleicher Zeilenstruktur nur Titel tauschen (flackerfrei bei offenem Menü).
    private func render(_ texts: [String]) {
        let struktur = texts.map { $0.isEmpty ? "-" : ($0.hasPrefix("#") ? $0 : "x") }
        let alt = lastTexts.map { $0.isEmpty ? "-" : ($0.hasPrefix("#") ? $0 : "x") }
        lastTexts = texts
        if struktur == alt {
            for (l, t) in zip(lines, texts) where !t.isEmpty && !t.hasPrefix("#") { (l.view as? Zeile)?.setze(t) }
            return
        }
        menu.removeAllItems(); lines = []
        for t in texts {
            let l: NSMenuItem
            if t.isEmpty { l = .separator() }
            else if t.hasPrefix("#") { l = zeilenItem(String(t.dropFirst()), fett: true) }
            else { l = zeilenItem(t) }
            lines.append(l); menu.addItem(l)
        }
        menu.addItem(.separator())
        menu.addItem(wachItem)
        menu.addItem(schlafItem)
        menu.addItem(aktion(L("Ladezustand protokollieren …"), "square.and.pencil", #selector(ladegrundManuell), self, taste: "l"))
        menu.addItem(aktion(L("Ladegrund-Protokoll öffnen"), "doc.text.magnifyingglass", #selector(ladegrundOeffnen), self))
        menu.addItem(aktion(L("Werte kopieren"), "doc.on.doc", #selector(kopieren), self, taste: "c"))
        menu.addItem(.separator())
        menu.addItem(erklaerItem)
        menu.addItem(aktion(L("Über Stromstatus"), "info.circle", #selector(ueber), self))
        menu.addItem(aktion(L("Stromstatus beenden"), "power", #selector(NSApplication.terminate(_:)), nil, taste: "q"))
    }

    @objc private func kopieren() {
        let text = lastTexts.map { zerlege($0).text }.map { $0.hasPrefix("#") ? "\n" + $0.dropFirst() : $0 }.filter { !$0.isEmpty }
        let schlaf = ["", L("Schlaf")] + schlafZeilen(pm)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString("Stromstatus \(datum.string(from: Date()))\n" + (text + schlaf).joined(separator: "\n"),
                                       forType: .string)
    }

    /// `pmset -a disablesleep 0/1` mit Administratorrechten; macOS zeigt dafür den eigenen Passwortdialog.
    @objc private func sperreSetzen(_ m: NSMenuItem) {
        guard let wert = m.representedObject as? String, wert == "0" || wert == "1" else { return }
        var fehler: NSDictionary?
        NSAppleScript(source: "do shell script \"/usr/bin/pmset -a disablesleep \(wert)\" with administrator privileges")?
            .executeAndReturnError(&fehler)
        if let fehler, (fehler[NSAppleScript.errorNumber] as? Int) != -128 {   // -128 = abgebrochen
            let a = NSAlert(); a.messageText = L("pmset fehlgeschlagen")
            a.informativeText = fehler[NSAppleScript.errorMessage] as? String ?? "\(fehler)"
            a.runModal()
        }
        pmTakt = 0; tick()
    }

    // MARK: Über / Erklärung

    @objc private func ueber() {
        let info = Bauinfo.aktuell
        let text = L("Leistungsaufnahme des Macs auf einen Blick: Netzteil, Akku, System, CPU und GPU in Watt, dazu Diagnose zu Netzteil, Ladezustand, Akku und Ruhezustand.")
            + "\n\n" + L("Gebaut: %@", info.gebaut) + "\n" + L("Quelle: %@", info.quelle) + "\n\n"
            + L("Liest Werte über teils undokumentierte Apple-Schnittstellen (SMC, IOReport, powerd) – ohne Root-Rechte, ohne Netzwerk, ohne Abhängigkeiten.")
            + "\n\n© 2026 Nico Wulff (NicWe) · Apache License 2.0\n" + Bauinfo.projektseite
        let absatz = NSMutableParagraphStyle(); absatz.alignment = .center
        let credits = NSAttributedString(string: text, attributes: [
            .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize),
            .foregroundColor: NSColor.labelColor, .paragraphStyle: absatz])
        // Eigenes Icon (Monogramm N über W, assets/icon-1024.png im Quellordner) – bewusst kein SF Symbol, denn
        // Apples SF-Symbols-Lizenz verbietet die Nutzung als App-Icon/Logo. Fehlt die Datei: macOS-Standardsymbol.
        var opt: [NSApplication.AboutPanelOptionKey: Any] = [
            .applicationName: "Stromstatus", .applicationVersion: info.version, .version: "", .credits: credits]
        if let icon = NSImage(contentsOfFile: info.quelle + "/assets/icon-1024.png") { opt[.applicationIcon] = icon }
        NSApp.activate(ignoringOtherApps: true)
        NSApp.orderFrontStandardAboutPanel(options: opt)
    }

    /// Ausführliche Anleitung im Wiki, passend zur UI-Sprache (Seiten „Anleitung“, „Guide“, „Darija“, siehe AGENTS.md →
    /// Doku-Landkarte). Die lokale README.md öffnete macOS im Texteditor – unschön.
    /// Kein Netzverkehr der App selbst: nur ein Link, den der Browser auf Klick öffnet.
    @objc private func anleitungOeffnen() {
        let seite = [Sprache.de: "Anleitung", .en: "Guide", .ary: "Darija"][sprache] ?? "Guide"
        if let url = URL(string: Bauinfo.projektseite + "/wiki/" + seite) {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: Ladegrund-Protokoll

    /// Automatisch: eine Zeile, sobald sich der Ladezustand ändert (Netz/Akku, lädt, voll, Code, Laderegel) –
    /// nicht bei jedem Prozentpunkt. Der letzte Schlüssel überlebt Neustarts (UserDefaults), sonst Dubletten.
    private func ladegrundAuto(_ b: BatteryState) {
        let pol = ladePolitiken()
        let regeln = pol.map { "\($0.grund)\($0.grenze ?? -1)\($0.entladen)" }.joined(separator: ",")
        let key = "\(b.external)|\(b.charging)|\(b.fully)|\(b.notChargingReason ?? -1)|\(regeln)"
        guard key != UserDefaults.standard.string(forKey: "ladegrundKey") else { return }
        UserDefaults.standard.set(key, forKey: "ladegrundKey")
        ladegrundProtokollieren(ladegrundZeile(b, pol), quelle: "auto", roh: ladegrundRoh(b, pm: pm))
    }

    /// Per Klick: fragt optional nach den Einstellungen (letzte Spalte) und schreibt die Zeile ins Protokoll.
    @objc private func ladegrundManuell() {
        let b = readBattery(), pol = ladePolitiken()
        let a = NSAlert()
        a.messageText = L("Ladezustand protokollieren")
        a.informativeText = L("Code %@ · %@", b.notChargingReason.map(hex) ?? "–", ladeZustand(b, pol).text) + "\n\n"
            + L("Was ist in Systemeinstellungen → Batterie eingestellt, oder was ist gerade besonders? (optional)")
        let feld = NSTextField(frame: NSRect(x: 0, y: 0, width: 360, height: 24))
        feld.stringValue = UserDefaults.standard.string(forKey: "ladegrundEinstellungen") ?? ""
        feld.placeholderString = L("z. B. Ladegrenze 80 %, Optimiertes Laden an, 20-W-Netzteil")
        a.accessoryView = feld
        a.addButton(withTitle: L("Protokollieren")); a.addButton(withTitle: L("Abbrechen"))
        NSApp.activate(ignoringOtherApps: true)
        a.window.initialFirstResponder = feld
        guard a.runModal() == .alertFirstButtonReturn else { return }
        let notiz = feld.stringValue.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "|", with: "/")
        UserDefaults.standard.set(notiz, forKey: "ladegrundEinstellungen")
        ladegrundProtokollieren(ladegrundZeile(b, pol, einstellungen: notiz.isEmpty ? "?" : notiz),
                                quelle: "menu", roh: ladegrundRoh(b, pm: pm))
    }

    @objc private func ladegrundOeffnen() {
        if !FileManager.default.fileExists(atPath: ladegrundLog.path) { ladegrundAuto(readBattery()) }
        NSWorkspace.shared.open(ladegrundLog)
    }

    // MARK: Wach bleiben

    /// Zusicherung anlegen: mit Bildschirm = PreventUserIdleDisplaySleep (hält auch das System wach, wie
    /// `caffeinate -d`), ohne = PreventUserIdleSystemSleep (Bildschirm darf aus, wie `caffeinate -i`).
    private func wachZusichern() -> Bool {
        let typ = (wachBildschirm ? "PreventUserIdleDisplaySleep" : "PreventUserIdleSystemSleep") as CFString
        var id: IOPMAssertionID = 0
        guard IOPMAssertionCreateWithName(typ, IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                          "Stromstatus: stay awake" as CFString, &id) == kIOReturnSuccess else {
            let a = NSAlert(); a.messageText = L("Wach bleiben ließ sich nicht einschalten")
            a.informativeText = L("IOPMAssertionCreateWithName ist fehlgeschlagen."); a.runModal()
            return false
        }
        wachID = id
        return true
    }
    private func wachLoesen() {
        if wachID != 0 { IOPMAssertionRelease(wachID) }
        wachID = 0; wachBis = nil
    }
    @objc private func wachEin(_ m: NSMenuItem) {
        guard let min = m.representedObject as? Int else { return }
        wachLoesen()
        if wachZusichern() { wachBis = min > 0 ? Date().addingTimeInterval(Double(min) * 60) : nil }
        tick()
    }
    @objc private func wachAus() { wachLoesen(); tick() }
    @objc private func wachBildschirmUmschalten() {
        wachBildschirm.toggle()
        UserDefaults.standard.set(wachBildschirm, forKey: "wachBildschirm")
        if wachID != 0 {                                    // laufende Zusicherung mit gleicher Restzeit tauschen
            let bis = wachBis
            IOPMAssertionRelease(wachID); wachID = 0
            if wachZusichern() { wachBis = bis }
        }
        tick()
    }
    private func wachAnzeigen() {
        wachBildschirmItem.state = wachBildschirm ? .on : .off
        let was = wachBildschirm ? L("Mac und Bildschirm bleiben wach") : L("Mac bleibt wach (Bildschirm darf ausgehen)")
        if wachID == 0 {
            wachItem.title = L("Wach bleiben:  aus")
            (wachStatus.view as? Zeile)?.setze(L("Aus – Ruhezustand nach den pmset-Zeiten"))
        } else if let bis = wachBis {
            let rest = max(0, Int(bis.timeIntervalSinceNow / 60) + 1)
            wachItem.title = L("Wach bleiben:  AN – noch %@", hm(rest))
            (wachStatus.view as? Zeile)?.setze(L("%@ bis %@ · gilt nur aufgeklappt", was, uhrzeit.string(from: bis)))
        } else {
            wachItem.title = L("Wach bleiben:  AN – unbegrenzt")
            (wachStatus.view as? Zeile)?.setze(L("%@, bis du ausschaltest · gilt nur aufgeklappt", was))
        }
    }

    @objc private func befehlKopieren(_ m: NSMenuItem) {
        guard let b = m.representedObject as? String else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(b, forType: .string)
    }
}

// MARK: - Bauinfo, Erklärung

/// Version/Bauzeit/Quellordner setzt install.sh als Umgebungsvariablen im LaunchAgent – so bleibt das Programm ohne
/// Bundle lauffähig, auch ohne install.sh direkt gestartet (dann „unbekannt“).
struct Bauinfo {
    static let projektseite = "https://github.com/NicWe/stromstatus"
    let version: String, gebaut: String, quelle: String
    static let aktuell: Bauinfo = {
        let e = ProcessInfo.processInfo.environment
        return Bauinfo(version: e["STROMSTATUS_VERSION"] ?? L("unbekannt"), gebaut: e["STROMSTATUS_GEBAUT"] ?? L("unbekannt"),
                       quelle: e["STROMSTATUS_QUELLE"] ?? L("unbekannt"))
    }()
}

/// Legende fürs Untermenü „Erklärung der Anzeige“ ("" = Trenner, "#…" = Überschrift).
func erklaerZeilen() -> [String] { [
    "#" + L("Leiste (von links)"),
    mitSym(Sym.warnung, L("Netzteilspannung lag in der letzten Minute unter 95 % des Vertrags (nur dann sichtbar)")),
    mitSym(Sym.wach, L("Wach bleiben ist an – der Mac schläft im Leerlauf nicht")),
    mitSym(Sym.netz, L("Netzteil liefert / Nennleistung in W – z. B. 34/36 = Netzteil am Anschlag")),
    mitSym(Sym.akku(75), L("Akku ↑ lädt · ↓ entlädt · 0 ruht (Bilanz unter 3 W) – der Umriss zeigt den Ladestand")),
    mitSym(Sym.akku(100), L("⏸  am Netzteil, aber bewusst nicht geladen (Ladegrenze, Optimiertes Laden, voll)")),
    mitSym(Sym.akku(100), L("↓6 ⏸  entlädt gewollt bis zur Ladegrenze – kein Netzteilproblem")),
    mitSym(Sym.akku(25), L("⚠︎  mit dem Akku stimmt etwas nicht – Grund im Menü unter „Akku“")),
    mitSym(Sym.system, L("System gesamt (enthält CPU, GPU und USB-Geräte)")),
    mitSym(Sym.usb, L("USB-Geräte, die der Mac mit Strom versorgt – sichtbar ab 3 W, z. B. wenn ein iPhone lädt")),
    mitSym(Sym.cpu, L("CPU ohne GPU")),
    mitSym(Sym.gpu, L("GPU, Mittel über 10 s")),
    "",
    "#" + L("Menü"),
    L("Leistung alle 2 s, leicht geglättet; darunter Diagnose zu Netzteil, Akku und System"),
    L("Leistung und Diagnose oben sind reine Anzeige; anklickbar sind die Einträge darunter"),
    L("Wach bleiben: wie caffeinate, wirkt nur aufgeklappt · Zugeklappt wach bleiben: pmset disablesleep"),
    L("Ladezustand protokollieren: schreibt nach ~/Library/Logs/stromstatus/charge-reasons.log"),
] }

// MARK: - Ladegrund-Protokoll

/// Eine Zeile fürs Beobachtungsprotokoll (Markdown-Tabelle, Spalten wie in docs/charge-reason-codes.md).
/// `einstellungen` = letzte Spalte (Ladegrenze/Optimiertes Laden laut Systemeinstellungen – nicht zuverlässig
/// auslesbar → von Hand oder „?“). Spaltenköpfe fest englisch, Inhalte in der UI-Sprache.
func ladegrundZeile(_ b: BatteryState, _ pol: [LadePolitik], einstellungen: String = "?") -> String {
    let jetzt = DateFormatter(); jetzt.locale = Locale(identifier: "en_US_POSIX"); jetzt.dateFormat = "yyyy-MM-dd HH:mm"
    let v = ProcessInfo.processInfo.operatingSystemVersion
    let chip = (sysctlString("machdep.cpu.brand_string") ?? "?").replacingOccurrences(of: "Apple ", with: "")
    let mac = "`\(sysctlString("hw.model") ?? "?")` \(chip)"
    let netz = b.external ? L("Netz %@", b.adapterWatts.map { "\($0) W" } ?? "?") : L("Akku")
    let regel = pol.isEmpty ? "–" : pol.map { "`\($0.grund)`" + ($0.grenze.map { " \($0) %" } ?? "")
                                               + ($0.entladen ? " drain" : "") }.joined(separator: ", ")
    let r = b.notChargingReason
    let zellen = [jetzt.string(from: Date()), mac, "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)",
                  b.percent.map { "\($0) %" } ?? "–", netz,
                  (b.charging ? L("lädt") : L("lädt nicht")) + (b.fully ? L(", voll") : ""),
                  regel, r.map { "`\(hex($0))`" } ?? "–", r.map(ladeGrundText) ?? "–", einstellungen]
    return "| " + zellen.joined(separator: " | ") + " |"
}

/// Rohwerte, die (noch) nicht gedeutet sind, aber bei der Deutung helfen – eigene Spalte im Protokoll.
func ladegrundRoh(_ b: BatteryState, pm: [String: String]) -> String {
    "slow \(b.slowReason.map(hex) ?? "–") · inhibit \(b.inhibit.map(hex) ?? "–") · therm \(b.thermLimited.map(String.init) ?? "–")"
        + " · \(b.tempC.map { num($0, 1) + " °C" } ?? "–") · \(num(b.watts, 1)) W · \(energieModus(pm, extern: b.external))"
}

/// Rohprotokoll je Mac (nicht im Repo): ~/Library/Logs/stromstatus/charge-reasons.log – Markdown-Tabellenzeilen.
let ladegrundLog = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Library/Logs/stromstatus/charge-reasons.log")

func ladegrundProtokollieren(_ zeile: String, quelle: String, roh: String) {
    let fm = FileManager.default
    try? fm.createDirectory(at: ladegrundLog.deletingLastPathComponent(), withIntermediateDirectories: true)
    if !fm.fileExists(atPath: ladegrundLog.path) {
        let kopf = "| Time | Mac | macOS | Battery | Power | Charging | Charge policy | Code | Meaning | Settings | Source | Raw |\n"
                 + "|---|---|---|---|---|---|---|---|---|---|---|---|\n"
        fm.createFile(atPath: ladegrundLog.path, contents: Data(kopf.utf8))
    }
    guard let h = try? FileHandle(forWritingTo: ladegrundLog) else { return }
    defer { try? h.close() }
    _ = try? h.seekToEnd()
    try? h.write(contentsOf: Data((zeile + " \(quelle) | \(roh) |\n").utf8))
}

// MARK: - Übersetzungsprüfung

/// Übersetzungstabellen (je Sprache eine Datei strings-<code>.swift). Neue Sprache: hier eintragen.
let uebersetzungen: [(code: String, tabelle: [String: String])] = [("en", englisch), ("ary", darija)]

/// Platzhalter eines Format-Texts als sortierte Liste („%1$@“ zählt wie „%@“) – Übersetzung und Original müssen
/// dieselben haben, sonst stürzt String(format:) ab oder zeigt falsche Werte.
func platzhalter(_ t: String) -> [String] {
    let m = try! NSRegularExpression(pattern: #"%(?:\d+\$)?(@|d|ld|%)"#)
    return m.matches(in: t, range: NSRange(t.startIndex..., in: t)).compactMap { r in
        Range(r.range(at: 1), in: t).map { "%" + t[$0] } }.sorted()
}

/// `stromstatus --i18n-check <Quellordner>`: findet je Übersetzungstabelle Texte in L(…) ohne Übersetzung, verwaiste
/// Einträge und abweichende Platzhalter, dazu Schlüssel mit Interpolation „\(“ (wären nie übersetzbar).
/// Rückgabe 1 bei Befund (verwaiste Einträge sind nur ein Hinweis).
func i18nPruefen(_ ordner: String) -> Int32 {
    let fm = FileManager.default
    let dateien = ((try? fm.contentsOfDirectory(atPath: ordner)) ?? [])
        .filter { $0.hasSuffix(".swift") && !$0.hasPrefix("strings-") }
    let muster = try! NSRegularExpression(pattern: #"\bL\("((?:[^"\\]|\\.)*)""#)
    var schluessel = Set<String>(), interpoliert: [String] = []
    for d in dateien {
        guard let text = try? String(contentsOfFile: ordner + "/" + d, encoding: .utf8) else { continue }
        for m in muster.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
            guard let r = Range(m.range(at: 1), in: text) else { continue }
            let roh = String(text[r])
            if roh.contains("\\(") { interpoliert.append(roh); continue }
            schluessel.insert(roh.replacingOccurrences(of: "\\\"", with: "\"").replacingOccurrences(of: "\\\\", with: "\\")
                                 .replacingOccurrences(of: "\\n", with: "\n"))
        }
    }
    // Bit-Namen der Ladechip-Tabelle laufen über L(e.name) – sie gehören dazu
    ladeGrundBits.forEach { schluessel.insert($0.name) }
    var befund = !interpoliert.isEmpty, summe: [String] = []
    for (code, tabelle) in uebersetzungen {
        let fehlen = schluessel.subtracting(tabelle.keys).sorted()
        let verwaist = Set(tabelle.keys).subtracting(schluessel).sorted()
        let falsch = tabelle.filter { schluessel.contains($0.key) && platzhalter($0.key) != platzhalter($0.value) }
            .keys.sorted()
        fehlen.forEach { print("[\(code)] fehlt (missing):     \($0)") }
        verwaist.forEach { print("[\(code)] verwaist (orphaned): \($0)") }
        falsch.forEach { print("[\(code)] Platzhalter weichen ab (placeholder mismatch): \($0)") }
        if !fehlen.isEmpty || !falsch.isEmpty { befund = true }
        summe.append("\(code): \(fehlen.count) fehlen, \(verwaist.count) verwaist, \(falsch.count) Platzhalter")
    }
    interpoliert.forEach { print("Interpolation im Schlüssel (interpolated key): \($0)") }
    print("\(schluessel.count) Texte · " + summe.joined(separator: " · ") + " · \(interpoliert.count) interpoliert")
    return befund ? 1 : 0
}

// MARK: - Kommandozeile und Start

/// Einstieg. Mit mehreren Quelldateien (stromstatus.swift + strings-*.swift) ist Top-Level-Code nur in main.swift
/// erlaubt – daher @main statt Skript-Stil.
@main
enum Start {
    static func main() {
        let argumente = CommandLine.arguments

        if let i = argumente.firstIndex(of: "--i18n-check") {
            exit(i18nPruefen(i + 1 < argumente.count ? argumente[i + 1] : "."))
        }

        // `stromstatus --charge-reason` (auch `--ladegrund`): eine Zeile fürs Beobachtungsprotokoll ausgeben.
        // Bequemer: Menü „Ladezustand protokollieren …“.
        if argumente.contains("--charge-reason") || argumente.contains("--ladegrund") {
            print(ladegrundZeile(readBattery(), ladePolitiken()))
            exit(0)
        }

        // `stromstatus --print`: Momentanwerte einmal ausgeben (zum Prüfen im Terminal), ohne Menüleiste.
        if argumente.contains("--print") {
            let smc = SMC(), b = readBattery()
            func f(_ v: Double?) -> String { v.map { num($0, 1) + " W" } ?? "–" }
            print(L("Kabel (PDTR):       %@", b.external ? f(smc?.watts("PDTR")) : L("nicht angeschlossen"))
                  + (b.adapterWatts.map { L("  von %@ W Nennleistung", "\($0)") } ?? ""))
            let sys = smc?.watts("PSTR"), dc = b.external ? (smc?.watts("PDTR") ?? 0) : 0
            print(L("Akku (Bilanz):      %@  (+ lädt, − entlädt)", f(sys.map { dc - $0 })) + (b.percent.map { "  \($0) %" } ?? ""))
            print(L("Akku laut Akkuchip: %@  (verzögert)", f(b.watts)))
            print(L("System (PSTR):      %@", f(sys)))
            let g = GPUEnergie(fenster: 60)
            Thread.sleep(forTimeInterval: 3)
            let gw = g?.watts(), cg = smc?.cpuGpu(), soc = cg?.watts, k = cg?.key ?? "PHPC"
            print("CPU+GPU (\(k)):     \(f(soc))")
            print(L("GPU (IOReport):     %@  (Mittel 3 s)", f(gw)))
            print("CPU (\(k) − GPU):   \(f(soc.map { s in gw.map { max(0, s - $0) } ?? s }))")
            for p in usbPorts(smc) { print(zerlege(usbZeile(p)).text) }
            for z in diagnose(b, pm: pmsetWerte(), entlaedt: !b.external || (b.watts ?? 0) < -3) where !z.isEmpty {
                print(z.hasPrefix("#") ? "\n" + z.dropFirst() : z)
            }
            print("\n" + L("Schlaf")); schlafZeilen().forEach { print($0) }
            exit(0)
        }

        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)   // kein Dock-Symbol
        let delegate = Stromstatus()
        app.delegate = delegate
        app.run()
    }
}
