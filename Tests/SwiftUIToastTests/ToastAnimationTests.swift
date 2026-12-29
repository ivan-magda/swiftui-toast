import SwiftUI
import Testing
@testable import SwiftUIToast

struct ToastAnimationTests {
    @Test("Animation presets use the requested duration")
    func customDurations() {
        let eased = Animation.easeInOut(duration: 0.8)
        #expect(ToastAnimation.slide(edge: .top, duration: 0.8).animation == eased)
        #expect(ToastAnimation.fade(duration: 0.8).animation == eased)
        #expect(ToastAnimation.flip(axis: .vertical, duration: 0.8).animation == eased)
        #expect(ToastAnimation.scale(duration: 0.8).animation == .spring(duration: 0.8))
        #expect(ToastAnimation.bounce(duration: 0.8).animation == .spring(duration: 0.8, bounce: 0.5))
        let slide = ToastAnimation.slideWithBounce(edge: .bottom, duration: 0.8)
        #expect(slide.animation == .spring(duration: 0.8, bounce: 0.4))
    }

    @Test("FlipEffect exposes angle as animatableData")
    @MainActor
    func flipEffectAnimatableData() {
        var effect = FlipEffect(angle: 90, axis: (x: 0, y: 1))
        #expect(effect.animatableData == 90)

        effect.animatableData = 45
        #expect(effect.angle == 45)
    }
}
