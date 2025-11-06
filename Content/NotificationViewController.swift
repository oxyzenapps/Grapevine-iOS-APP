//
//  NotificationViewController.swift
//  Content
//
//  Created by Udai Goyal on 23/04/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit
import UserNotifications
import UserNotificationsUI

class NotificationViewController: UIViewController, UNNotificationContentExtension {

//    @IBOutlet var label: UILabel?
//
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        // Do any required interface initialization here.
//    }
//
//    func didReceive(_ notification: UNNotification) {
//        self.label?.text = notification.request.content.body
//    }
        
    @IBOutlet weak var imageView: UIImageView!
    override func viewDidLoad() {
            super.viewDidLoad()
        }
        
        @available(iOSApplicationExtension 10.0, *)
        func didReceive(_ notification: UNNotification) {
            let content = notification.request.content

            if let urlImageString = content.userInfo["ImageUrl"] as? String {
                if let url = URL(string: urlImageString) {
                    URLSession.downloadImage(atURL: url) { [weak self] (data, error) in
                        if let _ = error {
                            return
                        }
                        guard let data = data else {
                            return
                        }
                        DispatchQueue.main.async {
                            self?.imageView.image = UIImage(data: data)
                        }
                    }
                }
            }
        }
        
    }

    extension URLSession {
        
        class func downloadImage(atURL url: URL, withCompletionHandler completionHandler: @escaping (Data?, NSError?) -> Void) {
            let dataTask = URLSession.shared.dataTask(with: url) { (data, urlResponse, error) in
                completionHandler(data, nil)
            }
            dataTask.resume()
        }
    }
