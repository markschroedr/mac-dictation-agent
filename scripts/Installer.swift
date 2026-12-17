import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.activate(ignoringOtherApps: true)
let prompt = NSAlert()
prompt.messageText = "Install Mac Dictation Agent?"
prompt.informativeText = "Installs the app in your Applications folder and starts it at login. An existing installation will restart."
prompt.addButton(withTitle: "Install")
prompt.addButton(withTitle: "Cancel")
guard prompt.runModal() == .alertFirstButtonReturn else { exit(0) }

let task = Process()
let resources = Bundle.main.resourceURL!
task.executableURL = URL(fileURLWithPath: "/bin/bash")
task.arguments = [resources.appendingPathComponent("runtime/scripts/install_launch_agent.sh").path]
var environment = ProcessInfo.processInfo.environment
environment["MAC_DICTATION_PREBUILT_APP"] = Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/MacDictationAgent.app").path
environment["MAC_DICTATION_INSTALL_EXTRAS"] = "0"
task.environment = environment
let result = NSAlert()
do {
    try task.run()
    task.waitUntilExit()
    guard task.terminationStatus == 0 else {
        throw NSError(domain: "MacDictationInstaller", code: Int(task.terminationStatus),
                      userInfo: [NSLocalizedDescriptionKey: "The installer exited with status \(task.terminationStatus)."])
    }
    result.messageText = "Mac Dictation Agent installed"
    result.informativeText = "Open the menu bar icon to finish setting up microphone and accessibility access."
} catch {
    result.alertStyle = .critical
    result.messageText = "Installation failed"
    result.informativeText = error.localizedDescription
}
result.runModal()
