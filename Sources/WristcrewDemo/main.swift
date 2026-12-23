import WristcrewCore

let crew = Conversation()

func play(_ text: String, for reply: Conversation.Reply) async {
    if let words = await crew.playable(text, for: reply) {
        print("Crew   \(words)")
    }
}

print("You    Is the Comet release ready?")
let check = await crew.beginCheck()

// A local fixture controls when the background result arrives. No timers or network.
let (events, source) = AsyncStream<String>.makeStream()
let worker = Task {
    for await result in events {
        if let update = await crew.finish(check, result: result) {
            print("Update \(update)")
        }
    }
}

let first = await crew.beginReply()
await play("I’m checking the device tests. The last build was…", for: first)
print("You    Wait, which build?")
await crew.interrupt(first)

let second = await crew.beginReply()
await play("…published this morning.", for: first)  // Late audio is dropped.
await play("Comet 1.4, build 42.", for: second)

source.yield("Device tests passed. Comet 1.4 is ready.")
source.finish()
await worker.value
