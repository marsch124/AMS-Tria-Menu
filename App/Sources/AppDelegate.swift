import AppKit
import ServiceManagement
import SwiftUI
import TriaMenuCore

@main
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var model: AppModel?
    private var status: StatusItemController?
    private var settingsWindow: NSWindow?
    private var stopSignal: DispatchSourceSignal?

    private static let refreshName = Notification.Name("com.schabbauer.AMSTriaMenu.refresh")

    /// Tells the running copy something, then quits. A moment for the message to leave: quitting at once lost it.
    private func tellRunningCopy(_ name: Notification.Name, _ word: String?) {
        DistributedNotificationCenter.default().postNotificationName(name, object: word, userInfo: nil, deliverImmediately: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { NSApp.terminate(nil) }
    }

    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let arguments = CommandLine.arguments
        // For checks: pictures of every screen with invented values, by day and by night.
        if let index = arguments.firstIndex(of: "--snapshots"), index + 1 < arguments.count {
            // 0.4.7: "--scale 3" makes the pictures for the guide (3 pixels a point); the default is 2.
            var scale: CGFloat = 2
            if let at = arguments.firstIndex(of: "--scale"), at + 1 < arguments.count, let value = Double(arguments[at + 1]) { scale = CGFloat(value) }
            Snapshots.write(to: URL(fileURLWithPath: arguments[index + 1]), scale: scale)
            NSApp.terminate(nil)
            return
        }
        // For checks (0.4.7): prints every picture of How it works that is missing from the app, then quits. Nothing printed = all there.
        if arguments.contains("--guide-check") {
            for section in Guide.howItWorks {
                guard let name = section.picture else { continue }
                for dark in [false, true] where GuidePicture.image(name, dark: dark) == nil { print("missing: \(name) \(dark ? "night" : "day")") }
            }
            print("guide parts: \(Guide.howItWorks.count), with a picture: \(Guide.howItWorks.filter { $0.picture != nil }.count)")
            NSApp.terminate(nil)
            return
        }
        // For checks: prints what the app reads right now (the note, the Board), then quits. Opens nothing.
        if arguments.contains("--read") {
            UserDefaults.standard.register(defaults: [:])
            print(AppModel.readout())
            Diary.finish()
            NSApp.terminate(nil)
            return
        }
        // For checks: prints the clickable titles of the right-click menu, then quits (0.4.3).
        if arguments.contains("--right-menu-items") {
            print(StatusItemController.rightMenuTitles.joined(separator: "\n"))
            NSApp.terminate(nil)
            return
        }
        // For checks: tells the running copy to refresh now, then quits.
        if arguments.contains("--refresh") {
            tellRunningCopy(Self.refreshName, nil)
            return
        }
        // Switches "Open at login" on or off from outside, then quits: "--open-at-login on". "status" only looks.
        if let index = arguments.firstIndex(of: "--open-at-login"), index + 1 < arguments.count {
            if arguments[index + 1] == "on" {
                try? SMAppService.mainApp.register()
                UserDefaults.standard.set(true, forKey: LoginItem.wantedKey)
                KeeperJob.writeFile()
            } else if arguments[index + 1] == "off" {
                try? SMAppService.mainApp.unregister()
                UserDefaults.standard.set(false, forKey: LoginItem.wantedKey)
                KeeperJob.remove()
            }
            print("open at login:", SMAppService.mainApp.status == .enabled ? "on" : "off",
                  "· asked for:", UserDefaults.standard.object(forKey: LoginItem.wantedKey) as? Bool ?? "never said",
                  "·", KeeperJob.stateLine())
            NSApp.terminate(nil)
            return
        }
        if KeeperJob.mustQuitForEarlierCopy() {
            NSApp.terminate(nil)
            return
        }
        var keeperNote = ""
        if Keeper.handsOver(wanted: KeeperJob.wanted, openedByKeeper: KeeperJob.openedByKeeper,
                            plain: KeeperJob.plain, inApplications: KeeperJob.inApplications) {
            if KeeperJob.handOver() {
                Diary.note("Opened by hand or by the Mac's login list; handed over to the keeper")
                Diary.finish()
                NSApp.terminate(nil)
                return
            }
            keeperNote = "; the keeper did not answer in 3 s, carrying on without it"
        } else if KeeperJob.openedByKeeper {
            KeeperJob.writeFile()
        }
        // A polite stop from outside ends the app cleanly, so the keeper does not open it again.
        signal(SIGTERM, SIG_IGN)
        let stop = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        stop.setEventHandler { NSApp.terminate(nil) }
        stop.resume()
        stopSignal = stop

        let model = AppModel()
        self.model = model
        Diary.note("Started \(AppInfo.version) (\(AppInfo.build)); "
                   + (KeeperJob.openedByKeeper ? "opened by the keeper" : "opened by hand or by the Mac's login list") + keeperNote + "; "
                   + LoginItem.checkAtStart() + "; " + KeeperJob.stateLine())
        status = StatusItemController(model: model, openSettings: { [weak self] in self?.openSettings() })

        let center = DistributedNotificationCenter.default()
        center.addObserver(self, selector: #selector(showSettings),
                           name: Notification.Name("com.schabbauer.AMSTriaMenu.openSettings"), object: nil)
        // For checks: the same as a right-click on the wave.
        // For checks: the right-click menu, closed again by itself after four seconds (0.4.3).
        center.addObserver(self, selector: #selector(showRightMenu),
                           name: Notification.Name("com.schabbauer.AMSTriaMenu.showRightMenu"), object: nil)
        center.addObserver(self, selector: #selector(peek),
                           name: Notification.Name("com.schabbauer.AMSTriaMenu.peek"), object: nil)
        center.addObserver(self, selector: #selector(refresh), name: Self.refreshName, object: nil)
        // For checks: the same as a click on the first session row in the panel.
        center.addObserver(self, selector: #selector(openFirst),
                           name: Notification.Name("com.schabbauer.AMSTriaMenu.openFirstSession"), object: nil)
    }

    @objc private func showSettings(_ notification: Notification) {
        let word = notification.object as? String ?? ""
        openSettings(tab: SettingsView.Tab(rawValue: word) ?? .settings, atEnd: word == "end")
    }
    @objc private func peek() { status?.peek() }
    @objc private func showRightMenu() { status?.showMenuForCheck() }
    @objc private func refresh() { model?.refreshNow() }
    @objc private func openFirst() { model?.openTriathlon(model?.note?.sessions.first) }

    private func openSettings(tab: SettingsView.Tab = .settings, atEnd: Bool = false) {
        guard let model else { return }
        let content = NSHostingController(rootView: SettingsView(model: model, close: { [weak self] in
            self?.settingsWindow?.close()
        }, startTab: tab, atEnd: atEnd))
        if let settingsWindow {
            settingsWindow.contentViewController = content
        } else {
            let window = NSWindow(contentViewController: content)
            window.title = "Settings"
            window.styleMask = [.titled, .closable]
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
        settingsWindow?.orderFrontRegardless()
    }
}

/// Pictures of every screen with invented values, for looking them over without the real menu bar.
enum Snapshots {
    nonisolated(unsafe) private static var scale: CGFloat = 2
    @MainActor
    static func write(to folder: URL, scale: CGFloat = 2) {
        Self.scale = scale
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for (scheme, tag) in [(ColorScheme.light, "day"), (ColorScheme.dark, "night")] {
            let back = scheme == .dark ? Color(white: 0.16) : Color(white: 0.96)
            let panels: [(String, AppModel)] = [
                ("panel-todo", .sample(.toDo)),
                ("panel-done", .sample(.allDone)),
                ("panel-rest", .sample(.rest)),
                ("panel-missed", .sample(.missed)),
                ("panel-long", .sample(.long)),
                ("panel-no-note", .sample(.noNote)),
                ("panel-no-body", .sample(.noBody)),
                ("panel-waiting", .sample(.waiting)),
            ]
            for (name, model) in panels {
                save(PanelView(model: model).background(back).environment(\.colorScheme, scheme),
                     folder.appendingPathComponent("\(name)-\(tag).png"))
            }
            for (tab, name) in [(SettingsView.Tab.settings, "settings"), (.guide, "settings-guide"), (.news, "settings-news")] {
                save(SettingsView(model: .sample(.toDo), scrolls: false, startTab: tab).background(back).environment(\.colorScheme, scheme),
                     folder.appendingPathComponent("\(name)-\(tag).png"))
            }
            save(SettingsView(model: .sample(.toDo), scrolls: false, startTab: .guide).frame(height: 3600).background(back)
                    .environment(\.colorScheme, scheme), folder.appendingPathComponent("settings-guide-whole-\(tag).png"))
            save(SettingsView(model: .sample(.toDo), scrolls: false, startTab: .news).frame(height: 900).background(back)
                    .environment(\.colorScheme, scheme), folder.appendingPathComponent("settings-news-whole-\(tag).png"))
            if let part = Guide.howItWorks.first(where: { $0.picture == "panel" }) {
                save(GuideViewerView(section: part, zoom: 1.4).background(back).environment(\.colorScheme, scheme),
                     folder.appendingPathComponent("guide-viewer-\(tag).png"))
            }
            let dark = scheme == .dark
            save(HStack(spacing: 18) {
                Image(nsImage: settled(StatusItemController.image(look: .green), dark: dark))
                Image(nsImage: settled(StatusItemController.image(look: .grey), dark: dark))
                Image(nsImage: settled(StatusItemController.image(look: .needsYou), dark: dark))
                Image(nsImage: settled(StatusItemController.image(look: .green, roll: 0.45), dark: dark))
                Image(nsImage: settled(StatusItemController.image(look: .green, peek: ("Run 45 min", "62")), dark: dark))
                Image(nsImage: settled(StatusItemController.image(look: .green, peek: ("Rest day", "\u{2013}")), dark: dark))
            }
            .padding(.horizontal, 12).padding(.vertical, 4)
            .background(dark ? Color(white: 0.2) : Color(white: 0.88)), folder.appendingPathComponent("menubar-\(tag).png"))
        }
        save(Image(nsImage: TileArt.image(size: 256)), folder.appendingPathComponent("tile-256.png"))
    }

    private static func settled(_ image: NSImage, dark: Bool) -> NSImage {
        let out = NSImage(size: image.size)
        NSAppearance(named: dark ? .darkAqua : .aqua)?.performAsCurrentDrawingAppearance {
            guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(image.size.width * 4),
                                             pixelsHigh: Int(image.size.height * 4), bitsPerSample: 8, samplesPerPixel: 4,
                                             hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
                                             bytesPerRow: 0, bitsPerPixel: 0) else { return }
            rep.size = image.size
            guard let context = NSGraphicsContext(bitmapImageRep: rep) else { return }
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = context
            image.draw(in: NSRect(origin: .zero, size: image.size))
            NSGraphicsContext.restoreGraphicsState()
            out.addRepresentation(rep)
        }
        return out
    }

    @MainActor
    private static func save<V: View>(_ view: V, _ url: URL) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let image = renderer.nsImage, let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff), let png = bitmap.representation(using: .png, properties: [:]) else { return }
        try? png.write(to: url)
    }
}
