//
// Copyright 2025 Element Creations Ltd.
// Copyright 2025 New Vector Ltd.
//
// SPDX-License-Identifier: AGPL-3.0-only OR LicenseRef-Element-Commercial.
// Please see LICENSE files in the repository root for full details.
//

import CFNetwork
import Foundation

extension URLSessionConfiguration {
    /// Applies a static HTTP/HTTPS proxy for all requests.
    ///
    /// The accepted formats are:
    /// - `proxy.example.com:8080`
    /// - `http://proxy.example.com:8080`
    /// - `https://proxy.example.com:8080`
    func applyProxyAddress(_ proxyAddress: String?) {
        guard let settings = Self.connectionProxyDictionary(for: proxyAddress) else {
            connectionProxyDictionary = nil
            return
        }
        
        connectionProxyDictionary = settings
    }
    
    private static func connectionProxyDictionary(for proxyAddress: String?) -> [AnyHashable: Any]? {
        guard let proxyAddress else { return nil }
        
        let trimmed = proxyAddress.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        
        let candidate = trimmed.contains("://") ? trimmed : "http://\(trimmed)"
        guard let components = URLComponents(string: candidate),
              let host = components.host else {
            return nil
        }
        
        let defaultPort = components.scheme?.lowercased() == "https" ? 443 : 80
        let port = components.port ?? defaultPort
        
        return [
            kCFNetworkProxiesHTTPEnable as String: 1,
            kCFNetworkProxiesHTTPProxy as String: host,
            kCFNetworkProxiesHTTPPort as String: port,
            kCFNetworkProxiesHTTPSEnable as String: 1,
            kCFNetworkProxiesHTTPSProxy as String: host,
            kCFNetworkProxiesHTTPSPort as String: port
        ]
    }
}
