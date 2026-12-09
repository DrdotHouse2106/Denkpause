# Denkpause

iPhone-App, die beim Öffnen ablenkender Apps kurz nachfragt: „Musst du das jetzt wirklich?“ Ein Gehirn als Maskottchen wird wacher, je öfter man Nein sagt, und döst weg, wenn man viel öffnet.

Stand: erste Version (0.1.0), **noch nicht übersetzt und nicht am Gerät getestet**.

## So funktioniert es

1. App installieren, einmal den Zugriff auf die Bildschirmzeit erlauben, Apps anhaken. Kein Kurzbefehl nötig.
2. Beim Öffnen einer gewählten App erscheint die Rückfrage mit dem Gehirn, der Zahl der heutigen Öffnungen und einem eigenen Vorschlag („Wie wäre es stattdessen: 10 Seiten lesen?“).
3. „Lieber nicht“ schließt die App. „Doch öffnen“ gibt sie für 1, 5, 15 oder 30 Minuten frei, danach fragt das Gehirn wieder.
4. In Denkpause selbst: Stimmung des Gehirns, Zählung von heute, Serie in Tagen, letzte 7 Tage, eigene Vorschläge.

Alle Daten bleiben auf dem Gerät. Die App erfährt nicht, wie lange welche App genutzt wird; gezählt werden nur die Antworten auf die Rückfrage.

## Aufbau

| Ordner | Inhalt |
|---|---|
| `App/` | Oberfläche: Willkommen, Übersicht, Einstellungen |
| `Gemeinsam/` | Ablage (App-Gruppe), Zählung, Sperren und Freigeben |
| `Sperrbild/` | Erweiterung: die Rückfrage-Seite (Aufbau gibt Apple vor: Bild, Titel, Text, zwei Knöpfe) |
| `Sperrknopf/` | Erweiterung: reagiert auf die beiden Knöpfe |
| `Wecker/` | Erweiterung: sperrt nach Ablauf der Freigabe wieder |
| `Bilder/` | Gehirn in vier Stimmungen, Akzentfarbe |
| `grafik/` | Quelle der Bilder: `python3 grafik/gehirn.py` zeichnet die SVG, `node grafik/bilder.js grafik <Ziel>` macht PNG daraus |

## Bauen

Das Xcode-Projekt entsteht mit [XcodeGen](https://github.com/yonaskolb/XcodeGen): `xcodegen` im Repo-Ordner, dann `Denkpause.xcodeproj` öffnen. Der GitHub-Ablauf „Bauen“ prüft bei jedem Push, ob die App übersetzt (Mac-Rechner kosten im privaten Repo Minuten).

## Einrichtung bei Apple

Kennungen: `de.drdothouse.Denkpause`, dazu `.Sperrbild`, `.Sperrknopf` und `.Wecker`. App-Gruppe: `group.de.drdothouse.Denkpause`.

1. **Am eigenen iPhone testen (geht sofort):** Projekt auf dem Mac in Xcode öffnen, Team wählen, auf das iPhone spielen. Dafür reicht die Berechtigung „Family Controls (Development)“. Im Simulator funktioniert das Sperren nicht.
2. **Freigabe für TestFlight und App Store beantragen:** Der Kontoinhaber stellt den Antrag „Family Controls (Distribution)“ unter <https://developer.apple.com/contact/request/family-controls-distribution>, für die App und die drei Erweiterungen. Ohne diese Freigabe lässt sich kein Build verteilen.
3. **App Store Connect:** Der Name „Denkpause“ allein ist im App Store schon vergeben (Stand 09.12.2026). Der Eintrag braucht einen Zusatz, z. B. „Denkpause – erst fragen“; auf dem Home-Bildschirm heißt die App trotzdem „Denkpause“.
4. Danach den TestFlight-Ablauf ergänzen (Vorlage: Ohrregal, zusätzlich die drei Erweiterungen signieren).

## Bekannte Grenzen

- Die Rückfrage-Seite lässt sich nicht frei gestalten und nicht animieren.
- Apple erlaubt Zeitpläne erst ab 15 Minuten. Kürzere Freigaben laufen über die Vorwarnung des Zeitplans (`Gemeinsam/Sperre.swift`); ob das zuverlässig klingelt, muss der Test am Gerät zeigen.
- Ist eine ganze Kategorie gewählt, gilt „Doch öffnen“ für die ganze Kategorie.
