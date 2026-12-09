import ManagedSettings
import ManagedSettingsUI
import UIKit

/// Die Rückfrage, die statt der gesperrten App erscheint. Den Aufbau (Bild, Titel, Text, zwei Knöpfe) gibt Apple vor.
class SperrbildQuelle: ShieldConfigurationDataSource {
    override func configuration(shielding application: Application) -> ShieldConfiguration {
        bild(application.localizedDisplayName, Sperre.schluessel(application.token))
    }

    // Über eine Kategorie gesperrt: Die Knöpfe melden dann die Kategorie, deshalb zählt auch sie.
    override func configuration(shielding application: Application, in category: ActivityCategory) -> ShieldConfiguration {
        bild(application.localizedDisplayName, Sperre.schluessel(category.token))
    }

    override func configuration(shielding webDomain: WebDomain) -> ShieldConfiguration {
        bild(webDomain.domain, Sperre.schluessel(webDomain.token))
    }

    override func configuration(shielding webDomain: WebDomain, in category: ActivityCategory) -> ShieldConfiguration {
        bild(webDomain.domain, Sperre.schluessel(category.token))
    }

    private func bild(_ name: String?, _ schluessel: String) -> ShieldConfiguration {
        let tag = Speicher.heutigerTag, oft = tag.proApp[schluessel] ?? 0, name = name ?? "Diese App"
        let fragen = ["Musst du das jetzt wirklich?", "Brauchst du das gerade?", "Wirklich jetzt?", "Oder lieber etwas anderes?"]
        var zeilen = [oft == 0 ? "\(name) heute noch gar nicht geöffnet. Stark!" : "\(name) heute schon \(oft)-mal geöffnet."]
        if let idee = Speicher.vorschlaege.randomElement() { zeilen.append("Wie wäre es stattdessen: \(idee)?") }
        let akzent = UIColor(named: "Akzent")
        return ShieldConfiguration(
            backgroundBlurStyle: .systemMaterial,
            backgroundColor: akzent?.withAlphaComponent(0.15),
            icon: UIImage(named: Stimmung(tag).bild),
            title: .init(text: fragen.randomElement()!, color: .label),
            subtitle: .init(text: zeilen.joined(separator: "\n"), color: .secondaryLabel),
            primaryButtonLabel: .init(text: "Lieber nicht", color: .white),
            primaryButtonBackgroundColor: akzent,
            secondaryButtonLabel: .init(text: "Doch öffnen (\(Speicher.minuten) Min.)", color: .label))
    }
}
