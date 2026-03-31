import Foundation

final class StorageService {
    
    static let shared = StorageService()
    
    private let defaults = UserDefaults.standard
    
    private enum Keys {
        static let accessKey = "access_key_stored"
        static let destination = "destination_stored"
        static let keyUsedFlag = "key_used_flag"
    }
    
    private init() {}
    
    func saveAccessKey(_ key: String) {
        defaults.set(key, forKey: Keys.accessKey)
    }
    
    func getAccessKey() -> String? {
        defaults.string(forKey: Keys.accessKey)
    }
    
    func saveDestination(_ dest: String) {
        defaults.set(dest, forKey: Keys.destination)
    }
    
    func getDestination() -> String? {
        defaults.string(forKey: Keys.destination)
    }
    
    func isFirstLaunchWithKey() -> Bool {
        guard getAccessKey() != nil else { return false }
        return !defaults.bool(forKey: Keys.keyUsedFlag)
    }
    
    func markKeyUsed() {
        defaults.set(true, forKey: Keys.keyUsedFlag)
    }
    
    func resetAll() {
        defaults.removeObject(forKey: Keys.accessKey)
        defaults.removeObject(forKey: Keys.destination)
        defaults.removeObject(forKey: Keys.keyUsedFlag)
    }
}
