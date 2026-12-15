import AppKit
import SwiftUI
import TriaMenuCore

/// 0.4.7: How it works as pictures + short lines (the recipe of AMS SimCard Menu 0.4/0.4.1).
/// A part of How it works: a picture of the real screen (made by Tools/guide-pictures.py with invented values)
/// and a few short lines.
struct GuideSection: Identifiable {
    let id = UUID()
    let title: String
    /// "panel" shows guide-panel-day.png by day and guide-panel-night.png by night.
    var picture: String? = nil
    /// Numbered circles on the picture, at a place in the picture's own points.
    var marks: [GuideMark] = []
    let lines: [GuideLine]
}
struct GuideMark { let n: Int; let x: CGFloat; let y: CGFloat; init(_ n: Int, _ x: CGFloat, _ y: CGFloat) { self.n = n; self.x = x; self.y = y } }
/// One line of a part; with a number when it belongs to a numbered circle on the picture.
struct GuideLine: Identifiable { let id = UUID(); let n: Int?; let text: String }

/// The numbered circle on a picture in How it works, and before its line.
/// Black by day and white by night, with a thin ring, so it shows on any colour of a picture.
struct GuideNumber: View {
    let n: Int
    var size: CGFloat = 17
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        Text(String(n))
            .font(.system(size: size * 0.62, weight: .bold, design: .rounded))
            .foregroundStyle(dark ? Color.black : Color.white)
            .frame(width: size, height: size)
            .background(Circle().fill(dark ? Color.white : Color(white: 0.12)))
            .overlay(Circle().stroke(dark ? Color.black.opacity(0.55) : Color.white, lineWidth: 1.5))
    }
}

/// A picture of the real screen in How it works, by day or by night, with its numbered circles.
/// A click opens it bigger.
struct GuidePicture: View {
    /// The pictures are drawn at 3 pixels a point, so the bigger view stays sharp.
    static let pixelsPerPoint: CGFloat = 3

    let name: String
    let marks: [GuideMark]
    /// The widest a picture may be on the page.
    var widest: CGFloat = 418
    /// 1 = the size of the real screen. The bigger view uses up to 1.5.
    var zoom: CGFloat = 1
    var open: (() -> Void)? = nil
    @Environment(\.colorScheme) private var scheme

    static func image(_ name: String, dark: Bool) -> NSImage? {
        NSImage(named: "guide-\(name)-\(dark ? "night" : "day")")
    }

    /// The picture's size on the real screen, in points.
    static func naturalSize(_ name: String) -> CGSize? {
        guard let rep = image(name, dark: false)?.representations.first, rep.pixelsWide > 0 else { return nil }
        return CGSize(width: CGFloat(rep.pixelsWide) / pixelsPerPoint, height: CGFloat(rep.pixelsHigh) / pixelsPerPoint)
    }

    /// Room on the left for a numbered circle that sits on the picture's edge.
    static func inset(_ marks: [GuideMark]) -> CGFloat { marks.isEmpty ? 0 : 10 }

    var body: some View {
        if open != nil {
            // The screen itself says what a click does: a small capsule under the picture, on its right.
            VStack(alignment: .trailing, spacing: 4) {
                picture
                Text("Click to see it bigger")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(scheme == .dark ? Color.black : Color.white)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(Capsule().fill(scheme == .dark ? Color.white : Color(white: 0.12)))
                    .onTapGesture { open?() }
                    .accessibilityHidden(true)
            }
        } else {
            picture
        }
    }

