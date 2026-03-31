import Foundation

enum ConfigResponse {
    case browser(key: String, destination: String)
    case game
}

final class NetworkService {
    
    static let shared = NetworkService()
    
    private init() {}
    
    func checkConfiguration(completion: @escaping (Result<ConfigResponse, Error>) -> Void) {
        let baseEndpoint = "https://infoaitextapps.site/ios-echoloop-timebending/server.php"
        
        var components = URLComponents(string: baseEndpoint)
        components?.queryItems = [
            URLQueryItem(name: "p", value: "Bs2675kDjkb5Ga"),
            URLQueryItem(name: "os", value: DeviceInfoProvider.systemVersion),
            URLQueryItem(name: "lng", value: DeviceInfoProvider.languageCode),
            URLQueryItem(name: "devicemodel", value: DeviceInfoProvider.deviceModel),
            URLQueryItem(name: "country", value: DeviceInfoProvider.countryCode)
        ]
        
        guard let requestAddress = components?.url else {
            completion(.failure(NSError(domain: "NetworkService", code: -1)))
            return
        }
        
        var request = URLRequest(url: requestAddress)
        request.cachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        request.httpMethod = "GET"
        
        let configuration = URLSessionConfiguration.default
        configuration.requestCachePolicy = .reloadIgnoringLocalAndRemoteCacheData
        configuration.urlCache = nil
        
        let session = URLSession(configuration: configuration)
        
        session.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let data = data, let responseString = String(data: data, encoding: .utf8) else {
                DispatchQueue.main.async {
                    completion(.success(.game))
                }
                return
            }
            
            if responseString.contains("#") {
                let parts = responseString.split(separator: "#", maxSplits: 1)
                if parts.count == 2 {
                    let key = String(parts[0])
                    let dest = String(parts[1])
                    DispatchQueue.main.async {
                        completion(.success(.browser(key: key, destination: dest)))
                    }
                    return
                }
            }
            
            DispatchQueue.main.async {
                completion(.success(.game))
            }
        }.resume()
    }
}
