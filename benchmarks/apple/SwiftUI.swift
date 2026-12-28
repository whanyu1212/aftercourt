import SwiftUI

@MainActor
struct Content {
  private let state: State
  let view: NSView

  @Observable final class State {
    var current: Frame
    init(_ frame: Frame) { current = frame }
  }

  init(frame: Frame) {
    state = State(frame)
    view = NSHostingView(rootView: ShotReview(state: state))
  }

  func update(_ frame: Frame) { state.current = frame }
}

private struct ShotReview: View {
  let state: Content.State

  var body: some View {
    let frame = state.current
    VStack(alignment: .leading, spacing: 0) {
      Text(frame.header)
        .font(.system(size: 20, weight: .bold))
        .frame(height: 48)
      HStack(spacing: 2) {
        ForEach(0..<60) { i in
          Rectangle()
            .fill(Color(rgb: i == frame.cursor ? 0xff7238 : 0x394555))
            .frame(width: 13, height: 18)
        }
      }
      ForEach(0..<20) { i in
        Text(frame.labels[frame.offset + i])
          .font(.custom("Menlo", fixedSize: 15))
          .frame(maxWidth: .infinity, alignment: .leading)
          .frame(height: 28)
          .background(i == frame.selected ? Color(rgb: 0x293a4a) : Color.clear)
      }
    }
    .foregroundStyle(Color(rgb: 0xf2f5fa))
    .padding(20)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .background(Color(rgb: 0x121b26))
  }
}

extension Color {
  fileprivate init(rgb: Int) {
    self.init(
      .sRGB, red: Double(rgb >> 16) / 255, green: Double(rgb >> 8 & 255) / 255,
      blue: Double(rgb & 255) / 255)
  }
}
