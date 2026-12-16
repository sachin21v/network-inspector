//
//  NetworkCallDetailViewController.swift
//  NetworkInspector
//
//  Created by Sachin Verma on 13/06/25.
//

import UIKit

public class NetworkCallDetailViewController: UIViewController {
    private let record: NetworkRecord
    let detailSegmentedControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["Overview", "Request", "Response"])
        control.selectedSegmentIndex = 0
        return control
    }()
    
    let detailTextView: UITextView = {
        let textView = UITextView(frame: .zero)
        textView.isEditable = false
        textView.textColor = .primary
        textView.font = .systemFont(ofSize: 15)
        textView.scrollsToTop = true
        return textView
    }()
    
    let overviewStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 8
        return stackView
    }()
    
    lazy var overviewShareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        var actions: [UIAction] = []
        let shareRequestAsCurlItem = UIAction(title: "Share request as curl") { _ in
            self.shareRequestAsCurl()
        }
        actions.append(shareRequestAsCurlItem)
        
        let copyRequestAsCurlItem = UIAction(title: "Copy request as curl") { _ in
            UIPasteboard.general.string = self.record.request.cURLRepresentation()
        }
        actions.append(copyRequestAsCurlItem)
        
        let shareResponseJson = UIAction(title: "Share response JSON") { _ in
            self.shareResponseJSON()
        }
        actions.append(shareResponseJson)
        
        let copyResponseJson = UIAction(title: "Copy response JSON") { _ in
            UIPasteboard.general.string = self.record.data?.preetyJson() ?? "No JSON data"
        }
        actions.append(copyResponseJson)
        
        if let error = record.error {
            let copyError = UIAction(title: "Copy error") { _ in
                UIPasteboard.general.string = self.requestError
            }
            actions.append(copyError)
        }
        
        let menu = UIMenu(title: "", options: .displayInline, children: actions)
        button.menu = menu
        button.showsMenuAsPrimaryAction = true
      
       return button
    }()
    
    lazy var requestShareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        let shareRequestAsCurlItem = UIAction(title: "Share request as curl") { _ in
            self.shareRequestAsCurl()
        }
        
        let copyRequestAsCurlItem = UIAction(title: "Copy request as curl") { _ in
            UIPasteboard.general.string = self.record.request.cURLRepresentation()
        }
        let menu = UIMenu(title: "", options: .displayInline, children: [shareRequestAsCurlItem, copyRequestAsCurlItem])
        button.menu = menu
        button.showsMenuAsPrimaryAction = true
        return button
    }()
    
    lazy var responseShareButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "square.and.arrow.up"), for: .normal)
        let shareResponseJson = UIAction(title: "Share response JSON") { _ in
            self.shareResponseJSON()
        }
        
        let copyResponseJson = UIAction(title: "Copy response JSON") { _ in
            UIPasteboard.general.string = self.record.data?.preetyJson() ?? "No JSON data"
        }
        
        let menu = UIMenu(title: "", options: .displayInline, children: [shareResponseJson, copyResponseJson])
        button.menu = menu
        button.showsMenuAsPrimaryAction = true
        return button
    }()
    
    public init(record: NetworkRecord) {
        self.record = record
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor.background
        view.addSubview(detailSegmentedControl)
        view.addSubview(overviewStackView)
        view.addSubview(detailTextView)
        detailSegmentedControl.translatesAutoresizingMaskIntoConstraints = false
        detailTextView.translatesAutoresizingMaskIntoConstraints = false
        overviewStackView.translatesAutoresizingMaskIntoConstraints = false
        
        detailSegmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16).isActive = true
        detailSegmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16).isActive = true
        detailSegmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16).isActive = true
        detailSegmentedControl.heightAnchor.constraint(equalToConstant: 32).isActive = true
        
        
        detailTextView.topAnchor.constraint(equalTo: detailSegmentedControl.bottomAnchor, constant: 16).isActive = true
        detailTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8).isActive = true
        detailTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8).isActive = true
        detailTextView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 8).isActive = true
        
        
        overviewStackView.topAnchor.constraint(equalTo: detailSegmentedControl.bottomAnchor, constant: 16).isActive = true
        overviewStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8).isActive = true
        overviewStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8).isActive = true
        
        detailSegmentedControl.addTarget(self, action: #selector(NetworkCallDetailViewController.indexChanged(_:)), for: .valueChanged)
        detailTextView.isHidden = true
        overviewStacks.forEach { overviewStackView.addArrangedSubview($0) }
        
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: overviewShareButton)
    }
    
    private func shareRequestAsCurl() {
        let activityViewController = UIActivityViewController(activityItems: [self.record.request.cURLRepresentation()], applicationActivities: nil)
        self.present(activityViewController, animated: true)
    }
    
    private func shareResponseJSON() {
        let activityViewController = UIActivityViewController(activityItems: [self.record.data?.preetyJson() ?? "No JSON data"], applicationActivities: nil)
        self.present(activityViewController, animated: true)
    }
    
    @objc func indexChanged(_ sender: UISegmentedControl) {
        if detailSegmentedControl.selectedSegmentIndex == 0 {
            overviewStackView.isHidden = false
            detailTextView.isHidden = true
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: overviewShareButton)
        }
        else if detailSegmentedControl.selectedSegmentIndex == 1 {
            overviewStackView.isHidden = true
            detailTextView.isHidden = false
            detailTextView.attributedText = self.requestDetail
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: requestShareButton)
        }
        else if detailSegmentedControl.selectedSegmentIndex == 2 {
            overviewStackView.isHidden = true
            detailTextView.isHidden = false
            detailTextView.attributedText = self.responseDetail
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: responseShareButton)
        }
        
        detailTextView.scrollRectToVisible(CGRect(x: 0, y: 0, width: detailTextView.frame.width, height: 1), animated: false)
    }
    
    private var overviewStacks: [UIView] {
        var stacks: [UIView] = []
        stacks.append(labelFor(text: "📡 Request Overview"))
        stacks.append(separatorViewOf(height: 1))
        stacks.append(stackForLable(text1: "Domain", text2:  record.request.url?.host ?? "N/A"))
        stacks.append(stackForLable(text1: "Method", text2:  record.request.httpMethod ?? "N/A"))
        stacks.append(stackForLable(text1: "SSL", text2:  record.request.url?.scheme == "https" ? "Yes" : "No"))
        stacks.append(stackForLable(text1: "URL", text2:  record.request.url?.absoluteString ?? "N/A"))
        stacks.append(stackForLable(text1: "Status", text2:  record.requestStatus))
        stacks.append(separatorViewOf(height: 40))
        stacks.append(labelFor(text: "🛰️ Response Overview"))
        stacks.append(separatorViewOf(height: 1))
        stacks.append(stackForLable(text1: "Status Code", text2:  record.responseStatus))
        stacks.append(stackForLable(text1: "Request Time", text2:  "\(record.date)"))
        stacks.append(stackForLable(text1: "Duration", text2:  record.requestDuration))
        stacks.append(stackForLable(text1: "Request Size", text2:  record.requestSize))
        stacks.append(stackForLable(text1: "Response Size", text2:  record.responseDataSize))
        
        if let error = record.error {
            stacks.append(separatorViewOf(height: 40))
            stacks.append(labelFor(text: "🚫 Request Error"))
            stacks.append(separatorViewOf(height: 1))
            stacks.append(stackForLable(text1: "Error Code", text2:  "\((error as? NSError)?.code ?? 0)"))
            stacks.append(stackForLable(text1: "Error Domain", text2:  (error as? NSError)?.domain ?? "N/A"))
            stacks.append(stackForLable(text1: "Error Description", text2:  error.localizedDescription))
        }
        
        return stacks
    }
    
    private func labelFor(text: String) -> UILabel {
        let textLable = UILabel(frame: .zero)
        textLable.text = text
        textLable.textColor = .primary
        return textLable
    }
    
    private func stackForLable(text1: String, text2: String) -> UIStackView {
        let lable1 = UILabel(frame: .zero)
        lable1.text = text1
        lable1.textColor = .primary
        lable1.font = .boldSystemFont(ofSize: 14)
        lable1.translatesAutoresizingMaskIntoConstraints = false
        lable1.widthAnchor.constraint(greaterThanOrEqualToConstant: 120).isActive = true
        let lable2 = UILabel(frame: .zero)
        lable2.text = text2
        lable2.textColor = .primary
        lable2.font = .systemFont(ofSize: 14)
        lable2.numberOfLines = 0
       let stackView = UIStackView(arrangedSubviews: [lable1, lable2])
        stackView.axis = .horizontal
        stackView.distribution = .fill
        stackView.spacing = 8
        return stackView
    }
    
    private func separatorViewOf(height: CGFloat) -> UIView {
        let view = UIView(frame: .zero)
        view.backgroundColor = UIColor.background
        view.translatesAutoresizingMaskIntoConstraints = false
        view.heightAnchor.constraint(equalToConstant: height).isActive = true
        return view
    }
}

