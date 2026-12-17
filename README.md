# Floating Island · Musikansicht für macOS

![Die Insel klappt auf, pausiert die Wiedergabe und wechselt zwischen drei Beispieltiteln.](preview.gif)

Wie lässt sich Musik steuern, wenn am oberen Bildschirmrand nur wenig Platz ist? Die kompakte Insel zeigt Cover und Equalizer. Ein Klick öffnet die Musikansicht mit Zeitleiste und Wiedergabesteuerung.

Diese Arbeitsprobe zeigt einen Ausschnitt aus dem Projekt **Intel Mac Utilities** für macOS Ventura. Die SwiftUI-Komponenten für die kompakte Ansicht, die Form, den Equalizer und die Musikkarte stammen aus dem Ventura-Prototyp. Die Vorschau stellt sie in einem eigenen Fenster dar. Drei fiktive Musiktitel ersetzen den Zugriff auf laufende Apps.

## Ausprobieren

Auf einem Mac ab macOS 13 mit installierten Xcode Command Line Tools den Projektordner im Terminal öffnen und diese Befehle ausführen.

```sh
swiftc -parse-as-library Island.swift IslandPlacement.swift -o IslandPreview
./IslandPreview
```

Die Insel anklicken, die Wiedergabe pausieren, die Zeitleiste verschieben oder den Titel wechseln. Die Zeit läuft simuliert, es wird kein Ton abgespielt. Die Animation berücksichtigt „Bewegung reduzieren“.

## Aufbau

- [Island.swift](Island.swift) verbindet die Originalansichten mit einem simulierten Wiedergabemodell. Die Vorschau verwendet keine Medienbibliothek und braucht keine Sonderberechtigungen.
- [IslandPlacement.swift](IslandPlacement.swift) enthält die separate Positionierungslogik der Desktop-App. Sie begrenzt die Insel auf den sichtbaren Bildschirmbereich und unterscheidet einen Klick von einer Ziehbewegung. Die Fenstervorschau installiert kein systemweites Overlay.

## Herkunft und Lizenz

Das Intel-Projekt baut auf [Vorssaint Utils 3.4.4](https://github.com/vorssaint/vorssaint-utils/tree/d9c7f4a77e809405facd4d71289ec58a29e46380) auf. Diese eigenständige Arbeitsprobe ist eine inoffizielle Anpassung. Die Anpassungen wurden vollständig mit KI umgesetzt. Dazu gehören die isolierten Musikansichten, das Demofenster, die Beispieldaten und die simulierte Wiedergabe. Der Quellcode steht unter [GPL-3.0-or-later](LICENSE).
