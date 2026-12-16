// SPDX-License-Identifier: GPL-3.0-or-later
// Portfolio adaptation, 2026-12-16. Selected VenturaPrototype views with simulated playback.
import AppKit
import SwiftUI

struct IslandPlaybackTime {
    var start = Date()
    var offset = 0.0
    let duration = 210.0
    func position(at date: Date, playing: Bool) -> Double {
        let seconds = offset + (playing ? max(0, date.timeIntervalSince(start)) : 0)
        return seconds.truncatingRemainder(dividingBy: duration)
    }
}

final class IslandController: ObservableObject {
    @Published var expanded = false
    func open() { expanded = true }
}

final class IslandMusic: ObservableObject {
    enum Action { case previous, toggle, next }
    struct Artwork { let image: NSImage; let tint: NSColor? }
    let enabled = true, canSeek = true, canControl = true
    let canSkipNext = true, canSkipPrevious = true, canShowSource = true
    let artist = "Studio Demo", album = "Offline", status = ""
    let tracks = ["Blue Hour", "Coastline", "Afterglow"]
    @Published var index = 0
    @Published var isPlaying = true
    @Published var time: IslandPlaybackTime? = IslandPlaybackTime()
    var title: String { tracks[index] }
    private let covers = [NSColor.systemTeal, .systemOrange, .systemPink].map { tint in
        Artwork(image: NSImage(size: NSSize(width: 128, height: 128), flipped: false) { rect in
            NSGradient(starting: tint, ending: .black)?.draw(in: rect, angle: -45)
            NSColor.white.withAlphaComponent(0.7).setStroke()
            for i in 0..<8 {
                NSBezierPath(ovalIn: NSRect(x: 4+i*8, y: 22+i*4, width: 60, height: 60)).stroke()
            }
            return true
        }, tint: tint)
    }
    var artwork: Artwork? { covers[index] }
    func seek(to seconds: Double) {
        time = IslandPlaybackTime(offset: min(209.999, max(0, seconds)))
    }
    func send(_ action: Action) {
        switch action {
        case .toggle:
            seek(to: time?.position(at: Date(), playing: isPlaying) ?? 0)
            isPlaying.toggle()
        case .previous, .next:
            index = (index + (action == .next ? 1 : -1) + tracks.count) % tracks.count
            seek(to: 0)
        }
    }
}

@main
struct IslandPreview: App {
    @StateObject private var controller = IslandController()
    @StateObject private var music = IslandMusic()
    @Namespace private var transition
    var body: some Scene {
        WindowGroup("Floating Island · Vorschau") {
            VStack(spacing: 0) {
                if controller.expanded {
                    VStack {
                        Button("Einklappen") { controller.expanded = false }
                        MusicCard(music: music) { music.send(.next) }
                    }.padding(14).frame(width: 410)
                    .background(IslandBackground(radius: 24).islandMatched("shape"))
                } else {
                    IslandCompactView(controller: controller, music: music)
                }
                Spacer()
                Text("Simulation · Ohne Audio oder Systemzugriff").foregroundStyle(.secondary).padding()
            }
            .environment(\.islandNamespace, transition)
            .animation(IslandStyle.reduceMotion ? nil : .spring(response: 0.44, dampingFraction: 0.82), value: controller.expanded)
            .frame(width: 510, height: 280)
            .background(LinearGradient(colors: [.indigo, .teal.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing))
            .preferredColorScheme(.dark)
        }.windowResizability(.contentSize)
    }
}
enum IslandStyle {
    static let width: CGFloat = 440
    static let islandRadius: CGFloat = 28
    static let cardRadius: CGFloat = 18
    static let rowRadius: CGFloat = 12
    static let smallButton: CGFloat = 26
    static let button: CGFloat = 30
    static let playButton: CGFloat = 36
    static let meta: CGFloat = 11
    static let text: CGFloat = 12.5
    static let title: CGFloat = 14.5
    static let number: CGFloat = 20
    static let fill = 0.07
    static let buttonFill = 0.10
    static let selectedFill = 0.14
    static let inner: CGFloat = 6
    static let gap: CGFloat = 10
    static let edge: CGFloat = 14
    static let compactSize = CGSize(width: 236, height: 32)
    /// Spring values follow the original (open 0.44 s with a slight overshoot,
    /// close 0.3 s without), expressed with macOS 13 animations.
    static let openDuration = 0.44
    static let closeDuration = 0.3
    static var reduceMotion: Bool { NSWorkspace.shared.accessibilityDisplayShouldReduceMotion }
    static var pageAnimation: Animation? { reduceMotion ? nil : .easeInOut(duration: 0.2) }
}
struct IslandShape: Shape {
    var radius: CGFloat
    func path(in rect: CGRect) -> Path {
        let r = min(radius, rect.height / 2, rect.width / 2)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        path.addArc(center: CGPoint(x: rect.maxX - r, y: rect.maxY - r), radius: r, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        path.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        path.addArc(center: CGPoint(x: rect.minX + r, y: rect.maxY - r), radius: r, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        path.closeSubpath()
        return path
    }
}

private struct IslandNamespaceKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

extension EnvironmentValues {
    /// Lets the cover and the island shape glide between strip and island.
    var islandNamespace: Namespace.ID? {
        get { self[IslandNamespaceKey.self] }
        set { self[IslandNamespaceKey.self] = newValue }
    }
}

private struct IslandMatched: ViewModifier {
    @Environment(\.islandNamespace) private var namespace
    let id: String
    func body(content: Content) -> some View {
        if let namespace = namespace { content.matchedGeometryEffect(id: id, in: namespace) } else { content }
    }
}

extension View {
    fileprivate func islandMatched(_ id: String) -> some View { modifier(IslandMatched(id: id)) }
}
private struct IslandBackground: View {
    @Environment(\.colorScheme) private var scheme
    var radius: CGFloat
    var floating = false
    private var fill: Color { scheme == .dark ? Color.black : Color(nsColor: .windowBackgroundColor) }
    private var contour: Color { scheme == .dark ? Color.white.opacity(0.09) : Color.black.opacity(0.12) }
    var body: some View {
        if floating {
            RoundedRectangle(cornerRadius: radius, style: .continuous).fill(fill)
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(contour, lineWidth: 1))
        } else {
            IslandShape(radius: radius).fill(fill)
                .overlay(IslandShape(radius: radius).stroke(contour, lineWidth: 1))
        }
    }
}
private struct HoverLift<Content: View>: View {
    let content: Content
    @State private var hovering = false
    var body: some View {
        content
            .scaleEffect(hovering && !IslandStyle.reduceMotion ? 1.06 : 1)
            .animation(IslandStyle.reduceMotion ? nil : .easeOut(duration: 0.12), value: hovering)
            .onHover { hovering = $0 }
    }
}

private struct BareIconButtonStyle: ButtonStyle {
    var size: CGFloat = IslandStyle.button
    var iconScale: CGFloat = 0.55
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        HoverLift(content: configuration.label
            .font(.system(size: size * iconScale, weight: .semibold))
            .frame(width: size, height: size)
            .background(Circle().fill(Color.primary.opacity(configuration.isPressed ? IslandStyle.selectedFill : 0)))
            .opacity(isEnabled ? 1 : 0.35)
            .contentShape(Circle()))
    }
}

struct IslandCompactView: View {
    @ObservedObject var controller: IslandController
    @ObservedObject var music: IslandMusic

