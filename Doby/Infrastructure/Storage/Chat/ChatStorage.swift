import Foundation
import GRDB
import Observation
import os

@MainActor
@Observable
final class ChatStorage {
    var chats: [ChatRecord] = []
    var messages: [MessageRecord] = []
    var participants: [UserRecord] = []

    @ObservationIgnored private var observationTask: Task<Void, Never>?
    @ObservationIgnored private var chatsObservationTask: Task<Void, Never>?
    @ObservationIgnored private var participantsObservationTask: Task<Void, Never>?
    private var currentChatID: Int64?

    private let actor: ChatStorageActor
    private let logService = LogService.shared

    init(actor: ChatStorageActor) {
        self.actor = actor
    }

    func sync(
        chat: ChatRecord,
        participants: [UserRecord],
        messages: [MessageRecord]
    ) async throws {
        try await actor.sync(
            chat: chat,
            participants: participants,
            messages: messages
        )
    }

    func saveMessage(_ message: MessageRecord) async throws {
        try await actor.saveMessage(message)
    }

    func start(chatID: Int64) {
        guard currentChatID != chatID else { return }

        stop()
        currentChatID = chatID

        let chatsSource = actor.observeChats()
        chatsObservationTask = Task { [weak self] in
            guard let self else { return }

            do {
                for try await chats in chatsSource {
                    if Task.isCancelled { return }
                    self.chats = chats
                }
            } catch is CancellationError {
                return
            } catch {
                self.logService.database.error("Chats observation failed: \(error.localizedDescription)")
            }
        }

        let participantsSource = actor.observeParticipants(from: chatID)
        participantsObservationTask = Task { [weak self] in
            guard let self else { return }

            do {
                for try await users in participantsSource {
                    guard self.currentChatID == chatID, !Task.isCancelled else { return }
                    self.participants = users
                }
            } catch is CancellationError {
                return
            } catch {
                self.logService.database.error("Participants observation failed: \(error.localizedDescription)")
            }
        }

        let messagesSource = actor.observeMessages(from: chatID)
        observationTask = Task { [weak self] in
            guard let self else { return }

            do {
                for try await messages in messagesSource {
                    guard self.currentChatID == chatID, !Task.isCancelled else { return }
                    self.messages = messages
                }
            } catch is CancellationError {
                return
            } catch {
                self.logService.database.error("Messages observation failed: \(error.localizedDescription)")
            }
        }
    }

    func stop() {
        observationTask?.cancel()
        observationTask = nil

        chatsObservationTask?.cancel()
        chatsObservationTask = nil

        participantsObservationTask?.cancel()
        participantsObservationTask = nil

        currentChatID = nil
        messages = []
        participants = []
    }
}
