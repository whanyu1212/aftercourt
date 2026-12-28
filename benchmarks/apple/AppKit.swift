import AppKit

@MainActor
final class Content {
  let view = NSView(frame: NSRect(x: 0, y: 0, width: 1000, height: 720))
  private let header = NSTextField(labelWithString: "")
  private let bars = (0..<60).map { _ in NSView() }
  private let rows = (0..<20).map { _ in NSTextField(labelWithString: "") }
  private let highlight = NSView()
  private var last: Frame?

  init(frame: Frame) {
    view.wantsLayer = true
    view.layer?.backgroundColor = color(0x121b26)
    highlight.wantsLayer = true
    highlight.layer?.backgroundColor = color(0x293a4a)
    view.addSubview(highlight)
    header.font = .boldSystemFont(ofSize: 20)
    header.frame = NSRect(x: 20, y: 664, width: 960, height: 24)
    header.textColor = NSColor(cgColor: color(0xf2f5fa))
    view.addSubview(header)
    for (i, bar) in bars.enumerated() {
      bar.frame = NSRect(x: 20 + 15 * i, y: 634, width: 13, height: 18)
      bar.wantsLayer = true
      bar.layer?.backgroundColor = color(0x394555)
      view.addSubview(bar)
    }
    for (i, label) in rows.enumerated() {
      label.font = NSFont(name: "Menlo", size: 15)
      label.textColor = header.textColor
      label.frame = NSRect(x: 20, y: 611 - i * 28, width: 960, height: 18)
      view.addSubview(label)
    }
    update(frame)
  }

  func update(_ frame: Frame) {
    if frame.cursor != last?.cursor {
      header.stringValue = frame.header
      if let last { bars[last.cursor].layer?.backgroundColor = color(0x394555) }
      bars[frame.cursor].layer?.backgroundColor = color(0xff7238)
    }
    if frame.offset != last?.offset {
      for (label, value) in zip(rows, frame.labels) { label.stringValue = value }
    }
    if frame.selected != last?.selected {
      highlight.frame = NSRect(x: 20, y: 606 - frame.selected * 28, width: 960, height: 28)
    }
    last = frame
  }

  private func color(_ rgb: Int) -> CGColor {
    NSColor(
      srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
      blue: CGFloat(rgb & 255) / 255, alpha: 1
    ).cgColor
  }
}
