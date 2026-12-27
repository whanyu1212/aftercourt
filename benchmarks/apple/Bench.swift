import AppKit
import QuartzCore

struct Frame {
  let labels: ArraySlice<String>
  let offset: Int
  let selected: Int
  let cursor: Int

  var header: String {
    String(format: "Aftercourt    /    Shot review    /    %02d", cursor)
  }
}

@MainActor
final class Workload {
  private let start = DispatchTime.now().uptimeNanoseconds
  private var first: UInt64?
  private let labels: [String]
  private let steps: [[Int]]

  init() throws {
    let lines = try String(contentsOfFile: "fixture.txt", encoding: .utf8).split(separator: "\n")
    labels = lines.prefix(10000).map(String.init)
    steps = try lines.dropFirst(10000).map { line in
      try line.split(separator: " ").map {
        guard let value = Int($0) else { throw CocoaError(.fileReadCorruptFile) }
        return value
      }
    }
    guard steps.count == 600,
      steps.allSatisfy({
        $0.count == 3 && (0...9980).contains($0[0]) && (0..<20).contains($0[1])
          && (0..<60).contains($0[2])
      })
    else { throw CocoaError(.fileReadCorruptFile) }
  }

  func frame() -> Frame {
    let now = DispatchTime.now().uptimeNanoseconds
    if first == nil {
      first = now
      print("AC ready \((now - start) / 1000)")
    }
    let us = (now - (first ?? now)) / 1000
    let index = Int(us * 60 / 1_000_000)
    guard index < steps.count else {
      print("AC done \(us)")
      exit(0)
    }
    print("AC tick \(us) \(index)")
    let step = steps[index]
    let offset = step[0]
    return Frame(
      labels: labels[offset..<(offset + 20)], offset: offset, selected: step[1], cursor: step[2])
  }
}

@main
@MainActor
final class Bench: NSObject, NSApplicationDelegate {
  private let workload: Workload
  private let window: NSWindow
  private var update: ((Frame) -> Void)?

  init(workload: Workload) {
    self.workload = workload
    window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 1000, height: 720),
      styleMask: [.titled], backing: .buffered, defer: false)
  }

  static func main() throws {
    let workload = try Workload()
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    let delegate = Bench(workload: workload)
    app.delegate = delegate
    withExtendedLifetime(delegate) { app.run() }
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    window.title = "Aftercourt Bench"
    let content = Content(frame: workload.frame())
    window.contentView = content.view
    update = content.update
    window.center()
    window.makeKeyAndOrderFront(nil)
    NSApplication.shared.activate()
    let link = content.view.displayLink(target: self, selector: #selector(tick))
    link.add(to: .main, forMode: .common)
  }

  @objc private func tick() {
    update?(workload.frame())
  }
}
