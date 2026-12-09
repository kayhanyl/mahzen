---
applyTo: "app/**/*.swift"
---

# Swift code

- Target macOS 15, Swift 6 language mode. Use `@Observable`, not `ObservableObject`.
- Long-running work (wine processes, disk scans) runs off the main actor and reports back to `Store`.
- Localize every user-visible string through the string catalog (`String(localized:)` or a
  `LocalizedStringKey` in SwiftUI), with English and Turkish values.
- Paths come from `Paths`; do not hard-code `~/Library/...` elsewhere.
