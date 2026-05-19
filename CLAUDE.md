# Project Context

## What this is
A SwiftUI demo pairing SerpApi (web search) with Foundation Models (on-device LLM) for retrieval-augmented generation on iOS. User types a question → app retrieves search results → Foundation Models synthesizes a grounded answer with sources cited inline.

## Required first actions, every session
Before writing ANY code, execute these in order:
1. Use the DocumentationSearch tool (if available via Xcode MCP) to find the current latest stable versions of Swift, iOS, SwiftUI, and Xcode. If DocumentationSearch is not available, fetch from swift.org and developer.apple.com directly.
2. Confirm the versions to the user, and confirm that the project will target the latest stable versions of all of the above with no backwards compatibility, using the most modern APIs, patterns, and language features Apple currently recommends.
3. Proceed only after the user confirms.

## Ongoing rule
Before using any Apple framework or API in code, check the current Apple documentation and implement using the most modern APIs, patterns, and language features Apple currently recommends. This applies especially to Foundation Models, which is new.

## Scope
One screen, one engine (Google), one feature. API key in a .gitignored file; README notes Keychain for production. Not a production app.