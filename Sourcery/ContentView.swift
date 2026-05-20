//
//  ContentView.swift
//  Sourcery
//
//  Created by Jameson Hurst on 5/19/26.
//

import SwiftUI

struct ContentView: View {
    @State private var query: String = ""

    private var canSearch: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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

            ContentUnavailableView(
                "No sources yet",
                systemImage: "link",
                description: Text("Search results will appear here.")
            )
            .frame(maxWidth: .infinity)
        }
    }

    private func performSearch() {
        guard canSearch else { return }
    }
}

#Preview {
    ContentView()
}
