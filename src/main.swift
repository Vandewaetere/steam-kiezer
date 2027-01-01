import AppKit
import SwiftUI

final class PickerWindow: NSWindow {
    var onAction: (PickerAction) -> Void = { _ in }
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 123: onAction(.left)
        case 124: onAction(.right)
        case 36, 49, 76: onAction(.confirm)
        case 53: onAction(.cancel)
        default: super.keyDown(with: event)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = PickerModel()
    private let gamepad = GamepadInput()
    private var window: PickerWindow?

    /// Met Option ingedrukt of met --kies verschijnt het keuzescherm altijd.
    private var forcePicker: Bool {
        NSEvent.modifierFlags.contains(.option) || CommandLine.arguments.contains("--kies")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        if !forcePicker, let running = Launcher.running, (try? Launcher.focus(running)) != nil {
            NSApp.terminate(nil)
            return
        }
        let window = PickerWindow(contentRect: NSRect(x: 0, y: 0, width: 860, height: 560),
                                  styleMask: .borderless, backing: .buffered, defer: false)
        window.title = "Steam Kiezer"
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.isMovableByWindowBackground = true
        window.contentView = NSHostingView(rootView: PickerView(model: model))
        window.onAction = { [model] in model.handle($0) }
        window.center()
        window.makeKeyAndOrderFront(nil)
        self.window = window
        NSApp.activate(ignoringOtherApps: true)

        model.onFinish = { NSApp.terminate(nil) }
        gamepad.onAction = { [model] in model.handle($0) }
        gamepad.onConnectionChange = { [model] in model.controllerConnected = $0 }
        gamepad.start()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
let menu = NSMenu()
let item = NSMenuItem()
let submenu = NSMenu()
submenu.addItem(withTitle: "Stop Steam Kiezer", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
item.submenu = submenu
menu.addItem(item)
app.mainMenu = menu
app.run()
