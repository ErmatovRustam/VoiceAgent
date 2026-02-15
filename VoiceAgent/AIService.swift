import Foundation

class AIService {
    
    static let shared = AIService()
    
    private let baseURL = "http://127.0.0.1:3000/api/transform"
    
    func transformText(_ text: String, type: String) async throws -> String {
        
        guard let url = URL(string: baseURL) else {
            throw URLError(.badURL)
        }
        
        let requestBody: [String: Any] = [
            "text": text,
            "type": type
        ]
        
        let jsonData = try JSONSerialization.data(withJSONObject: requestBody)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        if httpResponse.statusCode != 200 {
            let errorString = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("Backend error:", errorString)
            throw NSError(domain: "Backend", code: httpResponse.statusCode)
        }
        
        let decoded = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        
        if let result = decoded?["text"] as? String {
            return result.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        
        throw NSError(domain: "AIService", code: -1)
    }
}
