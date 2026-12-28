# Designing Aftercourt

Aftercourt is a basketball motion analysis app. Start with the Mac experience. Share the visual language across platforms and adapt navigation, input, and layout to each device.

## Choose the relevant resources

Use the skill names below to look up available skills in the current session. Open the relevant skill's `SKILL.md` before applying it. The project guidance and Apple references also work without plugins.

| Task | Skills when available | Design references |
| --- | --- | --- |
| Explore a visual direction or compare mockups | `visualize:visualize` | [Apple Design Resources](https://developer.apple.com/design/resources/) for platform kits, [Apple Design Awards](https://developer.apple.com/design/awards/) for inspiration |
| Build or review shared SwiftUI components | `swiftui-expert:swiftui-expert-skill` | [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/), [SF Symbols](https://developer.apple.com/sf-symbols/) |
| Design Mac navigation, toolbars, inspectors, menus, or windows | `build-macos-apps:swiftui-patterns`, `build-macos-apps:window-management` | [Designing for macOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-macos) |
| Integrate a native Mac view or handle low-level input | `build-macos-apps:appkit-interop` | [AppKit](https://developer.apple.com/documentation/appkit) |
| Design iPhone navigation, sheets, gestures, or touch controls | `build-ios-apps:swiftui-ui-patterns` | [Designing for iOS](https://developer.apple.com/design/human-interface-guidelines/designing-for-ios) |
| Review Film Room playback or motion overlays | Platform patterns above | [Playing video](https://developer.apple.com/design/human-interface-guidelines/playing-video), [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) |
| Evaluate Liquid Glass when requested | `build-macos-apps:liquid-glass` or `build-ios-apps:swiftui-liquid-glass` | [Materials](https://developer.apple.com/design/human-interface-guidelines/materials) |
| Refactor an existing view | `build-macos-apps:view-refactor` or `build-ios-apps:swiftui-view-refactor` | [SwiftUI](https://developer.apple.com/documentation/swiftui) |
| Validate a running UI | `build-macos-apps:build-run-debug` or `build-ios-apps:ios-simulator-browser` | [Accessibility](https://developer.apple.com/documentation/accessibility) |
| Investigate a hitch or memory growth | `build-ios-apps:swiftui-performance-audit` for SwiftUI, `build-ios-apps:ios-memgraph-leaks` for iOS leaks | [Performance and metrics](https://developer.apple.com/documentation/xcode/performance-and-metrics) |

## Keep the product recognizable

- **Home** should make it easy to resume a session and discover the other tools. Use warm editorial typography, generous space, basketball artwork, and restrained orange accents. Use grouping and alignment before adding more cards or borders.
- **Film Room** gives the shot the most space. Keep playback, frame stepping, and the timeline easy to find. Keep annotations clear of the ball and shooting hand. In the anonymized view, use the graphite body treatment and hide identifying footage and skeletal joints.
- **Shot maps and metrics** should answer a basketball question. Label units and shot context. Pair color with symbols or text so outcomes remain legible without color.
- **Mac** should support resizing, keyboard commands, and precise pointer input. Use SwiftUI first and bring in AppKit for specific platform needs. On **iPhone**, prioritize reachable touch controls, scalable text, and a focused view of the shot.

For visual research, study Things for hierarchy, Darkroom for editing across devices, Final Cut Pro for timeline precision, and Gentler Streak for explaining sports data. Treat these as examples. The approved Aftercourt mockup guides the visual direction. If it is unavailable, say which details you could verify before claiming a visual match.

## Review the affected experience

1. Compare the implemented screen with the approved reference at a comparable size. Check a narrow and a wide layout, supported appearances, and relevant empty or loading states.
2. Exercise the primary interaction with the platform's input methods. For Film Room, scrub, step a frame, and return after covering the window. Confirm the selected shot and overlay stay synchronized.
3. Check focus order, VoiceOver labels, contrast, text scaling, and Reduce Motion where applicable.
4. For performance claims, distinguish render callbacks from presented frames. Record window visibility and report stalls separately from time spent covered. State what was measured and what remains untested.
