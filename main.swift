import AppKit
import IOKit.pwr_mgt
import ServiceManagement

/// Holds the same power assertion as `caffeinate -d`.
/// macOS releases it automatically if the app quits or crashes.
final class DisplayAwake {
    private var id: IOPMAssertionID?
    var isOn: Bool { id != nil }

    func toggle() {
        if let current = id {
            IOPMAssertionRelease(current)
            id = nil
        } else {
            var new = IOPMAssertionID(0)
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Stay Awake is keeping the display on" as CFString, &new)
            if result == kIOReturnSuccess { id = new } else { NSSound.beep() }
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let awake = DisplayAwake()
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        refresh()
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            toggle()
        }
    }

    @objc private func toggle() {
        awake.toggle()
        refresh()
    }

    private func refresh() {
        let label = awake.isOn ? "Stay Awake: on" : "Stay Awake: off"
        item.button?.image = NSImage(
            systemSymbolName: awake.isOn ? "cup.and.saucer.fill" : "cup.and.saucer",
            accessibilityDescription: label)
        item.button?.toolTip = label
        item.button?.setAccessibilityLabel(label)
    }

    private func showMenu() {
        let menu = NSMenu()
        let keep = menu.addItem(withTitle: "Keep Display On", action: #selector(toggle), keyEquivalent: "")
        keep.target = self
        keep.state = awake.isOn ? .on : .off
        let login = menu.addItem(withTitle: "Open at Login", action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit Stay Awake", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        // Attach only while open, so a left click keeps toggling.
        item.menu = menu
        item.button?.performClick(nil)
        item.menu = nil
    }

    @objc private func toggleLogin() {
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
        } catch {
            NSApp.activate()
            NSAlert(error: error).runModal()
        }
    }
}

MainActor.assumeIsolated {
    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    // `delegate` is a weak reference, so keep it alive for the whole run.
    withExtendedLifetime(delegate) { app.run() }
}
