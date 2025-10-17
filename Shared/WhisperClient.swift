import Foundation
import Security

enum WhisperError: Error {
    case network(Error)
    case server(statusCode: Int)
    case decoding
    case noAPIKey
    case noAudioData
    case invalidResponse
    
    var localizedDescription: String {
        switch self {
        case .network(let error):
            return "Network error: \(error.localizedDescription)"
        case .server(let code):
            return "Server error: HTTP \(code)"
        case .decoding:
            return "Failed to decode response"
        case .noAPIKey:
            return "No API key found. Please set up in main app."
        case .noAudioData:
            return "No audio data to transcribe"
        case .invalidResponse:
            return "Invalid response from server"
        }
    }
}

class WhisperClient {
    private let session: URLSession
    private let endpoint = URL(string: "https://api.groq.com/openai/v1/audio/transcriptions")!
    
    init(timeout: TimeInterval = 60) {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout
        configuration.waitsForConnectivity = true
        self.session = URLSession(configuration: configuration)
    }
    
    func transcribe(audioFileURL: URL, language: VoiceLanguage = .english, completion: @escaping (Result<String, WhisperError>) -> Void) {
        // Check if API key exists
        guard let apiKey = KeychainHelper.shared.read(key: "GROQ_API_KEY") else {
            completion(.failure(.noAPIKey))
            return
        }
        
        // Check if audio file exists and has content
        guard FileManager.default.fileExists(atPath: audioFileURL.path),
              let audioData = try? Data(contentsOf: audioFileURL),
              !audioData.isEmpty else {
            completion(.failure(.noAudioData))
            return
        }
        
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        // Create multipart form data
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // Add audio file
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(audioFileURL.lastPathComponent)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: audio/m4a\r\n\r\n".data(using: .utf8)!)
        body.append(audioData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add model parameter
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n".data(using: .utf8)!)
        body.append("whisper-large-v3".data(using: .utf8)!)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add response format
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"response_format\"\r\n\r\n".data(using: .utf8)!)
        body.append("json".data(using: .utf8)!)
        body.append("\r\n".data(using: .utf8)!)
        
        // Add language parameter if specified
        if language != .autoDetect {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"language\"\r\n\r\n".data(using: .utf8)!)
            body.append(language.code.data(using: .utf8)!)
            body.append("\r\n".data(using: .utf8)!)
        }
        
        // Close boundary
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        let task = session.dataTask(with: request) { data, response, error in
            if let networkError = error {
                completion(.failure(.network(networkError)))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse else {
                completion(.failure(.invalidResponse))
                return
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                completion(.failure(.server(statusCode: httpResponse.statusCode)))
                return
            }
            
            guard let responseData = data else {
                completion(.failure(.decoding))
                return
            }
            
            // Parse JSON response
            do {
                if let json = try JSONSerialization.jsonObject(with: responseData) as? [String: Any],
                   let text = json["text"] as? String {
                    let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
                    completion(.success(trimmedText))
                } else {
                    completion(.failure(.decoding))
                }
            } catch {
                completion(.failure(.decoding))
            }
        }
        
        task.resume()
    }
}

// MARK: - KeychainHelper
class KeychainHelper {
    static let shared = KeychainHelper()
    private init() {}
    
    func save(key: String, value: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        // Delete existing item first
        SecItemDelete(query as CFDictionary)
        
        // Add new item
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func read(key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess,
           let data = dataTypeRef as? Data,
           let value = String(data: data, encoding: .utf8) {
            return value
        }
        
        return nil
    }
    
    func delete(key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}\