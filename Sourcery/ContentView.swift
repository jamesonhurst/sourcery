//
//  ContentView.swift
//  Sourcery
//
//  Created by Jameson Hurst on 5/19/26.
//

import FoundationModels
import SwiftUI

struct ContentView: View {
    @State private var query: String = ""
    @State private var results: [SearchResult] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    @State private var answerText: String = ""
    @State private var answerError: String?
    @State private var isGenerating = false

    private let searchService = SearchService()
    private let answerService = AnswerService()
    private let systemModel = SystemLanguageModel.default

    private var modelUnavailabilityMessage: String? {
        switch systemModel.availability {
        case .available:
            return nil
        case .unavailable(.appleIntelligenceNotEnabled):
            return "Turn on Apple Intelligence in Settings to see AI-generated answers."
        case .unavailable(.deviceNotEligible):
            return "On-device AI isn't supported on this device or simulator."
        case .unavailable(.modelNotReady):
            return "The on-device model is downloading. Try again in a moment."
        case .unavailable:
            return "The on-device model is currently unavailable."
        }
    }

    private var canSearch: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSearching
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    questionField
                    answerSection
                    sourcesSection
                }
                .padding()
            }
            .navigationTitle("Sourcery")
            .alert(
                "Search Failed",
                isPresented: errorBinding,
                presenting: errorMessage
            ) { _ in
                Button("OK", role: .cancel) { }
            } message: { message in
                Text(message)
            }
        }
    }

    private var questionField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Question")
                .font(.headline)

            HStack(spacing: 8) {
                TextField("Ask anything…", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit(performSearch)
                    .disabled(isSearching)

                Button("Search", action: performSearch)
                    .buttonStyle(.borderedProminent)
                    .disabled(!canSearch)
            }
        }
    }

    private var answerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Answer")
                .font(.headline)

            answerContent
        }
    }

    @ViewBuilder
    private var answerContent: some View {
        if let message = modelUnavailabilityMessage {
            ContentUnavailableView(
                "AI unavailable",
                systemImage: "sparkles.slash",
                description: Text(message)
            )
            .frame(maxWidth: .infinity)
        } else if let answerError {
            ContentUnavailableView(
                "Couldn't generate answer",
                systemImage: "exclamationmark.triangle",
                description: Text(answerError)
            )
            .frame(maxWidth: .infinity)
        } else if !answerText.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(answerText)
                    .font(.body)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if isGenerating {
                    ProgressView()
                        .controlSize(.small)
                }
            }
        } else if isGenerating {
            HStack {
                Spacer()
                ProgressView()
                    .controlSize(.large)
                Spacer()
            }
            .padding(.vertical, 32)
        } else {
            ContentUnavailableView(
                "No answer yet",
                systemImage: "sparkles",
                description: Text("Ask a question to see a grounded answer here.")
            )
            .frame(maxWidth: .infinity)
        }
    }

    private var sourcesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sources")
                .font(.headline)

            if isSearching {
                HStack {
                    Spacer()
                    ProgressView()
                        .controlSize(.large)
                    Spacer()
                }
                .padding(.vertical, 32)
            } else if results.isEmpty {
                ContentUnavailableView(
                    "No sources yet",
                    systemImage: "link",
                    description: Text("Search results will appear here.")
                )
                .frame(maxWidth: .infinity)
            } else {
                VStack(spacing: 8) {
                    ForEach(results) { result in
                        sourceRow(result)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func sourceRow(_ result: SearchResult) -> some View {
        if let url = URL(string: result.link) {
            Link(destination: url) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    if let snippet = result.snippet {
                        Text(snippet)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                    }

                    Text(url.host() ?? result.link)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(.background.secondary, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func performSearch() {
        guard canSearch else { return }
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        Task {
            results = []
            answerText = ""
            answerError = nil
            isSearching = true

            do {
                results = try await searchService.search(query: trimmed)
            } catch {
                isSearching = false
                errorMessage = describe(error)
                return
            }
            isSearching = false

            guard !results.isEmpty, modelUnavailabilityMessage == nil else { return }
            await generateAnswer(question: trimmed, results: results)
        }
    }

    private func generateAnswer(question: String, results: [SearchResult]) async {
        isGenerating = true
        defer { isGenerating = false }
        do {
            for try await partial in answerService.streamAnswer(question: question, results: results) {
                answerText = partial
            }
        } catch {
            answerError = error.localizedDescription
        }
    }

    private func describe(_ error: any Error) -> String {
        if let searchError = error as? SearchService.SearchError {
            switch searchError {
            case .missingAPIKey:
                return "Add your SerpApi key in APIKeys.swift."
            case .invalidURL:
                return "Couldn't build the request URL."
            case .invalidResponse(let statusCode):
                return "Search server returned status \(statusCode)."
            }
        }
        return error.localizedDescription
    }
}

#Preview {
    ContentView()
}
