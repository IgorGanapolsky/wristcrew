import DeskCore
import XCTest

@MainActor
final class ConversationTests: XCTestCase {
    func testInterruptDropsLateAudioWithoutLosingCheck() async {
        let desk = Conversation()
        let check = await desk.beginCheck()
        let first = await desk.beginReply()
        let initial = await desk.playable([Int16(100)], for: first)
        XCTAssertEqual(initial, [100])

        await desk.interrupt(first)
        let late = await desk.playable([Int16(200)], for: first)
        XCTAssertNil(late)

        let second = await desk.beginReply()
        let stale = await desk.playable([Int16(300)], for: first)
        let result = await desk.finish(check, result: "Passed")
        let current = await desk.playable([Int16(400)], for: second)
        XCTAssertNil(stale)
        XCTAssertEqual(result, "Passed")
        XCTAssertEqual(current, [400])
    }

    func testLateInterruptLeavesNewReplyAudible() async {
        let desk = Conversation()
        let first = await desk.beginReply()
        let second = await desk.beginReply()
        await desk.interrupt(first)
        let words = await desk.playable("Build 42", for: second)
        XCTAssertEqual(words, "Build 42")
    }

    func testConcurrentRetriesDeliverExactlyOneResult() async {
        let desk = Conversation()
        let check = await desk.beginCheck()
        let results = await withTaskGroup(of: String?.self) { group in
            for _ in 0..<32 {
                group.addTask { await desk.finish(check, result: "Ready") }
            }
            var accepted: [String] = []
            for await result in group {
                if let result { accepted.append(result) }
            }
            return accepted
        }
        XCTAssertEqual(results, ["Ready"])
    }

    func testChecksCanFinishOutOfOrder() async {
        let desk = Conversation()
        let slow = await desk.beginCheck()
        let fast = await desk.beginCheck()
        let a = await desk.finish(fast, result: "Tests passed")
        let b = await desk.finish(slow, result: "Release ready")
        XCTAssertEqual(a, "Tests passed")
        XCTAssertEqual(b, "Release ready")
    }
}
