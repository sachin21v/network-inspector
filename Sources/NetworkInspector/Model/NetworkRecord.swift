//
//  File.swift
//  NetworkInspector
//
//  Created by Sachin Verma on 13/06/25.
//

import Foundation

let dateFormatter: DateFormatter = {
    let dateFormatter = DateFormatter()
    dateFormatter.timeStyle = .medium
    dateFormatter.locale = Locale(identifier: "en_IN")
    return dateFormatter
}()

public struct NetworkRecord {
    public let request: URLRequest
    public let response: URLResponse?
    public let data: Data?
    public let date: Date
    public let duration: TimeInterval
    public let error: Error?
    
    var httpsStatusCode: Int {
        (response as? HTTPURLResponse)?.statusCode ?? 0
    }
    
    var responseStatus: String {
        "\(httpsStatusCode)"
    }
    
    var requestPath: String {
        "\(request.httpMethod ?? "N/A"): \(request.url?.relativePath ?? "N/A")"
    }
    
    var requestDomain: String {
        let scheme = request.url?.scheme == "https" ? "\u{1F512}" : ""
        return "\(scheme) \(request.url?.host ?? "N/A")"
    }
    
    var requestTime: String {
        "\(dateFormatter.string(from: date))"
    }
    
    var requestDuration: String {
        "⌛️ \(Int(self.duration * 1000)) ms"
    }
    
    var requestSize: String {
        let sizeInBytes = request.httpBody?.count ?? 0
        let sizeInKB = Double(sizeInBytes) / 1024.0
        return "\(String(format: "%.2f", sizeInKB)) KB"
    }
    
    var responseDataSize: String {
        let sizeInBytes = data?.count ?? 0
        let sizeInKB = Double(sizeInBytes) / 1024.0
        return "📦 \(String(format: "%.2f", sizeInKB)) KB"
    }
    
    var requestStatus: String {
        let wasSuccessful = (error == nil) && ((response as? HTTPURLResponse)?.statusCode ?? 0) < 300
        return wasSuccessful ? "✅" : "❌"
    }
    
    var requestDetail: String {
        let url = request.url?.absoluteString ?? "N/A"
        let method = request.httpMethod ?? "N/A"
        let headers = request.allHTTPHeaderFields ?? [:]
        var headerString: String = ""
        for key in headers.keys {
            headerString.append("\n\(key): \(headers[key] ?? "")")
        }
        
        let requestBody = request.httpBody.flatMap { String(data: $0, encoding: .utf8) } ?? "N/A"
        let log = """
            📡 [Request]
            
            URL: \(url)
            Method: \(method)
            
            Headers:\(headerString)
            
            Body: \(requestBody)
            """
        return log
    }
    
    var responseDetail: String {
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
        let mimeType = response?.mimeType ?? "N/A"
        let headers = (response as? HTTPURLResponse)?.allHeaderFields ?? [:]
        var headerString: String = ""
        for key in headers.keys {
            headerString.append("\n\(key): \(headers[key] ?? "")")
        }
        let responseBody = data?.preetyJson() ?? "N/A"
        let log = """
            ✅ [Response]
            
            Status Code: \(statusCode)
            MIME Type: \(mimeType)
            
            Headers:\(headerString)
            
            Body: \n \(responseBody)
            """
        return log
    }
}
