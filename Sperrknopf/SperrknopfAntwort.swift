import ManagedSettings

/// Reagiert auf die Knöpfe der Rückfrage: „Lieber nicht“ schließt die App, „Doch öffnen“ gibt sie auf Zeit frei.
class SperrknopfAntwort: ShieldActionDelegate {
    override func handle(action: ShieldAction, for application: ApplicationToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(antwort(action, Sperre.schluessel(application)))
    }

    override func handle(action: ShieldAction, for webDomain: WebDomainToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(antwort(action, Sperre.schluessel(webDomain)))
    }

    override func handle(action: ShieldAction, for category: ActivityCategoryToken, completionHandler: @escaping (ShieldActionResponse) -> Void) {
        completionHandler(antwort(action, Sperre.schluessel(category)))
    }

    private func antwort(_ knopf: ShieldAction, _ schluessel: String) -> ShieldActionResponse {
        let doch = knopf == .secondaryButtonPressed
        Speicher.zaehlen(doch: doch, app: schluessel)
        guard doch else { return .close }
        Sperre.freigeben(schluessel)
        return .none
    }
}
