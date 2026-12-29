import SwiftUI
import Testing
@testable import SwiftUIToast

struct ToastTypeTests {
    @Test("Each toast type has its semantic icon and color")
    func semanticStyles() {
        #expect(ToastType.success.icon == "checkmark.circle.fill")
        #expect(ToastType.success.iconColor == .green)
        #expect(ToastType.error.icon == "exclamationmark.circle.fill")
        #expect(ToastType.error.iconColor == .red)
        #expect(ToastType.info.icon == "info.circle.fill")
        #expect(ToastType.info.iconColor == .accentColor)
    }
}
