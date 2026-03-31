import UIKit

struct DeviceInfoProvider {
    
    static var systemVersion: String {
        UIDevice.current.systemVersion
    }
    
    static var languageCode: String {
        guard let language = Locale.preferredLanguages.first else { return "en" }
        if let dashIndex = language.firstIndex(of: "-") {
            return String(language[..<dashIndex])
        }
        return language
    }
    
    static var deviceModel: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let machineMirror = Mirror(reflecting: systemInfo.machine)
        let identifier = machineMirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        return identifier.lowercased()
    }
    
    static var countryCode: String {
        Locale.current.region?.identifier ?? "US"
    }
}
