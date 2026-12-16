//
//  Extensions.swift
//  NetworkInspector
//
//  Created by Sachin Verma on 18/06/25.
//

import Foundation
import UIKit

extension Int {
    var color: UIColor {
        switch self {
            case 300...399:
                return UIColor.yellow
                
            case 400...499:
                return UIColor.red
                
            case 500...599:
                return UIColor.orange
                
            default:
                return UIColor.primary
        }
    }
}

extension URLRequest {
    /// The textual representation used when written to an output stream, in the form of a cURL command.
    func cURLRepresentation() -> String {
        var components = ["$ curl -v"]
        
        let request = self
        guard let url = request.url else {
            return "$ curl command could not be created"
        }
        
        if let httpMethod = request.httpMethod, httpMethod != "GET" {
            components.append("-X \(httpMethod)")
        }
        
        var headers: [AnyHashable: Any] = [:]
        
        request.allHTTPHeaderFields?.forEach { headers[$0.0] = $0.1 }//.filter { $0.0 != "Cookie" }
        
        components += headers.map {
            let escapedValue = String(describing: $0.value).replacingOccurrences(of: "\"", with: "\\\"")
            
            return "-H \"\($0.key): \(escapedValue)\""
        }
        
        if let httpBodyData = request.bodyData(), let httpBody = String(data: httpBodyData, encoding: .utf8) {
            var escapedBody = httpBody.replacingOccurrences(of: "\\\"", with: "\\\\\"")
            escapedBody = escapedBody.replacingOccurrences(of: "\"", with: "\\\"")
            
            components.append("-d \"\(escapedBody)\"")
        }
        
        components.append("\"\(url.absoluteString)\"")
        
        return components.joined(separator: " \\\n\t")
    }
    
    func bodyData() -> Data? {
        if let body = self.httpBody {
            return body
        } else if let stream = self.httpBodyStream {
            stream.open()
            defer { stream.close() }
            
            let bufferSize = 1024
            var data = Data()
            
            let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
            defer { buffer.deallocate() }
            
            while stream.hasBytesAvailable {
                let read = stream.read(buffer, maxLength: bufferSize)
                if read > 0 {
                    data.append(buffer, count: read)
                } else {
                    break
                }
            }
            
            return data
        }
        return nil
    }
}


extension Data {
    
    func preetyJson() -> String? {
        do {
            let json = try JSONSerialization.jsonObject(with: self, options: [])
            let data = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
            guard let jsonString = String(data: data, encoding: .utf8) else {
                return nil
            }
            return jsonString
        } catch {
            return nil
        }
    }
}


extension UIColor {
    
    convenience init(hex: String) {
        let r, g, b, a: CGFloat
        
        var colorString: String = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        
        // Remove prefix if contain # at 0th position.
        if colorString.hasPrefix("#") { colorString.remove(at: colorString.startIndex) }
        
        if colorString.count == 6 {
            colorString.append("FF")
        }
        
        if colorString.count == 8 {
            let scanner = Scanner(string: colorString)
            var hexNumber: UInt64 = 0
            
            if scanner.scanHexInt64(&hexNumber) {
                r = CGFloat((hexNumber & 0xFF000000) >> 24) / 255
                g = CGFloat((hexNumber & 0x00FF0000) >> 16) / 255
                b = CGFloat((hexNumber & 0x0000FF00) >> 8) / 255
                a = CGFloat(hexNumber & 0x000000FF) / 255
                
                self.init(red: r, green: g, blue: b, alpha: a)
                return
            }
        }
        
        self.init()
    }
    
    static let primary = UIColor(hex: "#2B2B2B") | UIColor(hex: "#E4E6EB")
    static let secondary = UIColor(hex: "#808080") | UIColor(hex: "#929496")
    
    static let background = UIColor(hex: "#FFFFFF") | UIColor(hex: "#18191A")
    
    static func | (lightMode: UIColor, darkMode: UIColor) -> UIColor {
        return UIColor { (traitCollection) -> UIColor in
            return traitCollection.userInterfaceStyle == .light ? lightMode : darkMode
        }
    }
}
