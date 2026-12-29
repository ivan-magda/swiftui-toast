import SwiftUI
import SwiftUIToast
import Testing

struct ToastConfigurationTests {
    @Test("Presets keep the standard timing and respect the requested position")
    func presetDefaults() {
        expectDefaults(.init(position: .top, animation: .fade()), at: .top)
        expectDefaults(.standard, at: .bottom)
        expectDefaults(.bottom, at: .bottom)
        expectDefaults(.top, at: .top)
        expectDefaults(.bouncy(), at: .bottom)
        expectDefaults(.bouncy(position: .top), at: .top)
        expectDefaults(.fade(), at: .bottom)
        expectDefaults(.fade(position: .top), at: .top)
        expectDefaults(.flip(), at: .bottom)
        expectDefaults(.flip(position: .top), at: .top)
    }

    @Test("Overriding the animation keeps the standard presentation settings")
    func customAnimation() {
        var animation = ToastAnimation.fade()
        animation.animation = .linear(duration: 1)
        animation.transition = .slide
        let config = ToastConfiguration.with(animation: animation)

        #expect(config.animation.animation == .linear(duration: 1))
        expectDefaults(config, at: .bottom)
        #expect(ToastConfiguration.standard.animation.animation == .easeInOut(duration: 0.35))
    }

    @Test("The public initializer preserves custom settings", arguments: [
        (0.0, 0.0), (5.0, 0.5), (3600.0, 10.0), (3.0, -1.0)
    ])
    func customConfiguration(duration: Double, dismissDelay: Double) {
        let config = ToastConfiguration(
            duration: duration,
            position: .top,
            tapToDismiss: false,
            dismissDelay: dismissDelay,
            animation: .scale(scale: 0.5)
        )

        #expect(config.duration == duration)
        #expect(config.position == .top)
        #expect(!config.tapToDismiss)
        #expect(config.dismissDelay == dismissDelay)
        #expect(config.animation.animation == .spring(duration: 0.35))
    }

    private func expectDefaults(
        _ config: ToastConfiguration,
        at position: ToastPosition,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        #expect(config.position == position, sourceLocation: sourceLocation)
        #expect(config.duration == 3, sourceLocation: sourceLocation)
        #expect(config.tapToDismiss, sourceLocation: sourceLocation)
        #expect(config.dismissDelay == 0.2, sourceLocation: sourceLocation)
    }
}
