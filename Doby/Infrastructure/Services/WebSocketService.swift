import Foundation
import Observation
import os

@MainActor
@Observable
final class WebSocketService {
    var isConnected = false

    var onMessage: ((Message) -> Void)?

    private var socketTask: URLSessionWebSocketTask?

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let logger = LogService.shared.network

    private var socketURL: URL? {
        var components = URLComponents(
            url: APIConstants.getImageBaseURL(),
            resolvingAgainstBaseURL: false
        )

        if components?.scheme == "https" {
            components?.scheme = "wss"
        } else {
            components?.scheme = "ws"
        }

        components?.path = "/chats/routing/"

        return components?.url
    }

    func connect() {
        guard socketTask == nil else { return }
        guard let socketURL else {
            logger.error("WebSocket connect failed: invalid socket URL")
            return
        }

        var request = URLRequest(url: socketURL)
        request.timeoutInterval = 30

        socketTask = URLSession.shared.webSocketTask(with: request)
        socketTask?.resume()

        isConnected = true

        listen()

        logger.info("WebSocket connected")
    }

    func disconnect() {
        socketTask?.cancel(with: .goingAway, reason: nil)
        socketTask = nil

        isConnected = false

        logger.info("WebSocket disconnected")
    }

    func send(message: Message) {
        guard let socketTask else {
            logger.error("WebSocket send failed: socket is not connected")
            return
        }

        do {
            let data = try encoder.encode(message)

            socketTask.send(.data(data)) { [logger] error in
                if let error {
                    logger.error("WebSocket send error: \(error.localizedDescription, privacy: .public)")
                }
            }
        } catch {
            logger.error("WebSocket encoding error: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func listen() {
        socketTask?.receive { [weak self] result in
            Task { @MainActor [weak self] in
                guard let self else { return }

                switch result {
                case .success(let message):
                    switch message {
                    case .data(let data):
                        self.handleData(data)
                    case .string(let text):
                        self.handleString(text)
                    @unknown default:
                        break
                    }
                    self.listen()
                case .failure(let error):
                    self.logger.error("WebSocket receive error: \(error.localizedDescription, privacy: .public)")
                    self.isConnected = false
                    self.socketTask = nil
                }
            }
        }
    }

    private func handleData(_ data: Data) {
        do {
            let message = try decoder.decode(Message.self, from: data)
            onMessage?(message)
        } catch {
            logger.error("WebSocket decoding error: \(error.localizedDescription, privacy: .public)")
        }
    }

    private func handleString(_ text: String) {
        #if DEBUG
        logger.debug("WebSocket received text frame (\(text.count) chars)")
        #endif
    }
}
