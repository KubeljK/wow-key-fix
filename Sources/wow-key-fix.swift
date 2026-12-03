// While World of Warcraft is the frontmost app, the keys that type non-ASCII
// characters on the Slovenian layout are remapped, because the WoW Forever Mac
// client crashes on them: Š -> S; Đ, Č, Ć, Ž and the key left of 1 (“) -> F13-F17.
// Uses macOS's own key remapping (hidutil UserKeyMapping); no Karabiner.
// Optional argument: a different bundle ID (for testing).
import AppKit

let targetBundleID = CommandLine.arguments.dropFirst().first ?? "com.blizzard.worldofwarcraft"
// Keyboard usage page 0x07 (value = 0x700000000 + usage).
let remaps: [(src: UInt64, dst: UInt64)] = [
    (0x2F, 0x16),  // Š (right of P)        -> S
    (0x30, 0x68),  // Đ (right of Š)        -> F13
    (0x33, 0x69),  // Č (right of L)        -> F14
    (0x34, 0x6A),  // Ć (right of Č)        -> F15
    (0x31, 0x6B),  // Ž (left of Return)    -> F16
    (0x32, 0x6B),  // Ž on some ISO boards  -> F16
    (0x64, 0x6C),  // “ (left of 1 on Apple ISO keyboards) -> F17
]
let remapJSON = "{\"UserKeyMapping\":[" + remaps.map {
    "{\"HIDKeyboardModifierMappingSrc\":\(0x7_0000_0000 + $0.src),\"HIDKeyboardModifierMappingDst\":\(0x7_0000_0000 + $0.dst)}"
}.joined(separator: ",") + "]}"
let clearJSON = #"{"UserKeyMapping":[]}"#

var active: Bool? = nil

func log(_ msg: String) {
    let ts = ISO8601DateFormatter().string(from: Date())
    FileHandle.standardError.write("\(ts) \(msg)\n".data(using: .utf8)!)
}

func setRemap(_ on: Bool) {
    guard on != active else { return }
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/usr/bin/hidutil")
    p.arguments = ["property", "--set", on ? remapJSON : clearJSON]
    p.standardOutput = FileHandle.nullDevice
    do {
        try p.run(); p.waitUntilExit()
        if p.terminationStatus == 0 { active = on; log(on ? "remap ON (Š Đ Č Ć Ž “)" : "remap OFF") }
        else { log("hidutil exited \(p.terminationStatus)") }
    } catch { log("hidutil failed: \(error)") }
}

func update(_ app: NSRunningApplication?) { setRemap(app?.bundleIdentifier == targetBundleID) }

NSWorkspace.shared.notificationCenter.addObserver(
    forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
) { note in
    update(note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)
}

// Never leave the remap on when this program stops.
var signalSources: [DispatchSourceSignal] = []
for sig in [SIGTERM, SIGINT, SIGHUP] {
    signal(sig, SIG_IGN)
    let src = DispatchSource.makeSignalSource(signal: sig, queue: .main)
    src.setEventHandler { active = nil; setRemap(false); exit(0) }
    src.resume()
    signalSources.append(src)
}

log("watching for \(targetBundleID)")
update(NSWorkspace.shared.frontmostApplication)
RunLoop.main.run()
