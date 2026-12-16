//
//  NetworkInspectorViewController.swift
//  NetworkInspector
//
//  Created by Sachin Verma on 13/06/25.
//

import UIKit

public class NetworkInspectorViewController: UITableViewController {
    private var records = NetworkLogger.shared.records
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        title = "Network Logs"
        tableView.register(NetworkCallTableViewCell.self, forCellReuseIdentifier: "NetworkCall")
       
        self.navigationItem.leftBarButtonItem =  UIBarButtonItem(image: UIImage(systemName: "chevron.down"), style: UIBarButtonItem.Style.done, target: self, action: #selector(self.cancelButtonClicked))
        
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.trash, target: self, action: #selector(self.trashNetworkRecords))
    }
    
    @objc func trashNetworkRecords() {
        NetworkLogger.shared.records = []
        records = NetworkLogger.shared.records
        self.tableView.reloadData()
    }
    
    @objc func cancelButtonClicked() {
        self.dismiss(animated: true)
    }
    
    public override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return records.count
    }
    
    
    public override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
    
    public override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NetworkCall", for: indexPath) as! NetworkCallTableViewCell
        let record = records[indexPath.row]
        cell.configure(with: record)
        return cell
    }
    
    public override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let record = records[indexPath.row]
        let detailVC = NetworkCallDetailViewController(record: record)
        detailVC.title = record.requestDomain
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

class NetworkCallTableViewCell: UITableViewCell {
    private let httpStatusLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.textColor = .primary
        label.font = UIFont.boldSystemFont(ofSize: 17)
        return label
    }()
    
    private let callPathLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.numberOfLines = 2
        label.textColor = .primary
        label.font = UIFont.boldSystemFont(ofSize: 17)
        return label
    }()
    
    private let callDomainLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.textColor = .primary
        label.font = UIFont.italicSystemFont(ofSize: 15)
        return label
    }()
    
    private let callTimeLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.textColor = .primary
        label.font = UIFont.systemFont(ofSize: 12)
        return label
    }()
    
    private let callDurationLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.textColor = .primary
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 12)
        return label
    }()
    
    private let callDataSizeLabel: UILabel = {
        let label = UILabel(frame: .zero)
        label.textColor = .primary
        label.textAlignment = .right
        label.font = UIFont.systemFont(ofSize: 12)
        return label
    }()
    
    private let callDetailStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 10
        return stackView
    }()
    
    private let callMetaInfoStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.distribution = .fillEqually
        return stackView
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        initialSetup()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        initialSetup()
    }
    
    func initialSetup() {
        backgroundColor = UIColor.background
        selectionStyle = .none
        
        contentView.addSubview(httpStatusLabel)
        contentView.addSubview( callDetailStackView)
        
        httpStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        httpStatusLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16).isActive = true
        httpStatusLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16).isActive = true
        httpStatusLabel.widthAnchor.constraint(equalToConstant: 40).isActive = true
        
        callDetailStackView.translatesAutoresizingMaskIntoConstraints = false
        callDetailStackView.leadingAnchor.constraint(equalTo: httpStatusLabel.trailingAnchor, constant: 8).isActive = true
        callDetailStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16).isActive = true
        callDetailStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16).isActive = true
        callDetailStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16).isActive = true
        
        
        callDetailStackView.insertArrangedSubview(callPathLabel, at: callDetailStackView.arrangedSubviews.count)
        callDetailStackView.insertArrangedSubview(callDomainLabel, at: callDetailStackView.arrangedSubviews.count)
        callDetailStackView.insertArrangedSubview(callMetaInfoStackView, at: callDetailStackView.arrangedSubviews.count)
        
        callMetaInfoStackView.insertArrangedSubview(callTimeLabel, at: callMetaInfoStackView.arrangedSubviews.count)
        callMetaInfoStackView.insertArrangedSubview(callDurationLabel, at: callMetaInfoStackView.arrangedSubviews.count)
        callMetaInfoStackView.insertArrangedSubview(callDataSizeLabel, at: callMetaInfoStackView.arrangedSubviews.count)
    }
    
    func configure(with record: NetworkRecord) {
        httpStatusLabel.text = record.responseStatus
        httpStatusLabel.textColor = record.httpsStatusCode.color
        callPathLabel.text = record.requestPath
        callPathLabel.textColor = record.httpsStatusCode.color
        callDomainLabel.text = record.requestDomain
        callTimeLabel.text = record.requestTime
        callDurationLabel.text = record.requestDuration
        callDataSizeLabel.text = record.requestSize
    }
}
