import DeviceActivity
import Foundation
import ManagedSettings

/// Sperren und Freigeben über die Bildschirmzeit-Schnittstelle von Apple.
enum Sperre {
    /// Fester Text-Schlüssel für eine App, Kategorie oder Webseite (Apple gibt nur undurchsichtige Marken heraus).
    static func schluessel<T: Encodable>(_ marke: T?) -> String {
        let kodierer = JSONEncoder()
        kodierer.outputFormatting = .sortedKeys
        return marke.flatMap { try? kodierer.encode($0) }?.base64EncodedString() ?? ""
    }

    /// Sperrt die Auswahl, ausgenommen alles, was gerade freigegeben ist.
    static func anwenden() {
        let auswahl = Speicher.auswahl
        // 30 Sekunden Spielraum, falls der Wecker etwas zu früh klingelt.
        let frei = Set(Speicher.freigaben.filter { $0.value.timeIntervalSinceNow > 30 }.keys)
        let kategorien = auswahl.categoryTokens.filter { !frei.contains(schluessel($0)) }
        let laden = ManagedSettingsStore()
        laden.shield.applications = auswahl.applicationTokens.filter { !frei.contains(schluessel($0)) }
        laden.shield.webDomains = auswahl.webDomainTokens.filter { !frei.contains(schluessel($0)) }
        laden.shield.applicationCategories = .specific(kategorien)
        laden.shield.webDomainCategories = .specific(kategorien)
    }

    /// Gibt eine App für die eingestellte Zeit frei und stellt den Wecker, der danach wieder sperrt.
    static func freigeben(_ schluessel: String) {
        let minuten = Double(Speicher.minuten), jetzt = Date()
        var frei = Speicher.freigaben.filter { $0.value > jetzt }
        frei[schluessel] = jetzt.addingTimeInterval(minuten * 60)
        Speicher.freigaben = frei
        anwenden()

        // Apple erlaubt Zeiträume erst ab 15 Minuten. Der Wecker läuft deshalb 15 Minuten länger
        // und meldet sich über die Vorwarnung zum gewünschten Zeitpunkt (und am Ende noch einmal).
        let teile: Set<Calendar.Component> = [.hour, .minute, .second]
        let plan = DeviceActivitySchedule(
            intervalStart: Calendar.current.dateComponents(teile, from: jetzt),
            intervalEnd: Calendar.current.dateComponents(teile, from: jetzt.addingTimeInterval((minuten + 15) * 60)),
            repeats: false,
            warningTime: DateComponents(minute: 15))
        // Zehn Wecker im Wechsel, damit mehrere Freigaben nebeneinander laufen können.
        let nummer = (Speicher.ablage.integer(forKey: "wecker") + 1) % 10
        Speicher.ablage.set(nummer, forKey: "wecker")
        try? DeviceActivityCenter().startMonitoring(DeviceActivityName("frei\(nummer)"), during: plan)
    }
}
