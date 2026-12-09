import Foundation

/// Antworten eines Tages auf die Rückfrage.
struct Tageswert: Codable {
    var nein = 0
    var doch = 0
    /// „Doch öffnen“ je App (Schlüssel der App).
    var proApp: [String: Int] = [:]
}

/// Laune des Gehirns: wacher, je öfter heute „Lieber nicht“ gewählt wurde.
enum Stimmung: String {
    case hellwach, wach, muede, doest

    init(_ tag: Tageswert) {
        switch tag.nein - tag.doch {
        case 2...: self = .hellwach
        case -1...1: self = .wach
        case -4 ... -2: self = .muede
        default: self = .doest
        }
    }

    var bild: String { "Gehirn-\(rawValue)" }

    var text: String {
        switch self {
        case .hellwach: "Dein Gehirn ist hellwach. Weiter so!"
        case .wach: "Dein Gehirn ist wach und passt auf."
        case .muede: "Dein Gehirn wird müde. Gönn ihm eine Pause."
        case .doest: "Dein Gehirn döst vor sich hin. Weck es mit einem Nein."
        }
    }
}

extension Speicher {
    static var heute: Date { Calendar.current.startOfDay(for: Date()) }
    static var heutigerTag: Tageswert { tage[heute] ?? Tageswert() }

    /// Zählt eine Antwort auf die Rückfrage.
    static func zaehlen(doch: Bool, app: String) {
        var alle = tage.filter { $0.key > heute.addingTimeInterval(-30 * 86400) }
        var tag = alle[heute] ?? Tageswert()
        if doch {
            tag.doch += 1
            tag.proApp[app, default: 0] += 1
        } else {
            tag.nein += 1
        }
        alle[heute] = tag
        tage = alle
    }

    /// Tage in Folge bis heute, an denen mindestens so oft „Lieber nicht“ wie „Doch öffnen“ gewählt wurde.
    static var serie: Int {
        let alle = tage, erster = seit
        var tag = heute, anzahl = 0
        while tag >= erster, (alle[tag] ?? Tageswert()).doch <= (alle[tag] ?? Tageswert()).nein {
            anzahl += 1
            tag = Calendar.current.date(byAdding: .day, value: -1, to: tag)!
        }
        return anzahl
    }
}
