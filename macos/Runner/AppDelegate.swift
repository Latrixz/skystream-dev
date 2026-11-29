import Cocoa
import FlutterMacOS

/// Room for open files and connections. An app is given 256, which streams
/// that open a connection for each piece use up in under an hour: after that
/// nothing opens any more, neither video nor sound.
func raiseOpenFileLimit() {
  var limit = rlimit()
  guard getrlimit(RLIMIT_NOFILE, &limit) == 0 else { return }
  let wanted = min(rlim_t(OPEN_MAX), limit.rlim_max)
  guard limit.rlim_cur < wanted else { return }
  limit.rlim_cur = wanted
  setrlimit(RLIMIT_NOFILE, &limit)
}

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationWillFinishLaunching(_ notification: Notification) {
    raiseOpenFileLimit()
    super.applicationWillFinishLaunching(notification)
  }

  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}
