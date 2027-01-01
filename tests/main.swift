import Foundation
import GameController

// Simuleert een controller en controleert welke acties eruit komen.
var received: [PickerAction] = []
let input = GamepadInput()
input.onAction = { received.append($0) }
var failed = false

func check(_ name: String, _ expected: [PickerAction], _ body: () -> Void) {
    received = []
    body()
    RunLoop.main.run(until: Date().addingTimeInterval(0.1))
    let ok = received == expected
    if !ok { failed = true }
    print("\(ok ? "ok  " : "FOUT") \(name): \(received)")
}

check("stick: één stap per uitslag", [.right, .left]) {
    [0.2, 0.7, 1.0, 0.5, 0.9, 0.1, -0.8, -1.0, 0].forEach { input.stickMoved($0) }
}

let pad = GCController.withExtendedGamepad()
input.attach(pad)
func tap(_ button: GCControllerButtonInput) { button.setValue(1); button.setValue(0) }
let g = pad.extendedGamepad!
check("A opent", [.confirm]) { tap(g.buttonA) }
check("B sluit", [.cancel]) { tap(g.buttonB) }
check("d-pad", [.right, .left]) {
    g.dpad.setValueForXAxis(1, yAxis: 0); g.dpad.setValueForXAxis(0, yAxis: 0)
    g.dpad.setValueForXAxis(-1, yAxis: 0); g.dpad.setValueForXAxis(0, yAxis: 0)
}
exit(failed ? 1 : 0)
