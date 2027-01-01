import AppKit

enum Choice: Int, CaseIterable {
    case native, crossover
}

struct LaunchError: Error {
    let message: String
}

/// Sluit de ene Steam af en start de andere.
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

    private static var crossoverPIDs: [pid_t] {
        let pgrep = Process()
        let output = Pipe()
        pgrep.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        pgrep.arguments = ["-i", "-f", "[\\\\/]steam\\.exe"]
        pgrep.standardOutput = output
        pgrep.standardError = FileHandle.nullDevice
        guard (try? pgrep.run()) != nil else { return [] }
        let data = output.fileHandleForReading.readDataToEndOfFile()
        pgrep.waitUntilExit()
        return String(decoding: data, as: UTF8.self).split(separator: "\n").compactMap { pid_t($0) }
    }

    /// De Steam die nu draait, als er een is.
    static var running: Choice? {
        if nativeRunning { return .native }
        return crossoverRunning ? .crossover : nil
    }

    /// Haalt een Steam die al draait naar voren.
    static func focus(_ choice: Choice) throws {
        switch choice {
        case .native:
            let open = Process()
            open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            open.arguments = [nativeApp]
            try open.run()
            open.waitUntilExit()
        case .crossover:
            // Een tweede start laat de draaiende Steam zijn venster tonen.
            let pids = crossoverPIDs
            try runSteamExe([])
            pids.compactMap { NSRunningApplication(processIdentifier: $0) }.forEach { $0.activate() }
        }
    }

    /// Draait op een achtergrondthread; `status` meldt de voortgang.
    static func open(_ choice: Choice, status: (String) -> Void) throws {
        switch choice {
        case .native:
            try require(nativeApp, "Steam voor Mac staat niet in Programma's.")
            if crossoverRunning {
                status("Steam in CrossOver afsluiten…")
                try runSteamExe(["-shutdown"])
                try wait(quitTimeout, "Steam in CrossOver sluit niet af. Sluit het zelf en probeer opnieuw.") { !crossoverRunning }
            }
            status("Steam voor Mac starten…")
            let open = Process()
            open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            open.arguments = [nativeApp]
            try open.run()
            try wait(startTimeout, "Steam voor Mac start niet.") { nativeRunning }

        case .crossover:
            try require(wine, "CrossOver staat niet in Programma's.")
            try require(steamExePath, "Steam staat nog niet in de CrossOver-bottle \"\(bottle)\".")
            if nativeRunning {
                status("Steam voor Mac afsluiten…")
                NSRunningApplication.runningApplications(withBundleIdentifier: nativeBundleID).forEach { $0.terminate() }
                try wait(quitTimeout, "Steam voor Mac sluit niet af. Sluit het zelf en probeer opnieuw.") { !nativeRunning }
            }
            status("Steam in CrossOver starten…")
            try runSteamExe([])
            try wait(startTimeout, "Steam in CrossOver start niet.") { crossoverRunning }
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
