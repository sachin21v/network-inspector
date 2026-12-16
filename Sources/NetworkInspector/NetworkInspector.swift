//
//  NetworkInspector.swift
//  NetworkInspector
//
//  Created by Sachin Verma on 13/06/25.
//

import Foundation

public class NetworkInspector: @unchecked Sendable {
    public static let shared = NetworkInspector()
    
    public func startIntercepting() {
        URLProtocol.registerClass(NetworkInterceptor.self)
    }
    
    public func getRequests() -> [NetworkRecord] {
        return NetworkLogger.shared.records
    }
}
