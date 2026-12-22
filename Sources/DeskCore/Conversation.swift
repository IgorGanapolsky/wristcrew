import Foundation

/// One conversation owns a playback channel and an independent set of pending checks.
public actor Conversation {
    public struct Reply: Equatable, Sendable {
        fileprivate let id = UUID()
    }

    public struct Check: Hashable, Sendable {
        fileprivate let id = UUID()
    }

    private var activeReply: Reply?
    private var pending: Set<Check> = []

    public init() {}

    public func beginReply() -> Reply {
        let reply = Reply()
        activeReply = reply
        return reply
    }

    /// A delayed interruption belongs to the reply the listener heard.
    public func interrupt(_ reply: Reply) {
        if activeReply == reply { activeReply = nil }
    }

    /// Check the reply at playback time so late chunks from a previous turn stay silent.
    public func playable<Chunk: Sendable>(_ chunk: Chunk, for reply: Reply) -> Chunk? {
        activeReply == reply ? chunk : nil
    }

    public func beginCheck() -> Check {
        let check = Check()
        pending.insert(check)
        return check
    }

    /// Consuming the check and accepting its result happen in the same actor turn.
    public func finish(_ check: Check, result: String) -> String? {
        guard pending.remove(check) != nil else { return nil }
        return result
    }
}
