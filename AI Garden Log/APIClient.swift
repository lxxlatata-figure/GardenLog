import Foundation

struct APIClient {
    static let shared = APIClient()

    // iOS Simulator can use localhost. A real iPhone should use your computer LAN IP, for example:
    // http://192.168.1.8:8080/api
    var baseURL = URL(string: "http://localhost:8080/api/")!

    private let session = URLSession.shared
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private init() {
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = .current
        dateFormatter.dateFormat = "yyyy-MM-dd"

        encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .formatted(dateFormatter)

        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .formatted(dateFormatter)
    }

    func fetchPlants() async throws -> [Plant] {
        try await request(path: "/plants")
    }

    func createPlant(_ plant: Plant) async throws -> Plant {
        try await request(path: "/plants", method: "POST", body: plant)
    }

    func fetchLogs(plantId: UUID) async throws -> [GrowthLog] {
        try await request(path: "/plants/\(plantId.uuidString.lowercased())/logs")
    }

    func createGrowthLog(_ log: GrowthLog) async throws -> GrowthLog {
        try await request(path: "/plants/\(log.plantId.uuidString.lowercased())/logs", method: "POST", body: log)
    }

    func fetchAISuggestion(plantId: UUID) async throws -> String {
        let response: AISuggestionResponse = try await request(path: "/plants/\(plantId.uuidString.lowercased())/ai-suggestion")
        return response.suggestion
    }

    func fetchWeatherReminder(plantId: UUID, latitude: Double = 31.2304, longitude: Double = 121.4737) async throws -> WeatherReminder {
        try await request(path: "/plants/\(plantId.uuidString.lowercased())/weather-reminder?latitude=\(latitude)&longitude=\(longitude)")
    }

    private func request<Response: Decodable>(
        path: String,
        method: String = "GET"
    ) async throws -> Response {
        let url = endpoint(path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        return try await send(request)
    }

    private func request<Body: Encodable, Response: Decodable>(
        path: String,
        method: String,
        body: Body
    ) async throws -> Response {
        let url = endpoint(path)
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(body)

        return try await send(request)
    }

    private func send<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode) else {
            throw URLError(.badServerResponse)
        }

        return try decoder.decode(Response.self, from: data)
    }

    private func endpoint(_ path: String) -> URL {
        let relativePath = path.hasPrefix("/") ? String(path.dropFirst()) : path
        return URL(string: relativePath, relativeTo: baseURL)!
    }
}
