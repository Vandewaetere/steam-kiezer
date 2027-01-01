import Foundation
import GameController

enum PickerAction {
    case left, right, confirm, cancel
}

/// Vertaalt elke aangesloten controller naar acties voor het keuzescherm.
final class GamepadInput {
    var onAction: (PickerAction) -> Void = { _ in }
    var onConnectionChange: (Bool) -> Void = { _ in }
    private var stickCentered = true
    private var observers: [NSObjectProtocol] = []

    func start() {
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: .GCControllerDidConnect, object: nil, queue: .main) { [weak self] note in
                if let controller = note.object as? GCController { self?.attach(controller) }
                self?.onConnectionChange(true)
            },
            center.addObserver(forName: .GCControllerDidDisconnect, object: nil, queue: .main) { [weak self] _ in
                self?.onConnectionChange(!GCController.controllers().isEmpty)
            },
        ]
        GCController.controllers().forEach(attach)
        onConnectionChange(!GCController.controllers().isEmpty)
    }

    func attach(_ controller: GCController) {
        guard let pad = controller.extendedGamepad else { return }
        pad.dpad.left.pressedChangedHandler = { [weak self] _, _, pressed in self?.press(pressed, .left) }
        pad.dpad.right.pressedChangedHandler = { [weak self] _, _, pressed in self?.press(pressed, .right) }
        pad.buttonA.pressedChangedHandler = { [weak self] _, _, pressed in self?.press(pressed, .confirm) }
        pad.buttonB.pressedChangedHandler = { [weak self] _, _, pressed in self?.press(pressed, .cancel) }
        pad.leftThumbstick.valueChangedHandler = { [weak self] _, x, _ in self?.stickMoved(x) }
    }

    private func press(_ pressed: Bool, _ action: PickerAction) {
        if pressed { onAction(action) }
    }

    /// Eén stap per uitslag: de stick moet eerst terug naar het midden.
    func stickMoved(_ x: Float) {
        if abs(x) < 0.3 {
            stickCentered = true
        } else if abs(x) > 0.6, stickCentered {
            stickCentered = false
            onAction(x < 0 ? .left : .right)
        }
    }
}
