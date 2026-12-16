//
//  NetworkLogger.swift
//  NetworkInspector
//
//  Created by Sachin Verma on 13/06/25.
//

import Foundation

public class NetworkLogger: @unchecked Sendable {
    public static let shared = NetworkLogger()
    private let syncQueue = DispatchQueue(label: "network.inspector.logger.sync.queue")
    
    var records: [NetworkRecord] = []
    
    private init() {}
    
    public func log(request: URLRequest, response: URLResponse?, data: Data?, duration: TimeInterval,error: Error?) {
        syncQueue.async {
            let record = NetworkRecord(request: request, response: response, data: data, date: Date(), duration: duration, error: error)
            self.records.insert(record, at: 0)
        }
    }
    
    
    public func getRecords(completion:  @escaping ([NetworkRecord]) -> Void) {
        syncQueue.async {
            completion(self.records)
        }
    }
}
 
