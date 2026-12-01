import AppKit

let app = NSApplication.shared
let delegate = MainActor.assumeIsolated { MDTermAppDelegate() }
app.setActivationPolicy(.regular)
app.delegate = delegate
app.run()
