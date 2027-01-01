import AppKit

enum Choice: Int, CaseIterable {
    case native, crossover
}

struct LaunchError: Error {
    let message: String
}

/// Quits one Steam and starts the other.
enum Launcher {
    static let bottle = "Steam"
    static let nativeApp = "/Applications/Steam.app"
    static let nativeBundleID = "com.valvesoftware.steam"
    static let wine = "/Applications/CrossOver.app/Contents/SharedSupport/CrossOver/bin/wine"
    static let steamExe = "C:\\Program Files (x86)\\Steam\\steam.exe"
    static let quitTimeout: TimeInterval = 30
    static let startTimeout: TimeInterval = 40

    static var steamExePath: String {
        NSHomeDirectory() + "/Library/Application Support/CrossOver/Bottles/\(bottle)/drive_c/Program Files (x86)/Steam/steam.exe"
    }

    static var nativeRunning: Bool {
        !NSRunningApplication.runningApplications(withBundleIdentifier: nativeBundleID).isEmpty
    }

    static var crossoverRunning: Bool { !crossoverPIDs.isEmpty }

    private static var crossoverPIDs: [pid_t] { pids(matching: "[\\\\/]steam\\.exe") }

    /// Games that Steam in CrossOver started, from its steamapps/common folder.
    private static var crossoverGamePIDs: [pid_t] {
        pids(matching: "[\\\\/]steamapps[\\\\/]common[\\\\/].*\\.exe")
    }

    private static func pids(matching pattern: String) -> [pid_t] {
        let pgrep = Process()
        let output = Pipe()
        pgrep.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        pgrep.arguments = ["-i", "-f", pattern]
        pgrep.standardOutput = output
        pgrep.standardError = FileHandle.nullDevice
        guard (try? pgrep.run()) != nil else { return [] }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        pgrep.waitUntilExit()
        return String(decoding: data, as: UTF8.self).split(separator: "\n").compactMap { pid_t($0) }
    }

    /// The Steam that is running now, if any.
    static var running: Choice? {
        if nativeRunning { return .native }
        return crossoverRunning ? .crossover : nil
    }

    /// Brings a Steam that is already running to the front.
    static func focus(_ choice: Choice) throws {
        switch choice {
        case .native:
            let open = Process()
            open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            open.arguments = [nativeApp]
            try open.run()
            open.waitUntilExit()
        case .crossover:
            // During a game, Steam's window would cover it: go back to the game.
            let games = crossoverGamePIDs
            if !games.isEmpty {
                if let pid = gameWindowPID(in: games) { raise(timeout: 3) { pid } }
                return
            }
            // If no window is open, starting Steam again makes it show one.
            if crossoverWindowPID == nil { try runSteamExe([]) }
            raiseCrossover(timeout: 5)
        }
    }

    /// The process that owns Steam's visible window in CrossOver.
    private static var crossoverWindowPID: pid_t? {
        let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
        for window in windows where window[kCGWindowOwnerName as String] as? String == "steamwebhelper.exe" {
            let bounds = window[kCGWindowBounds as String] as? [String: Any]
            if let width = bounds?["Width"] as? Double, width >= 300 {
                return window[kCGWindowOwnerPID as String] as? pid_t
            }
        }
        return nil
    }

    /// The game process that owns a window, also when that window is minimized.
    private static func gameWindowPID(in games: [pid_t]) -> pid_t? {
        let windows = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as? [[String: Any]] ?? []
        for window in windows where window[kCGWindowLayer as String] as? Int ?? 0 >= 0 {
            let bounds = window[kCGWindowBounds as String] as? [String: Any]
            if let pid = window[kCGWindowOwnerPID as String] as? pid_t, games.contains(pid),
               let width = bounds?["Width"] as? Double, width >= 300 {
                return pid
            }
        }
        return nil
    }

    /// Activates the process that owns the window, not steam.exe. Otherwise
    /// Wine keeps a full-screen Steam below the Dock.
    private static func raiseCrossover(timeout: TimeInterval) {
        raise(timeout: timeout) { crossoverWindowPID }
    }

    /// Activates a process until it stays in front.
    private static func raise(timeout: TimeInterval, _ target: () -> pid_t?) {
        let deadline = Date().addingTimeInterval(timeout)
        var inFront = 0
        while Date() < deadline, inFront < 4 {
            if let pid = target() {
                if NSWorkspace.shared.frontmostApplication?.processIdentifier == pid {
                    inFront += 1
                } else {
                    inFront = 0
                    NSRunningApplication(processIdentifier: pid)?.activate()
                }
            }
            Thread.sleep(forTimeInterval: 0.5)
        }
    }

    /// Runs on a background thread; `status` reports progress.
    static func open(_ choice: Choice, status: (String) -> Void) throws {
        switch choice {
        case .native:
            try require(nativeApp, "Steam for Mac is not in Applications.")
            if crossoverRunning {
                status("Quitting Steam in CrossOver…")
                try runSteamExe(["-shutdown"])
                try wait(quitTimeout, "Steam in CrossOver did not quit. Quit it yourself and try again.") { !crossoverRunning }
            }
            status("Starting Steam for Mac…")
            let open = Process()
            open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            open.arguments = [nativeApp]
            try open.run()
            try wait(startTimeout, "Steam for Mac did not start.") { nativeRunning }

        case .crossover:
            try require(wine, "CrossOver is not in Applications.")
            try require(steamExePath, "Steam is not in the CrossOver bottle \"\(bottle)\" yet.")
            if nativeRunning {
                status("Quitting Steam for Mac…")
                NSRunningApplication.runningApplications(withBundleIdentifier: nativeBundleID).forEach { $0.terminate() }
                try wait(quitTimeout, "Steam for Mac did not quit. Quit it yourself and try again.") { !nativeRunning }
            }
            status("Starting Steam in CrossOver…")
            try runSteamExe([])
            try wait(startTimeout, "Steam in CrossOver did not start.") { crossoverRunning }
            raiseCrossover(timeout: 25)
        }
    }

    private static func runSteamExe(_ extra: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: wine)
        process.arguments = ["--bottle", bottle, "--cx-app", steamExe] + extra
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
    }

    private static func require(_ path: String, _ message: String) throws {
        if !FileManager.default.fileExists(atPath: path) { throw LaunchError(message: message) }
    }

    private static func wait(_ timeout: TimeInterval, _ message: String, until done: () -> Bool) throws {
        let deadline = Date().addingTimeInterval(timeout)
        while !done() {
            if Date() > deadline { throw LaunchError(message: message) }
            Thread.sleep(forTimeInterval: 0.4)
        }
    }
}