    var body: some View {
        Button(action: { controller.open() }) {
            HStack(spacing: 10) {
                if music.enabled {
                    CoverView(music: music, size: 20, radius: 5).islandMatched("cover")
                    Spacer(minLength: 8)
                    Equalizer(playing: music.isPlaying, tint: tint)
                }
            }
            .font(.system(size: IslandStyle.text, weight: .medium))
            .padding(.leading, 8).padding(.trailing, 12)
            .frame(width: IslandStyle.compactSize.width, height: IslandStyle.compactSize.height)
            .background(IslandBackground(radius: 16).islandMatched("shape"))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("Insel öffnen")
    }

    private var tint: Color { music.artwork?.tint.map { Color(nsColor: $0) } ?? Color.orange }
}

enum IslandFormat {
    /// Song positions: "3:07", over an hour "1:02:03".
    static func position(_ value: Double) -> String {
        let seconds = max(0, Int(value.isFinite ? value.rounded(.down) : 0))
        if seconds >= 3600 { return String(format: "%d:%02d:%02d", seconds / 3600, (seconds / 60) % 60, seconds % 60) }
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
private struct CoverView: View {
    @ObservedObject var music: IslandMusic
    var size: CGFloat
    var radius: CGFloat
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Color.black)
            if let artwork = music.artwork {
                Image(nsImage: artwork.image).resizable().aspectRatio(contentMode: .fill)
                    .transition(.opacity)
            } else {
                Image(systemName: "music.note").font(.system(size: size * 0.4, weight: .semibold)).foregroundColor(.white.opacity(0.7))
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .animation(IslandStyle.reduceMotion ? nil : .easeInOut(duration: 0.35), value: music.artwork?.image)
    }

}

/// Four bars; they move in small steps only while music plays.
private struct Equalizer: View {
    let playing: Bool
    let tint: Color
    var body: some View {
        if playing && !IslandStyle.reduceMotion {
            TimelineView(.periodic(from: .now, by: 0.3)) { context in
                bars(seed: context.date.timeIntervalSinceReferenceDate)
            }
        } else {
            bars(seed: nil)
        }
    }
    private func bars(seed: Double?) -> some View {
        HStack(alignment: .center, spacing: 2) {
            ForEach(0..<4, id: \.self) { index in
                Capsule().fill(tint)
                    .frame(width: 3, height: height(index, seed))
                    .animation(.easeInOut(duration: 0.3), value: seed)
            }
        }
        .frame(height: 14)
    }
    private func height(_ index: Int, _ seed: Double?) -> CGFloat {
        guard let seed = seed else { return [6, 10, 8, 5][index] }
        let value = abs(sin(seed * 2.1 + Double(index) * 1.7)) * 0.75 + 0.25
        return CGFloat(14 * value)
    }
}

private struct MusicCard: View {
    @ObservedObject var music: IslandMusic
    /// Cover and title advance the simulated playlist.
    let showSource: () -> Void
    @State private var dragPosition: Double?

