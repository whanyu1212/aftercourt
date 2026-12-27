import CoreGraphics
import Foundation

// Require an on-screen, normal-layer window owned by this exact child.
// No pixel capture or window titles are needed.
func visible(_ pid: pid_t) -> Bool {
  guard
    let windows = CGWindowListCopyWindowInfo(
      [.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID
    ) as? [[String: Any]]
  else { return false }
  return windows.contains { info in
    guard info[kCGWindowOwnerPID as String] as? pid_t == pid,
      info[kCGWindowLayer as String] as? Int == 0,
      let rect = info[kCGWindowBounds as String] as? [String: CGFloat],
      let width = rect["Width"], let height = rect["Height"]
    else { return false }
    return width >= 990 && height >= 710
  }
}

func seconds(_ t: timeval) -> Double {
  Double(t.tv_sec) + Double(t.tv_usec) / 1_000_000
}

guard CommandLine.arguments.count == 2 else { exit(2) }
let app = Process()
app.executableURL = URL(fileURLWithPath: CommandLine.arguments[1])
let start = DispatchTime.now().uptimeNanoseconds
try app.run()
while app.isRunning && !visible(app.processIdentifier) {
  if DispatchTime.now().uptimeNanoseconds - start > 5_000_000_000 {
    app.terminate()
    break
  }
  Thread.sleep(forTimeInterval: 0.01)
}
guard app.isRunning && visible(app.processIdentifier) else {
  FileHandle.standardError.write(Data("No benchmark window detected\n".utf8))
  exit(1)
}
let windowUS = (DispatchTime.now().uptimeNanoseconds - start) / 1000
app.waitUntilExit()
var usage = rusage()
guard app.terminationStatus == 0, getrusage(RUSAGE_CHILDREN, &usage) == 0 else { exit(1) }
let cpu = seconds(usage.ru_utime) + seconds(usage.ru_stime)
print("AC stats \(windowUS) \(cpu) \(usage.ru_maxrss)")
