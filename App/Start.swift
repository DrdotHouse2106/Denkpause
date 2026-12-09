import Charts
import FamilyControls
import SwiftUI

struct Start: View {
    @Environment(\.scenePhase) private var phase
    @State private var erlaubt = AuthorizationCenter.shared.authorizationStatus == .approved
    @State private var auswahl = Speicher.auswahl
    @State private var waehlen = false
    @State private var abgelehnt = false
    @State private var tage = Speicher.tage
    @State private var vorschlaege = Speicher.vorschlaege
    @State private var neu = ""
    @AppStorage("minuten", store: Speicher.ablage) private var minuten = 5

    private var heute: Tageswert { tage[Speicher.heute] ?? Tageswert() }

    var body: some View {
        Group {
            if erlaubt { uebersicht } else { willkommen }
        }
        .familyActivityPicker(isPresented: $waehlen, selection: $auswahl)
        .onReceive(AuthorizationCenter.shared.$authorizationStatus) { erlaubt = $0 == .approved }
        .onChange(of: auswahl) {
            Speicher.auswahl = auswahl
            Sperre.anwenden()
        }
        .onChange(of: vorschlaege) { Speicher.vorschlaege = vorschlaege }
        // Die Zählung entsteht außerhalb der App, deshalb bei jeder Rückkehr neu lesen.
        .onChange(of: phase) {
            tage = Speicher.tage
            if erlaubt { Sperre.anwenden() }
        }
    }

    private var willkommen: some View {
        VStack(spacing: 20) {
            Spacer()
            Gehirn(stimmung: .wach)
            Text("Denkpause").font(.largeTitle.bold())
            Text("Wenn du eine ablenkende App öffnest, fragt dein Gehirn kurz nach: Musst du das jetzt wirklich?")
                .multilineTextAlignment(.center)
            Spacer()
            Button("Los geht’s") {
                Task {
                    do {
                        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
                        waehlen = true
                    } catch {
                        abgelehnt = true
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            Text("Das iPhone fragt einmal nach dem Zugriff auf die Bildschirmzeit. Danach wählst du die Apps aus. Alles bleibt auf deinem Gerät.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .alert("Ohne Zugriff auf die Bildschirmzeit kann Denkpause nicht nachfragen.", isPresented: $abgelehnt) {}
    }

    private var uebersicht: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 12) {
                        Gehirn(stimmung: Stimmung(heute))
                        Text(Stimmung(heute).text).font(.headline).multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }

                Section("Heute") {
                    LabeledContent("Lieber nicht", value: "\(heute.nein)-mal")
                    LabeledContent("Doch geöffnet", value: "\(heute.doch)-mal")
                    LabeledContent("Serie", value: Speicher.serie == 1 ? "1 Tag" : "\(Speicher.serie) Tage")
                }

                Section("Letzte 7 Tage") {
                    Chart(woche, id: \.tag) { eintrag in
                        BarMark(x: .value("Tag", eintrag.tag, unit: .day), y: .value("Anzahl", eintrag.werte.nein))
                            .foregroundStyle(by: .value("Antwort", "Lieber nicht"))
                        BarMark(x: .value("Tag", eintrag.tag, unit: .day), y: .value("Anzahl", eintrag.werte.doch))
                            .foregroundStyle(by: .value("Antwort", "Doch geöffnet"))
                    }
                    .chartForegroundStyleScale(["Lieber nicht": Color("Akzent"), "Doch geöffnet": Color.gray])
                    .frame(height: 150)
                    .padding(.vertical, 8)
                }

                Section {
                    ForEach(Array(auswahl.applicationTokens), id: \.self) { app in
                        LabeledContent {
                            Text("\(heute.proApp[Sperre.schluessel(app)] ?? 0)-mal")
                        } label: {
                            Label(app)
                        }
                    }
                    Button("Apps auswählen") { waehlen = true }
                } header: {
                    Text("Hier fragt dein Gehirn nach")
                } footer: {
                    Text("\(auswahl.applicationTokens.count) Apps, \(auswahl.categoryTokens.count) Kategorien, \(auswahl.webDomainTokens.count) Webseiten. Die Zahl zeigt, wie oft du heute doch geöffnet hast.")
                }

                Section {
                    Picker("Frei nach „Doch öffnen“", selection: $minuten) {
                        ForEach([1, 5, 15, 30], id: \.self) { Text("\($0) Min.").tag($0) }
                    }
                } footer: {
                    Text("Danach fragt dein Gehirn wieder, auch wenn die App noch offen ist.")
                }

                Section("Vorschläge statt Scrollen") {
                    ForEach(vorschlaege, id: \.self) { Text($0) }
                        .onDelete { vorschlaege.remove(atOffsets: $0) }
                    TextField("Neuer Vorschlag", text: $neu)
                        .onSubmit {
                            let text = neu.trimmingCharacters(in: .whitespaces)
                            if !text.isEmpty, !vorschlaege.contains(text) { vorschlaege.append(text) }
                            neu = ""
                        }
                }
            }
            .navigationTitle("Denkpause")
        }
    }

    /// Die letzten sieben Tage, ältester zuerst.
    private var woche: [(tag: Date, werte: Tageswert)] {
        (0..<7).reversed().map { zurueck in
            let tag = Calendar.current.date(byAdding: .day, value: -zurueck, to: Speicher.heute)!
            return (tag, tage[tag] ?? Tageswert())
        }
    }
}
