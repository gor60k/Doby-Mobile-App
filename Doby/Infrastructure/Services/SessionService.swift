import Foundation
import Observation

@MainActor
@Observable
final class SessionService {
    private let defaults: UserDefaults?
    private let authStorageKey = "isAuthenticated" 
    private let regStorageKey = "isRegistered"
    private let currentUserUUIDKey = "isCurrentUserUUID"
    
    private(set) var currentUserUUID: String?
    
    var isRegistered: Bool {
        didSet { persist() }
    }
    
    var isAuthenticated: Bool {
        didSet { persist() }
    }
    
    init() {
        let defaults = UserDefaults.standard
        self.defaults = defaults
        self.isRegistered = defaults.bool(forKey: regStorageKey)
        self.isAuthenticated = defaults.bool(forKey: authStorageKey)
        self.currentUserUUID = defaults.string(forKey: currentUserUUIDKey)
    }

    init(
        isRegistered: Bool = true,
        isAuthenticated: Bool = true,
        currentUserUUID: String? = nil,
        defaults: UserDefaults? = nil
    ) {
        self.defaults = defaults
        self.isRegistered = isRegistered
        self.isAuthenticated = isAuthenticated
        self.currentUserUUID = currentUserUUID
    }
    
    func start(userUUID: String) {
        currentUserUUID = userUUID
        defaults?.set(userUUID, forKey: currentUserUUIDKey)
        isRegistered = true
        isAuthenticated = true
    }
    
    func clear() {
        currentUserUUID = nil
        defaults?.removeObject(forKey: currentUserUUIDKey)
        isAuthenticated = false
    }
    
    func setAuthenticated(_ value: Bool) {
        isAuthenticated = value
    }
    
    func setRegistered(_ value: Bool) {
        isRegistered = value
    }
    
    private func persist() {
        defaults?.set(isRegistered, forKey: regStorageKey)
        defaults?.set(isAuthenticated, forKey: authStorageKey)
    }
}
