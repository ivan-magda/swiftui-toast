import SwiftUI
import SwiftUIToast
import Testing

@MainActor
struct ToastIntegrationTests {
    @Test("Cancelling a queued message lets the custom toast follow the active one")
    func queuedModifiers() {
        let manager = ToastManager()
        var visibility: [Bool] = []

        // Customize a preset through the same public setters available to client apps.
        var config = ToastConfiguration.standard
        config.duration = 5
        config.position = .top
        config.tapToDismiss = false
        config.dismissDelay = 0
        config.animation = .slideWithBounce(edge: .top)

        func content(progress: Bool, saved: Bool, custom: Bool) -> some View {
            Color.clear
                .frame(width: 240, height: 100)
                .toast(isPresented: .constant(progress), message: "Saving", type: .info, configuration: config)
                .toast(isPresented: .constant(saved), message: "Saved", type: .success)
                .toast(isPresented: .constant(custom), configuration: .bottom) {
                    Text("Next")
                        .onAppear { visibility.append(true) }
                        .onDisappear { visibility.append(false) }
                }
                .environment(manager)
                .transaction { $0.disablesAnimations = true }
        }

        // Update the same SwiftUI hierarchy synchronously without drawing a bitmap.
        let renderer = ImageRenderer(content: content(progress: false, saved: false, custom: false))
        renderer.render { _, _ in }

        func render(progress: Bool, saved: Bool, custom: Bool) {
            renderer.content = content(progress: progress, saved: saved, custom: custom)
            renderer.render { _, _ in }
        }

        render(progress: true, saved: false, custom: false)
        render(progress: true, saved: true, custom: false)
        render(progress: true, saved: true, custom: true)
        #expect(visibility.isEmpty)

        render(progress: true, saved: false, custom: true)
        #expect(visibility.isEmpty)

        render(progress: false, saved: false, custom: true)
        #expect(visibility == [true])

        render(progress: false, saved: false, custom: false)
        #expect(visibility == [true, false])
    }
}
