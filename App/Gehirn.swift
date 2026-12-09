import SwiftUI

/// Das Maskottchen: wippt munter oder schaukelt beim Dösen ganz langsam.
struct Gehirn: View {
    let stimmung: Stimmung
    @State private var oben = false

    var body: some View {
        Image(stimmung.bild)
            .resizable()
            .scaledToFit()
            .frame(height: 180)
            .offset(y: oben ? -6 : 6)
            .animation(.easeInOut(duration: stimmung == .doest ? 3 : 1.2).repeatForever(), value: oben)
            .onAppear { oben = true }
            .accessibilityHidden(true)
    }
}
