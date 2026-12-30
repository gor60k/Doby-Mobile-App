import Foundation
import Observation

@MainActor
@Observable
final class ChatViewModel: ViewModel {
    private let storage: ChatStorage
    private let socket: WebSocketService
    
    let chatId: Int
    
    init(
        storage: ChatStorage,
        socket: WebSocketService,
        chatId: Int
    ) {
        self.storage = storage
        self.socket = socket
        self.chatId = chatId
    }
    
    func start() {
        storage.start(chatID: Int64(chatId))
        socket.connect()
    }

    func stop() {
        socket.disconnect()
        storage.stop()
    }
}