    @ViewBuilder private var picture: some View {
        if let image = Self.image(name, dark: scheme == .dark), let natural = Self.naturalSize(name) {
            let inset = Self.inset(marks)
            let width = min(natural.width * zoom, widest - inset)
            let scale = width / natural.width
            let height = natural.height * scale
            let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
            Image(nsImage: image).resizable().interpolation(.high)
                .frame(width: width, height: height)
                .clipShape(shape)
                .overlay(shape.stroke(Color.secondary.opacity(0.35), lineWidth: 0.5))
                .overlay(alignment: .topLeading) {
                    ZStack(alignment: .topLeading) {
                        ForEach(marks, id: \.n) { mark in
                            GuideNumber(n: mark.n, size: 17 * min(max(scale, 1), 1.3)).position(x: mark.x * scale, y: mark.y * scale)
                        }
                    }
                    .frame(width: width, height: height, alignment: .topLeading)
                }
                .contentShape(shape)
                .onTapGesture { open?() }
                .onHover { inside in
                    guard open != nil else { return }
                    if inside { NSCursor.pointingHand.set() } else { NSCursor.arrow.set() }
                }
                .padding(.leading, inset)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(open == nil ? "Picture of \(name)" : "Picture of \(name). Click to see it bigger")
                .accessibilityAddTraits(open == nil ? [] : .isButton)
                .accessibilityAction { open?() }
                .accessibilityIdentifier("guidePicture-\(name)")
        }
    }
}

/// The short lines of a part: a numbered circle before a line that belongs to one on the picture, else a dash.
struct GuideLines: View {
    let lines: [GuideLine]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(lines) { line in
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    if let n = line.n {
                        GuideNumber(n: n, size: 15)
                    } else {
                        Text("\u{2022}").foregroundStyle(.secondary)
                    }
                    Text(line.text).fixedSize(horizontal: false, vertical: true)
                }
                .font(.callout)
            }
        }
    }
}

/// One part of How it works in its own window: the picture bigger, its numbered circles and its lines.
struct GuideViewerView: View {
    let section: GuideSection
    let zoom: CGFloat
    var close: () -> Void = {}
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let natural = section.picture.flatMap(GuidePicture.naturalSize) ?? CGSize(width: 400, height: 300)
        let pictureWidth = natural.width * zoom + GuidePicture.inset(section.marks)
        // A tall picture (the panel) has its lines beside it; a wide one has them under it.
        let beside = GuideZoom.linesBeside(natural)
        VStack(alignment: .leading, spacing: 10) {
            Text(section.title).font(.title3.weight(.semibold)).foregroundStyle(Palette.tomorrow(scheme))
            if beside {
                HStack(alignment: .top, spacing: 16) {
                    picture
                    GuideLines(lines: section.lines).frame(width: GuideZoom.besideWidth - 16, alignment: .leading)
                }
            } else {
                picture
                GuideLines(lines: section.lines)
            }
            HStack {
                Spacer()
                Button(action: close) {
                    Text("Done").font(.callout.weight(.medium)).foregroundStyle(Color.white)
                        .padding(.horizontal, 14).frame(height: 26)
                        .background(Palette.mainFill, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .keyboardShortcut(.cancelAction)
                .accessibilityIdentifier("guideViewerDone")
            }
        }
        .frame(width: pictureWidth + (beside ? GuideZoom.besideWidth : 0), alignment: .leading)
        .padding(16)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("guideViewer")
    }

    @ViewBuilder private var picture: some View {
        if let name = section.picture {
            GuidePicture(name: name, marks: section.marks, widest: .infinity, zoom: zoom)
        }
    }
}

/// Opens the bigger view in its own window; one such window, a new picture replaces the last one.
enum GuideViewer {
    private static var window: NSWindow?

    @MainActor
    static func show(_ section: GuideSection) {
        guard let name = section.picture, let natural = GuidePicture.naturalSize(name) else { return }
        let screen = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame.size ?? CGSize(width: 1280, height: 800)
        let view = GuideViewerView(section: section, zoom: GuideZoom.forScreen(natural: natural, lines: section.lines.count, screen: screen),
                                   close: { window?.close() })
        window?.close()
        let made = NSWindow(contentViewController: NSHostingController(rootView: view))
        made.title = "How it works"
        made.styleMask = [.titled, .closable]
        made.isReleasedWhenClosed = false
        made.center()
        window = made
        NSApp.activate(ignoringOtherApps: true)
        made.makeKeyAndOrderFront(nil)
    }
}
