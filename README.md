# Intel Mac Utilities

Für meinen Intel-iMac mit macOS Ventura wollte ich Musik steuern, den nächsten Termin sehen und auf zuletzt kopierte Inhalte zugreifen, ohne jedes Mal das Fenster zu wechseln. Die **Floating Island** bündelt diese Funktionen am oberen Bildschirmrand. In den Einstellungen lässt sich festlegen, welche Elemente erscheinen und in welcher Reihenfolge.

**[Interaktive Demo herunterladen](https://github.com/Kmds665/intel-mac-utilities-showcase/raw/refs/heads/main/Intel-Mac-Utilities-Demo.zip)** · [HTML-Quellcode ansehen](Floating-Island.html) · [SwiftUI-Beispiel](Island.swift)

Entpacke die ZIP-Datei und öffne `Floating-Island.html` per Doppelklick im Browser. Die Demo läuft offline mit Beispieldaten. Sie benötigt weder ein Konto noch macOS und greift auf keine Systemfunktionen oder persönlichen Dateien zu.

## In einer Minute ausprobieren

1. **Insel anpassen.** Öffne in den Einstellungen „Insel“. Verschiebe im Abschnitt „Seite Jetzt“ die Werkzeuge nach oben oder blende die Musik aus. Die Insel übernimmt die Änderung sofort.
2. **Zwischenablage testen.** Wähle oben in der Insel das zweite Symbol und klicke auf „Projektplan.pdf“. Der Eintrag rückt an die erste Stelle. Deine echte Zwischenablage bleibt unverändert.
3. **Schnellbefehle öffnen.** Klicke auf der Seite „Jetzt“ auf die Lupe und gib `2+3*4` oder `5 km in mi` ein.

## Was die Demo zeigt

| Bereich | Funktionen |
| --- | --- |
| Floating Island | Vier Seiten für „Jetzt“, Zwischenablage, Kalender und Downloads. Die Ansicht „Jetzt“ kombiniert Musik, Mitteilungen, den nächsten Termin, Ton, Werkzeuge und Systemwerte. |
| Bedienung | Tastenkürzel aufnehmen, Fenster wechseln und Maustasten belegen. Auf breiten Bildschirmen lässt sich die Insel an der oberen Leiste verschieben. |
| Ton und System | Audioausgabe wählen, Mikrofon einstellen und den Verlauf von CPU-, RAM- und GPU-Auslastung ansehen. |

Die 15 Einstellungsbereiche orientieren sich am Ventura-Prototyp. Die Vorschau vereint auch experimentelle Funktionen aus verschiedenen Testversionen, darunter die Super-Taste, Mausgesten und die Lautstärke pro Programm. Geräte, Berechtigungen und Systemaktionen sind simuliert. Ein Neuladen setzt die Demo zurück.

## Technischer Einblick

Die Browserdemo verwendet HTML, CSS und JavaScript in einer einzigen Datei. Die beiden Swift-Dateien zeigen einen ausführbaren Ausschnitt der nativen App für macOS 13 oder neuer.

- [Island.swift](Island.swift) verbindet die kompakte Leiste, den Equalizer und die aufgeklappte Musikkarte mit einem simulierten Wiedergabemodell.
- [IslandPlacement.swift](IslandPlacement.swift) begrenzt die Position auf die sichtbare Bildschirmfläche und unterscheidet einen Klick von einer Ziehbewegung.

<details>
<summary>SwiftUI-Beispiel auf dem Mac starten</summary>

Im Projektordner mit installierten Xcode Command Line Tools ausführen.

~~~sh
swiftc -parse-as-library Island.swift IslandPlacement.swift -o IslandPreview
./IslandPreview
~~~

Das Beispiel zeigt die Musiksteuerung in einem eigenen Fenster. Die drei Beispieltitel laufen ohne Ton.

</details>

## Grundlage und Umsetzung

Intel Mac Utilities ist eine inoffizielle Anpassung von [Vorssaint Utils 3.4.4](https://github.com/vorssaint/vorssaint-utils/tree/d9c7f4a77e809405facd4d71289ec58a29e46380) für meinen Intel-Mac. Ich habe die Funktionen ausgewählt und die Testversion auf meinem iMac erprobt. KI-Werkzeuge haben die Anpassungen und die Browserdemo programmiert.

[Lizenz · GPL-3.0-or-later](LICENSE)
