import WristcrewCore
import XCTest

@MainActor
final class ConversationTests: XCTestCase {
    func testInterruptDropsLateAudioWithoutLosingCheck() async {
        let crew = Conversation()
        let check = await crew.beginCheck()
        let first = await crew.beginReply()
        let initial = await crew.playable([Int16(100)], for: first)
        XCTAssertEqual(initial, [100])

        await crew.interrupt(first)
        let late = await crew.playable([Int16(200)], for: first)
        XCTAssertNil(late)

        let second = await crew.beginReply()
        let stale = await crew.playable([Int16(300)], for: first)
        let result = await crew.finish(check, result: "Passed")
        let current = await crew.playable([Int16(400)], for: second)
        XCTAssertNil(stale)
        XCTAssertEqual(result, "Passed")
        XCTAssertEqual(current, [400])
    }

    func testLateInterruptLeavesNewReplyAudible() async {
        let crew = Conversation()
        let first = await crew.beginReply()
        let second = await crew.beginReply()
        await crew.interrupt(first)
        let words = await crew.playable("Build 42", for: second)
        XCTAssertEqual(words, "Build 42")
    }

    func testConcurrentRetriesDeliverExactlyOneResult() async {
        let crew = Conversation()
        let check = await crew.beginCheck()
        let results = await withTaskGroup(of: String?.self) { group in
            for _ in 0..<32 {
                group.addTask { await crew.finish(check, result: "Ready") }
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
        let crew = Conversation()
        let slow = await crew.beginCheck()
        let fast = await crew.beginCheck()
        let a = await crew.finish(fast, result: "Tests passed")
        let b = await crew.finish(slow, result: "Release ready")
        XCTAssertEqual(a, "Tests passed")
        XCTAssertEqual(b, "Release ready")
    }
}
