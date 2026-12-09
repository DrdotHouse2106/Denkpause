import FamilyControls
import Foundation

/// Gemeinsame Ablage von App und Erweiterungen (App-Gruppe). Alles bleibt auf dem Gerät.
enum Speicher {
    static let ablage = UserDefaults(suiteName: "group.de.drdothouse.Denkpause")!

    private static func lesen<T: Decodable>(_ name: String, _ standard: T) -> T {
        ablage.data(forKey: name).flatMap { try? JSONDecoder().decode(T.self, from: $0) } ?? standard
    }
    private static func schreiben<T: Encodable>(_ name: String, _ wert: T) {
        ablage.set(try? JSONEncoder().encode(wert), forKey: name)
    }

    /// Die Apps, Kategorien und Webseiten, bei denen nachgefragt wird.
    static var auswahl: FamilyActivitySelection {
        get { lesen("auswahl", FamilyActivitySelection()) }
        set { schreiben("auswahl", newValue) }
    }
    /// Gerade freigegeben: Schlüssel der App → frei bis.
    static var freigaben: [String: Date] {
        get { lesen("freigaben", [:]) }
        set { schreiben("freigaben", newValue) }
    }
    /// Zählung je Tag (Schlüssel: Tagesbeginn), höchstens 30 Tage.
    static var tage: [Date: Tageswert] {
        get { lesen("tage", [:]) }
        set { schreiben("tage", newValue) }
    }
    static var vorschlaege: [String] {
        get { lesen("vorschlaege", ["10 Seiten lesen", "Ein Glas Wasser trinken", "Kurz ans Fenster gehen", "Jemanden anrufen", "5 Minuten aufräumen"]) }
        set { schreiben("vorschlaege", newValue) }
    }
    /// So lange bleibt eine App nach „Doch öffnen“ frei.
    static var minuten: Int { ablage.object(forKey: "minuten") as? Int ?? 5 }
    /// Erster Tag der Nutzung, damit die Serie nicht davor weiterzählt.
    static var seit: Date {
        get { lesen("seit", heute) }
        set { schreiben("seit", newValue) }
    }
}
