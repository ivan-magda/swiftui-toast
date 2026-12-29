import Observation
import Testing
@testable import SwiftUIToast

@MainActor
struct ToastManagerTests {
    @Test("Showing and dismissing a toast both notify observers")
    func observableLifecycle() async {
        let manager = ToastManager()
        #expect(manager.currentToastID == nil)

        await confirmation("Presentation") { changed in
            withObservationTracking {
                _ = manager.currentToastID
            } onChange: {
                changed()
            }
            manager.enqueue(id: "saved")
        }
        #expect(manager.currentToastID == "saved")

        // Observation subscriptions are one-shot. Subscribe again before dismissal.
        await confirmation("Dismissal") { changed in
            withObservationTracking {
                _ = manager.currentToastID
            } onChange: {
                changed()
            }
            manager.dequeue(id: "saved")
        }
        #expect(manager.currentToastID == nil)
    }

    @Test("Only waiting toasts count towards the limit and a freed slot can be reused")
    func queueLimit() {
        let manager = ToastManager(maxQueueSize: 3)
        for id in ["first", "second", "third", "fourth", "overflow"] {
            manager.enqueue(id: id)
        }

        #expect(manager.currentToastID == "first")
        manager.dequeue(id: "first")
        manager.enqueue(id: "later")

        for id in ["second", "third", "fourth", "later"] {
            #expect(manager.currentToastID == id)
            manager.dequeue(id: id)
        }
        #expect(manager.currentToastID == nil)
    }

    @Test("Active and waiting IDs are unique and reusable after dismissal", arguments: ["first", ""])
    func duplicateRequests(first: String) {
        let manager = ToastManager()
        for id in [first, first, "second", "second"] {
            manager.enqueue(id: id)
        }

        #expect(manager.currentToastID == first)
        manager.dequeue(id: first)
        #expect(manager.currentToastID == "second")
        manager.dequeue(id: "second")
        #expect(manager.currentToastID == nil)

        manager.enqueue(id: first)
        #expect(manager.currentToastID == first)
    }

    @Test("Cancelling a waiting toast preserves its neighbours and ignores unknown IDs")
    func cancelWaitingToast() {
        let manager = ToastManager()
        manager.dequeue(id: "unknown")
        #expect(manager.currentToastID == nil)

        for id in ["active", "cancel-first", "next", "cancel-middle", "last"] {
            manager.enqueue(id: id)
        }
        manager.dequeue(id: "cancel-first")
        manager.dequeue(id: "cancel-middle")
        manager.dequeue(id: "unknown")

        #expect(manager.currentToastID == "active")
        manager.dequeue(id: "active")
        #expect(manager.currentToastID == "next")
        manager.dequeue(id: "next")
        #expect(manager.currentToastID == "last")
        manager.dequeue(id: "last")
        #expect(manager.currentToastID == nil)
    }

    @Test("The default queue keeps one active and ten waiting requests exactly once")
    func concurrentEnqueueOperations() async throws {
        let manager = ToastManager()
        let ids = (0...10).map(String.init)
        await withTaskGroup(of: Void.self) { group in
            for id in ids {
                group.addTask {
                    await manager.enqueue(id: id)
                }
            }
        }
        manager.enqueue(id: "overflow")

        // Tasks can arrive in any order. Bound the loop even if dequeue stops advancing.
        var shown: [String] = []
        for _ in ids {
            let current = try #require(manager.currentToastID)
            shown.append(current)
            manager.dequeue(id: current)
        }
        #expect(shown.sorted() == ids.sorted())
        #expect(manager.currentToastID == nil)
    }
}
