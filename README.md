<h1 align="center">SwiftUIToast</h1>

<p align="center">
  <strong>Toast notifications for SwiftUI.</strong><br>
  If a toast is already visible, the next one waits.
</p>

<p align="center">
  <a href="https://github.com/ivan-magda/swiftui-toast/actions/workflows/swift.yml"><img src="https://github.com/ivan-magda/swiftui-toast/actions/workflows/swift.yml/badge.svg" alt="CI"></a>
  <a href="https://swiftpackageindex.com/ivan-magda/swiftui-toast"><img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fivan-magda%2Fswiftui-toast%2Fbadge%3Ftype%3Dswift-versions" alt="Swift versions"></a>
  <a href="https://swiftpackageindex.com/ivan-magda/swiftui-toast"><img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fivan-magda%2Fswiftui-toast%2Fbadge%3Ftype%3Dplatforms" alt="Platforms"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT"></a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset=".github/demos/hero-dark.jpg">
    <source media="(prefers-reduced-motion: reduce)" srcset=".github/demos/hero-light.jpg">
    <source media="(prefers-color-scheme: dark)" type="image/avif" srcset=".github/demos/hero-dark.avif">
    <source type="image/avif" srcset=".github/demos/hero-light.avif">
    <img src=".github/demos/hero-light.jpg" width="720" alt="After you save a trail and download its map, the two confirmations appear one at a time.">
  </picture>
</p>

## Installation

SwiftUIToast supports iOS 17+, macOS 14+, and tvOS 17+. You’ll need Swift 6.0+ and Xcode 16+.

In Xcode, choose **File → Add Package Dependencies**, paste this URL, and add `SwiftUIToast` to your target.

```text
https://github.com/ivan-magda/swiftui-toast.git
```

<details>
<summary>Package.swift</summary>

Add `swiftui-toast` to your package dependencies and `SwiftUIToast` to your target.

```swift
dependencies: [
    .package(url: "https://github.com/ivan-magda/swiftui-toast.git", from: "1.2.0")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: [
            .product(name: "SwiftUIToast", package: "swiftui-toast")
        ]
    )
]
```

</details>

## Usage

Add a `ToastManager` to the environment. Attach `.toast` to a view and set the binding to `true` to show a message over that view.

```swift
import SwiftUI
import SwiftUIToast

struct TrailView: View {
    @State private var manager = ToastManager()
    @State private var showFavorite = false
    @State private var showDownload = false

    var body: some View {
        HStack {
            Button("Add to favorites") { showFavorite = true }
            Button("Download map") { showDownload = true }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .toast(isPresented: $showFavorite, message: "Added to favorites", type: .success)
        .toast(isPresented: $showDownload, message: "Map saved offline", type: .success)
        .environment(manager)
    }
}
```

Tap **Add to favorites**, then **Download map** before the first toast disappears. When the first toast closes, SwiftUIToast resets `showFavorite` to `false` and shows the download confirmation.

### How the queue works

Use a separate binding for each toast. Set it to `false` to dismiss a visible toast or remove a pending one from the queue.

Each `ToastManager` owns a queue. To share it across screens, move the manager and `.environment(manager)` to a common parent.

The manager shows toasts in the order it receives them. By default, up to 10 can wait behind the visible toast. Once the queue is full, the manager ignores new requests. Use `ToastManager(maxQueueSize: 25)` to raise the limit.

### Appearance and timing

Choose `.info` (the default), `.success`, or `.error` to set the icon and its color. The accessibility label includes the type and message.

By default, a toast slides in from the bottom and disappears after three seconds. Tap it to dismiss it early.

Pass a preset as the `configuration` argument to `.toast`.

| Configuration | Effect |
| --- | --- |
| `.top` or `.bottom` | Slide in from that edge |
| `.fade(position: .top)` | Fade in at the top |
| `.bouncy()` or `.flip()` | Bounce or flip into view at the bottom |
| `.with(animation: .scale())` | Scale into view with the other defaults unchanged |

To adjust the timing, pass a `ToastConfiguration`. In this example, the toast stays on screen for four seconds. If you tap it, the exit animation starts after 0.2 seconds.

```swift
.toast(
    isPresented: $showDownload,
    message: "Map saved offline",
    type: .success,
    configuration: ToastConfiguration(
        duration: 4,
        position: .top,
        tapToDismiss: true,
        dismissDelay: 0.2,
        animation: .slideWithBounce(edge: .top)
    )
)
```

### Custom content

Pass a SwiftUI view instead of a message. Custom toasts use the same queue and dismissal settings.

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset=".github/demos/custom-dark.jpg">
    <source media="(prefers-reduced-motion: reduce)" srcset=".github/demos/custom-light.jpg">
    <source media="(prefers-color-scheme: dark)" type="image/avif" srcset=".github/demos/custom-dark.avif">
    <source type="image/avif" srcset=".github/demos/custom-light.avif">
    <img src=".github/demos/custom-light.jpg" width="480" alt="A tap on the heart brings up a capsule that reads “Added to favorites” above the lake.">
  </picture>
</p>

To place the capsule at the top of the trail image, attach `.toast` to the image.

```swift
.toast(isPresented: $showFavorite, configuration: .bouncy(position: .top)) {
    HStack(spacing: 8) {
        Image(systemName: "heart.fill").foregroundStyle(.red)
        Text("Added to favorites")
    }
    .font(.system(size: 16, weight: .semibold))
    .padding(.horizontal, 18)
    .padding(.vertical, 12)
    .background(.background, in: Capsule())
    .shadow(color: .black.opacity(0.15), radius: 8, y: 3)
}
```

## Documentation

Browse the [API reference](https://swiftpackageindex.com/ivan-magda/swiftui-toast/documentation/swiftuitoast) or open [ToastExamples.swift](Sources/SwiftUIToast/Examples/ToastExamples.swift) in Xcode to try the iOS previews.

## Contributing

Search existing issues before opening a new one. If you report a bug, include steps to reproduce it. Run `swiftlint --strict` and `swift test` before submitting a pull request.

## License

[MIT](LICENSE)