extension NetworkCallDetailViewController {
    var requestDetail: NSAttributedString {
        let url = record.request.url?.absoluteString ?? "N/A"
        let method = record.request.httpMethod ?? "N/A"
        let headers = record.request.allHTTPHeaderFields ?? [:]
        let requestBody = record.request.bodyData()?.preetyJson() ?? "N/A"
        
        let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: "📡 Request \n", attributes: [.font: UIFont.boldSystemFont(ofSize: 16),.foregroundColor: UIColor.primary])
        attributeString.append(NSAttributedString(string: "\nURL: ", attributes: [.font: UIFont.boldSystemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "\(url) \n", attributes: [.font: UIFont.systemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "Method: ", attributes: [.font: UIFont.boldSystemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "\(method) \n", attributes: [.font: UIFont.systemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "\nHeaders:", attributes: [.font: UIFont.boldSystemFont(ofSize: 16),.foregroundColor: UIColor.primary]))
        for key in headers.keys {
            attributeString.append(NSAttributedString(string: "\n\(key):", attributes: [.font: UIFont.boldSystemFont(ofSize: 14),.foregroundColor: UIColor.primary]))
            attributeString.append(NSAttributedString(string: "\(headers[key] ?? "")", attributes: [.font: UIFont.systemFont(ofSize: 14),.foregroundColor: UIColor.primary]))
        }
        attributeString.append(NSAttributedString(string: "\n\nBody:\n", attributes: [.font: UIFont.boldSystemFont(ofSize: 16),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "\(requestBody) \n", attributes: [.font: UIFont.systemFont(ofSize: 14),.foregroundColor: UIColor.primary]))
        return attributeString
    }
    
    var responseDetail: NSAttributedString {
        let statusCode = (record.response as? HTTPURLResponse)?.statusCode ?? 0
        let mimeType = record.response?.mimeType ?? "N/A"
        let headers = (record.response as? HTTPURLResponse)?.allHeaderFields ?? [:]
        let responseBody = record.data?.preetyJson() ?? "N/A"
        let attributeString: NSMutableAttributedString = NSMutableAttributedString(string: "🛰️ Response \n", attributes: [.font: UIFont.boldSystemFont(ofSize: 16),.foregroundColor: UIColor.primary])
        attributeString.append(NSAttributedString(string: "\nStatus Code:", attributes: [.font: UIFont.boldSystemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: " \(statusCode) \n", attributes: [.font: UIFont.systemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "MIME Type: ", attributes: [.font: UIFont.boldSystemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "\(mimeType) \n", attributes: [.font: UIFont.systemFont(ofSize: 15),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "\nHeaders:", attributes: [.font: UIFont.boldSystemFont(ofSize: 16),.foregroundColor: UIColor.primary]))
        for key in headers.keys {
            attributeString.append(NSAttributedString(string: "\n\(key):", attributes: [.font: UIFont.boldSystemFont(ofSize: 14),.foregroundColor: UIColor.primary]))
            attributeString.append(NSAttributedString(string: "\(headers[key] ?? "")", attributes: [.font: UIFont.systemFont(ofSize: 14),.foregroundColor: UIColor.primary]))
        }
        
        attributeString.append(NSAttributedString(string: "\n\nBody:\n", attributes: [.font: UIFont.boldSystemFont(ofSize: 16),.foregroundColor: UIColor.primary]))
        attributeString.append(NSAttributedString(string: "\(responseBody) \n", attributes: [.font: UIFont.systemFont(ofSize: 14),.foregroundColor: UIColor.primary]))
        return attributeString
    }
    
    var requestError: String {
        let log = """
            🚫 Error
            Error Code: \((self.record.error as? NSError)?.code ?? 0)
            Error Domain: \((self.record.error as? NSError)?.domain ?? "N/A")
            Error Description: \(self.record.error?.localizedDescription ?? "N/A") 
            """
        return log
    }
}
