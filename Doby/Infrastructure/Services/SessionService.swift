import Foundation
import Observation

@MainActor
@Observable
final class SessionService {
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
        let defualts = UserDefaults.standard
        self.isRegistered = defualts.bool(forKey: regStorageKey)
        self.isAuthenticated = defualts.bool(forKey: authStorageKey)
        self.currentUserUUID = defualts.string(forKey: currentUserUUIDKey)
    }
    
    func start(userUUID: String) {
        let userUUID = userUUID
        UserDefaults.standard.set(userUUID, forKey: currentUserUUIDKey)
        isRegistered = true
        isAuthenticated = true
    }
    
    func clear() {
        currentUserUUID = nil
        UserDefaults.standard.removeObject(forKey: currentUserUUIDKey)
        isAuthenticated = false
    }
    
    func setAuthenticated(_ value: Bool) {
        isAuthenticated = value
        persist()
    }
    
    func setRegistered(_ value: Bool) {
        isRegistered = value
        persist()
    }
    
    private func persist() {
        let defaults = UserDefaults.standard
        defaults.set(isRegistered, forKey: regStorageKey)
        defaults.set(isAuthenticated, forKey: authStorageKey)
    }
}
