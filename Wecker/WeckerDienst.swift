import DeviceActivity

/// Läuft im Hintergrund: sperrt wieder, sobald eine Freigabe abgelaufen ist.
class WeckerDienst: DeviceActivityMonitor {
    override func intervalWillEndWarning(for activity: DeviceActivityName) {
        super.intervalWillEndWarning(for: activity)
        Sperre.anwenden()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        Sperre.anwenden()
    }
}
