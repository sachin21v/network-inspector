//
//  NetworkInterceptor.swift
//  NetworkInspector
//
//  Created by Sachin Verma on 13/06/25.
//

import Foundation

public class NetworkInterceptor: URLProtocol {
    private var startTime: Date?
    private var dataTask: URLSessionDataTask?
    private lazy var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.protocolClasses = []
        return URLSession(configuration: config)
    }()
    
    public override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    
    public override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override public func startLoading() {
        startTime = Date()
        dataTask = session.dataTask(with: request) { data, response, error in
            
            let duration = Date().timeIntervalSince(self.startTime ?? Date())
            NetworkLogger.shared.log(request: self.request, response: response, data: data, duration: duration, error: error)
            
            if let response = response {
                self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            }
            
            if let data = data {
                self.client?.urlProtocol(self, didLoad: data)
            }
            
            if let error = error {
                self.client?.urlProtocol(self, didFailWithError: error)
            }
            else {
                self.client?.urlProtocolDidFinishLoading(self)
            }
        }
        dataTask?.resume()
    }
    
    override public func stopLoading() {
        dataTask?.cancel()
    }
}
