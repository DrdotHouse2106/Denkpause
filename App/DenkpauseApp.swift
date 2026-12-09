import SwiftUI

@main
struct DenkpauseApp: App {
    init() {
        // Ersten Tag der Nutzung merken, ab dann zählt die Serie.
        if Speicher.ablage.object(forKey: "seit") == nil { Speicher.seit = Speicher.heute }
    }

    var body: some Scene {
        WindowGroup { Start().tint(Color("Akzent")) }
    }
}
