# Sourcery

**On-device retrieval-augmented generation for iOS, using Apple's Foundation Models framework and SerpApi.**

Ask a question. Sourcery retrieves live web results, then uses the on-device language model in Apple Intelligence to synthesize a grounded answer with inline citations. No server, no cloud LLM, no API keys leaving the device for the generation step.

![Sourcery demo](docs/demo.gif)

## Why this exists

Apple Intelligence put a capable language model on every recent iPhone, iPad, and Mac through the Foundation Models framework. That model is private and fast, but it has one hard limitation: it cannot reach the web. It only knows what it was trained on.

That gap is the interesting part. Any iOS app that wants to answer questions about current information, prices, local recommendations, or anything time-sensitive needs a retrieval layer to feed the model fresh, real-world data. This is the retrieval-augmented generation (RAG) pattern, and it is exactly what powers search-grounded AI products on the web.

Sourcery is the smallest honest version of that pattern on iOS: SerpApi handles retrieval, Foundation Models handles synthesis, and the two are wired together in about 350 lines of Swift.

## How it works

```
User question
      |
      v
  SerpApi  ──────────>  Top results (title, snippet, link)
      |
      v
  Build a grounded prompt from the top N results
      |
      v
  Foundation Models (on-device)  ──────────>  Streamed answer with [1][2][3] citations
```

1. The user types a question and taps Search.
2. `SearchService` calls SerpApi's Google engine and decodes the organic results.
3. `AnswerService` builds a prompt from the top results and asks the on-device model to answer using only those sources, citing each claim inline.
4. The answer streams into the UI token by token, with the source cards shown below so the citations map to real, tappable results.

## Stack

- **Swift 6** with strict concurrency
- **SwiftUI** targeting **iOS 26**
- **Foundation Models** for on-device synthesis (`SystemLanguageModel`, `LanguageModelSession`)
- **SerpApi** for web retrieval
- No third-party dependencies

## Running it

1. Clone the repo and open `Sourcery.xcodeproj` in Xcode 26 or later.
2. Get a free API key from [serpapi.com](https://serpapi.com).
3. Copy `APIKeys.example.swift` to `APIKeys.swift` and paste in your key. `APIKeys.swift` is gitignored, so your key stays local.
4. Run on a physical device with Apple Intelligence enabled (iPhone 15 Pro or newer). The on-device model is not available in the Simulator, so the Answer section will show an unavailable state there. Search and retrieval still work in the Simulator.

## A note on the Foundation Models streaming API

Foundation Models is new enough that most code examples (and most AI coding assistants) get its streaming API wrong. The non-obvious detail: iterating a `LanguageModelSession.ResponseStream` does not yield `String` values. It yields `Snapshot` objects, where `snapshot.content` holds the cumulative response so far. Each snapshot is the whole answer up to that point, not a delta to append.

If you assume it streams raw string deltas (which is the common pattern in most LLM SDKs), it will not compile, and if you work around the compiler the wrong way you will get garbled, duplicated text. Reading the current Apple documentation rather than relying on prior assumptions was the fix. This is the kind of friction worth documenting for other Swift developers adopting the framework.

## What I would build next

This is deliberately a single-screen demo. The natural extensions, roughly in order of usefulness:

- **More engines.** SerpApi supports Maps, Shopping, YouTube, News, Scholar, and more. A shopping comparison or local-results demo would each make a strong standalone example.
- **Structured output.** Foundation Models supports `@Generable` for typed responses. The answer could be parsed into a structured object (a ranked list, a comparison table) instead of free text.
- **Better synthesis prompting.** The current prompt produces solid grounded answers; tuning it toward consolidated, single-narrative responses versus per-source summaries is a quick win.
- **A Mac and visionOS target.** The same code is close to running on other Apple platforms with minimal changes.

## License

MIT