    private var tint: Color { music.artwork?.tint.map { Color(nsColor: $0) } ?? Color.primary }
    private var subtitle: String { [music.artist, music.album].filter { !$0.isEmpty }.joined(separator: " · ") }
    private var sourceHelp: String {
        "Nächster Beispieltitel"
    }

    var body: some View {
        HStack(alignment: .center, spacing: IslandStyle.edge) {
            Button(action: showSource) {
                CoverView(music: music, size: 76, radius: 14)
                    .islandMatched("cover")
                    .shadow(color: Color.black.opacity(0.35), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
            .disabled(!music.canShowSource)
            .help(sourceHelp)
            VStack(alignment: .leading, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Button(action: showSource) {
                        Text(music.title).font(.system(size: IslandStyle.title, weight: .semibold)).lineLimit(1)
                    }
                    .buttonStyle(.plain)
                    .disabled(!music.canShowSource)
                    .help(sourceHelp)
                    Spacer(minLength: 4)
                    Text("Demo").font(.caption)
                }
                if !subtitle.isEmpty { Text(subtitle).font(.system(size: IslandStyle.text)).foregroundColor(.secondary).lineLimit(1) }
                if !music.status.isEmpty {
                    Text(music.status).font(.system(size: IslandStyle.meta)).foregroundColor(.orange).lineLimit(1).help(music.status)
                }
                if let time = music.time { progress(time).padding(.top, 6) }
                controls.padding(.top, music.time == nil ? 6 : 2)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: IslandStyle.cardRadius, style: .continuous).fill(Color.primary.opacity(IslandStyle.fill))
                if let glow = music.artwork?.tint {
                    RadialGradient(colors: [Color(nsColor: glow).opacity(0.28), .clear], center: .leading, startRadius: 10, endRadius: 260)
                        .clipShape(RoundedRectangle(cornerRadius: IslandStyle.cardRadius, style: .continuous))
                }
            }
        )
        .animation(IslandStyle.reduceMotion ? nil : .easeInOut(duration: 0.6), value: music.artwork?.image)
    }

    @ViewBuilder private func progress(_ time: IslandPlaybackTime) -> some View {
        if music.isPlaying && dragPosition == nil {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                bar(time, position: time.position(at: context.date, playing: true))
            }
        } else {
            bar(time, position: dragPosition ?? time.position(at: Date(), playing: false))
        }
    }

    private func bar(_ time: IslandPlaybackTime, position: Double) -> some View {
        HStack(spacing: 8) {
            Text(IslandFormat.position(position)).frame(width: 36, alignment: .leading)
            GeometryReader { proxy in
                let fraction = time.duration > 0 ? min(1, max(0, position / time.duration)) : 0
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(IslandStyle.selectedFill))
                    Capsule().fill(tint).frame(width: proxy.size.width * fraction)
                }
                .frame(height: 4)
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        guard music.canSeek, proxy.size.width > 0 else { return }
                        dragPosition = min(1, max(0, value.location.x / proxy.size.width)) * time.duration
                    }
                    .onEnded { _ in
                        if let target = dragPosition { music.seek(to: target) }
                        dragPosition = nil
                    })
            }
            .frame(height: 12)
            .help(music.canSeek ? "Zum Spulen ziehen" : "")
            Text("-" + IslandFormat.position(max(0, time.duration - position))).frame(width: 40, alignment: .trailing)
        }
        .font(.system(size: 10.5).monospacedDigit())
        .foregroundColor(.secondary)
    }

    private var controls: some View {
        HStack(spacing: 18) {
            Spacer(minLength: 0)
            if music.canSkipPrevious {
                Button(action: { music.send(.previous) }) { Image(systemName: "backward.fill") }
                    .buttonStyle(BareIconButtonStyle()).help("Zurück")
            }
            Button(action: { music.send(.toggle) }) { Image(systemName: music.isPlaying ? "pause.fill" : "play.fill") }
                .buttonStyle(BareIconButtonStyle(size: IslandStyle.playButton, iconScale: 0.6)).help(music.isPlaying ? "Pause" : "Abspielen")
            if music.canSkipNext {
                Button(action: { music.send(.next) }) { Image(systemName: "forward.fill") }
                    .buttonStyle(BareIconButtonStyle()).help("Weiter")
            }
            Spacer(minLength: 0)
        }
        .disabled(!music.canControl)
    }
}
