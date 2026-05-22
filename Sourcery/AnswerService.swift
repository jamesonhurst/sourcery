import Foundation
import FoundationModels

struct AnswerService: Sendable {
    static let maxSources = 3
    static let perSnippetCharLimit = 600

    private static let instructions = """
        Answer the user's question using ONLY the numbered search results provided. \
        Cite every claim inline using [1], [2], or [3] to indicate the source that supports it. \
        If the sources do not answer the question, say so directly. Be concise — under 150 words.
        """

    func streamAnswer(question: String, results: [SearchResult]) -> AsyncThrowingStream<String, any Error> {
        let prompt = Self.buildPrompt(
            question: question,
            results: Array(results.prefix(Self.maxSources))
        )
        return AsyncThrowingStream { continuation in
            Task {
                let session = LanguageModelSession(instructions: Self.instructions)
                do {
                    for try await snapshot in session.streamResponse(to: prompt) {
                        continuation.yield(snapshot.content)
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    private static func buildPrompt(question: String, results: [SearchResult]) -> String {
        let context = results.enumerated().map { index, result in
            let snippet = result.snippet.map { truncate($0, to: perSnippetCharLimit) } ?? "(no snippet)"
            return "[\(index + 1)] \(result.title)\n\(snippet)"
        }.joined(separator: "\n\n")

        return """
            Question: \(question)

            Sources:
            \(context)

            Answer the question using only these sources. Cite each claim inline with [1], [2], or [3].
            """
    }

    private static func truncate(_ text: String, to maxChars: Int) -> String {
        guard text.count > maxChars else { return text }
        return String(text.prefix(maxChars)) + "…"
    }
}
