//
//  NotificationDelegate.swift
//  Grapevine
//
//  Created by Udai Goyal on 23/04/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//


import Foundation
import UserNotifications
import UserNotificationsUI

class NotificationDelegate: NSObject , UNUserNotificationCenterDelegate {
    var window: UIWindow?
    let gcmMessageIDKey = "gcm.message_id"
    var NotificationDetail : [AnyHashable: Any]? = nil
    let preferences = UserDefaults.standard
    
    @available(iOS 10.0, *)
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        registerNotificationCategories()
        let userInfo = notification.request.content.userInfo
        //let ImageUrl = userInfo["ImageUrl"] as? [String: AnyHashable]
        let ImageUrl = userInfo["ImageUrl"] as? String
        print(userInfo)
        print(ImageUrl)
        completionHandler([.alert,.sound])
    }
    private func registerNotificationCategories() {
           let moreAction = UNNotificationAction( identifier: "watch.more",
                                                  title: "Watch More",
                                                  options: [.foreground])
           let shareVideoAction = UNNotificationAction( identifier: "share",
                                                        title: "Share",
                                                        options: [.foreground])
           let videoCategory = UNNotificationCategory( identifier: "news_video_notification",
                                                       actions: [moreAction, shareVideoAction],
                                                       intentIdentifiers: [],
                                                       options: [])
           UNUserNotificationCenter.current().setNotificationCategories([videoCategory])
       }
    

    
    @available(iOS 10.0, *)
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        
        
        switch response.actionIdentifier {
        case UNNotificationDismissActionIdentifier:
            print("Dismiss Action")
        case UNNotificationDefaultActionIdentifier:
            print("Open Action")
            let userInfo = response.notification.request.content.userInfo
            // Print message ID.
            if let messageID = userInfo[gcmMessageIDKey] {
                print("Message ID: \(messageID)")
                NotificationDetail = userInfo
                
                preferences.set(userInfo,forKey:"NotificationDetail")
                print("notification tapped")
                
                let storyBoard : UIStoryboard = UIStoryboard(name: "Main", bundle:nil)
                if #available(iOS 13.0, *) {
                    let nextViewController = storyBoard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
                    
                    self.window?.rootViewController?.present(nextViewController, animated: true, completion: nil)
                } else {
                    // Fallback on earlier versions
                }
                //self.window = UIWindow(frame: UIScene.main.bounds)
                //self.window?.rootViewController = nextViewController
                
                
            }
        case "Snooze":
            print("Snooze")
        case "Delete":
            print("Delete")
        default:
            print("default")
        }
        completionHandler()
    }
    
}
