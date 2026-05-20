import Foundation

struct SearchResult: Decodable, Identifiable, Sendable {
    let position: Int
    let title: String
    let link: String
    let snippet: String?

    var id: Int { position }
}

struct SerpApiResponse: Decodable, Sendable {
    let organicResults: [SearchResult]

    enum CodingKeys: String, CodingKey {
        case organicResults = "organic_results"
    }
}
