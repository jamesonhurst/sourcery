import Foundation

struct SearchService: Sendable {
    enum SearchError: Error {
        case missingAPIKey
        case invalidURL
        case invalidResponse(statusCode: Int)
    }

    private let apiKey: String
    private let session: URLSession
    private let endpoint = URL(string: "https://serpapi.com/search")!

    init(apiKey: String = APIKeys.serpApi, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }

    func search(query: String) async throws -> [SearchResult] {
        guard !apiKey.isEmpty, apiKey != "YOUR_SERPAPI_KEY_HERE" else {
            throw SearchError.missingAPIKey
        }

        var components = URLComponents(url: endpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = [
            URLQueryItem(name: "engine", value: "google"),
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "num", value: "5"),
            URLQueryItem(name: "api_key", value: apiKey),
        ]

        guard let url = components?.url else {
            throw SearchError.invalidURL
        }

        let (data, response) = try await session.data(from: url)

        guard let http = response as? HTTPURLResponse else {
            throw SearchError.invalidResponse(statusCode: -1)
        }
        guard (200..<300).contains(http.statusCode) else {
            throw SearchError.invalidResponse(statusCode: http.statusCode)
        }

        return try JSONDecoder().decode(SerpApiResponse.self, from: data).organicResults
    }
}
