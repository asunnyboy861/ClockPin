import Foundation

@Observable
final class FeedbackService {
    var isSending: Bool = false
    var sendError: String? = nil
    var sendSuccess: Bool = false

    private let backendURL: String

    init(backendURL: String = "https://feedback-board.iocompile67692.workers.dev") {
        self.backendURL = backendURL
    }

    func submitFeedback(appName: String, email: String, message: String) async -> Bool {
        isSending = true
        sendError = nil
        sendSuccess = false

        guard let url = URL(string: "\(backendURL)/api/feedback") else {
            sendError = "Invalid URL"
            isSending = false
            return false
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: String] = [
            "appName": appName,
            "email": email,
            "message": message
        ]

        do {
            request.httpBody = try JSONEncoder().encode(body)
            let (_, response) = try await URLSession.shared.data(for: request)

            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                sendSuccess = true
                isSending = false
                return true
            } else {
                sendError = "Server error"
                isSending = false
                return false
            }
        } catch {
            sendError = error.localizedDescription
            isSending = false
            return false
        }
    }
}
