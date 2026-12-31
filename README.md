# Wristcrew

**Interrupt the answer. Keep the work going.**

Wristcrew is a voice assistant for iPhone and Apple Watch. Imagine asking whether a release is ready, realizing you need to check the build number first, and getting both answers without starting over.

> **You** Is the Comet release ready?  
> **Crew** I’m checking the device tests. The last build was…  
> **You** Wait, which build?  
> **Crew** Comet 1.4, build 42.  
> **Update** Device tests passed. Comet 1.4 is ready.

## Wristcrew Beta waitlist

Wristcrew Beta is in development for iPhone (planned first via TestFlight, then the App Store) and Mac, with Sign in with Apple, explicit consent, privacy controls, and per-user data isolation. Apple Watch support is planned. Neither app is on the App Store yet—[join the Wristcrew Beta waitlist](https://wristcrew.app/#waitlist).

## Try the conversation

This public Swift demo simulates the exchange above with a fictional project. It runs offline in a terminal and needs no API key, microphone or Apple account. It was tested on macOS with Swift 6.4, and on Linux with Swift 6.0.

```sh
git clone https://github.com/IgorGanapolsky/wristcrew.git
cd wristcrew
swift run WristcrewDemo
swift test
```

Watch for the missing end of the first sentence. The demo sends those words after the interruption. The player discards them, the new answer comes through, and the original check reports its result once.

## How the interruption works

The [conversation actor](Sources/WristcrewCore/Conversation.swift) gives each spoken reply its own identity. A background check gets a separate identity. That small distinction lets the listener steer the conversation while the check finishes.

| Event | What the listener hears |
| --- | --- |
| A late audio chunk arrives for an interrupted reply | Silence |
| A delayed stop arrives for the previous reply | The current answer keeps playing |
| Two checks finish out of order | Each result follows its own check |
| Several callbacks repeat the same result | One update |

Explore the [scripted conversation](Sources/WristcrewDemo/main.swift) or the [four regression tests](Tests/WristcrewCoreTests/ConversationTests.swift). Try moving the interruption after the second reply begins. The old stop should leave the new answer intact.

## About this preview

This repository demonstrates turn handling in memory. The iOS and watchOS apps, Siri actions, speech streaming and connected project data are developed separately. The demo does not install an app or register a Siri shortcut.

**What would you ask while a check is running?** [Share a fictional example](https://github.com/IgorGanapolsky/wristcrew/issues/new) with the two questions and the result you expect. Please keep real project data and credentials private.

Wristcrew is an independent project. Siri, iPhone and Apple Watch are trademarks of Apple Inc.
