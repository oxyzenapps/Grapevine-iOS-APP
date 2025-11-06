//
//  AppDelegate.swift
//  rental
//
//  Created by user142117 on 4/17/19.
//  Copyright © 2019 user142117. All rights reserved.
//

import UIKit
import Firebase
import UserNotifications
import FirebaseMessaging
import FacebookCore
import AVFoundation
import QuickLook
import GoogleSignIn
import SwiftyDropbox
import MSAL

@UIApplicationMain
@available(iOS 13.0, *)
class AppDelegate: UIResponder, UIApplicationDelegate, GIDSignInDelegate {
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!) {
        print("user email_id \(user.profile.email ?? "No Email")")
    }
    var canHandleUrl: Bool = false
    var loginType: String = "Google"
    let suiteName: String = "group.com.OxyzenHomes.Grapevine.ShareExtension"
    let  preferences = UserDefaults.standard
    var window: UIWindow?
    let notificationDelegate = NotificationDelegate()
    let gcmMessageIDKey = "gcm.message_id"
    

//        func application(
//            _ app: UIApplication,
//            open url: URL,
//            options: [UIApplication.OpenURLOptionsKey : Any] = [:]
//        ) -> Bool {
//            ApplicationDelegate.shared.application(
//                app,
//                open: url,
//                sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
//                annotation: options[UIApplication.OpenURLOptionsKey.annotation]
//            )
//        }
   
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        //UIApplication.shared.statusBarView?.backgroundColor = .white
        
        MSALGlobalConfig.loggerConfig.setLogCallback { (logLevel, message, containsPII) in
            
            // If PiiLoggingEnabled is set YES, this block will potentially contain sensitive information (Personally Identifiable Information), but not all messages will contain it.
            // containsPII == YES indicates if a particular message contains PII.
            // You might want to capture PII only in debug builds, or only if you take necessary actions to handle PII properly according to legal requirements of the region
            if let displayableMessage = message {
                if (!containsPII) {
                    #if DEBUG
                    // NB! This sample uses print just for testing purposes
                    // You should only ever log to NSLog in debug mode to prevent leaking potentially sensitive information
                    print(displayableMessage)
                    #endif
                }
            }
        }
        
        DropboxClientsManager.setupWithAppKey("97hr2f3uj6pk3eq")
        
        
        
        FirebaseApp.configure()
        GIDSignIn.sharedInstance().clientID = "261542935799-4f4pc55ancg3fkgp9f1l8615grcqb85c.apps.googleusercontent.com"
        GIDSignIn.sharedInstance().delegate = self
        
        // [START set_messaging_delegate]
        Messaging.messaging().delegate = self
        
        Messaging.messaging().isAutoInitEnabled = true
        
        // [END set_messaging_delegate]
        // Register for remote notifications. This shows a permission dialog on first run, to
        // show the dialog at a more appropriate time move this registration accordingly.
        // [START register_for_notifications]
        if #available(iOS 10.0, *) {
            // For iOS 10 display notification (sent via APNS)
            UNUserNotificationCenter.current().delegate = notificationDelegate
            
            
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(
                options: authOptions,
                completionHandler: {_, _ in })
        } else {
            let settings: UIUserNotificationSettings =
                UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            application.registerUserNotificationSettings(settings)
        }
        
        AVCaptureDevice.requestAccess(for: .audio) { haveMicAccess in
            print("Access to Microphone: \(haveMicAccess)")
        }
        
        application.registerForRemoteNotifications()
        
        // [END register_for_notifications]
        
        return true
    }
    
   
//    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
//        let oauthCompletion: DropboxOAuthCompletion = {
//            if let authResult = $0 {
//                switch authResult {
//                case .success:
//                    print("Success! User is logged into DropboxClientsManager.")
//                case .cancel:
//                    print("Authorization flow was manually canceled by user!")
//                case .error(_, let description):
//                    print("Error: \(String(describing: description))")
//                }
//            }
//            //(self.window?.rootViewController as? ViewController)?.checkButtons()
//        }
//
//        let canHandleUrl: Bool
//        switch(appPermission) {
//        case .fullDropboxScoped:
//            canHandleUrl = DropboxClientsManager.handleRedirectURL(url, completion: oauthCompletion)
//        case .fullDropboxScopedForTeamTesting:
//            canHandleUrl = DropboxClientsManager.handleRedirectURLTeam(url, completion: oauthCompletion)
//        }
//        return canHandleUrl
//    }
    
    func application(_ application:UIApplication,open url:URL, sourceApplication:String?, annotation:Any)->Bool{
       
        return true
        
    }
    
    
    // [START receive_message]
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {
        // If you are receiving a notification message while your app is in the background,
        // this callback will not be fired till the user taps on the notification launching the application.
        // TODO: Handle data of notification
        // With swizzling disabled you must let Messaging know about the message, for Analytics
         Messaging.messaging().appDidReceiveMessage(userInfo)
        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("Message ID: \(messageID)")
        }
        
        // Print full message.
        print(userInfo)
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        // If you are receiving a notification message while your app is in the background,
        // this callback will not be fired till the user taps on the notification launching the application.
        // TODO: Handle data of notification
        // With swizzling disabled you must let Messaging know about the message, for Analytics
         Messaging.messaging().appDidReceiveMessage(userInfo)        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("Message ID: \(messageID)")
        }

        // Print full message.
        print(userInfo)

        completionHandler(UIBackgroundFetchResult.newData)
    }
    
    // [END receive_message]
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Unable to register for remote notifications: \(error.localizedDescription)")
    }
    
    // This function is added here only for debugging purposes, and can be removed if swizzling is enabled.
    // If swizzling is disabled then this function must be implemented so that the APNs token can be paired to
    // the FCM registration token.
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
                
        var token: String = deviceToken.base64EncodedString()
        
        print("APNs token retrieved: \(token)")
       
        
        // With swizzling disabled you must set the APNs token here.
        // Messaging.messaging().apnsToken = deviceToken
    }
    func saveAccessToken(access_token: String, token_type: String, refresh_token: String, scope: String){
        let preferences = UserDefaults.standard
        print("saveAccessToken : \(access_token)")
        preferences.set(access_token, forKey: "access_token")
        preferences.set(token_type, forKey: "token_type")
        preferences.set(refresh_token, forKey: "refresh_token")
        preferences.set(scope, forKey: "scope")
        // Checking the preference is saved or not
        didSave(preferences: preferences)
    }
    
    func getAccessToken() -> String{
        let preferences = UserDefaults.standard
        if preferences.string(forKey: "access_token") != nil{
            let access_token = preferences.string(forKey: "access_token")
            return access_token!
        } else {
            return ""
        }
    }
    
    // Checking the UserDefaults is saved or not
    func didSave(preferences: UserDefaults){
        let didSave = preferences.synchronize()
        if !didSave{
            // Couldn't Save
            print("Preferences could not be saved!")
        }
    }
}

public enum AppPermission {
    case fullDropboxScoped
    case fullDropboxScopedForTeamTesting
}

let appPermission = AppPermission.fullDropboxScoped

// [START ios_10_message_handling]
@available(iOS 13, *)
extension AppDelegate : UNUserNotificationCenterDelegate {
    
    // Receive displayed notifications for iOS 10 devices.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        
        // With swizzling disabled you must let Messaging know about the message, for Analytics
        Messaging.messaging().appDidReceiveMessage(userInfo)
        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("Message ID: \(messageID)")
        }
        
        // Print full message.
        print(userInfo)
        
        // Change this to your preferred presentation option
        completionHandler([[.alert, .sound]])
    }
    func application(application: UIApplication, didReceiveRemoteNotification userInfo: [NSObject : AnyObject], fetchCompletionHandler completionHandler: (UIBackgroundFetchResult) -> Void) {
        // Let FCM know about the message for analytics etc.
        Messaging.messaging().appDidReceiveMessage(userInfo)
        // handle your message
    }
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("Message ID: \(messageID)")
            print("notification tapped")
        }
        
        // Print full message.
        print(userInfo)
        
        completionHandler()
    }
    
//    func application(_ application: UIApplication,
//                     didReceiveRemoteNotification userInfo: [AnyHashable: Any],
//                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult)
//                       -> Void) {
//      // If you are receiving a notification message while your app is in the background,
//      // this callback will not be fired till the user taps on the notification launching the application.
//      // TODO: Handle data of notification
//
//      // With swizzling disabled you must let Messaging know about the message, for Analytics
//      // Messaging.messaging().appDidReceiveMessage(userInfo)
//
//      // Print message ID.
//      if let messageID = userInfo[gcmMessageIDKey] {
//        print("Message ID: \(messageID)")
//      }
//
//      // Print full message.
//      print(userInfo)
//
//      completionHandler(UIBackgroundFetchResult.newData)
//    }
}
// [END ios_10_message_handling]



@available(iOS 13.0, *)
extension AppDelegate : MessagingDelegate {
    // [START refresh_token]
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(String(describing: fcmToken))")
        let preferences = UserDefaults.standard
        preferences.set(fcmToken, forKey: "fcmToken")
        let dataDict:[String: String] = ["token": fcmToken ?? ""]
        NotificationCenter.default.post(name: Notification.Name("FCMToken"), object: nil, userInfo: dataDict)
        // TODO: If necessary send token to application server.
        // Note: This callback is fired at each app startup and whenever a new token is generated.
    }
    func application(application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
      Messaging.messaging().apnsToken = deviceToken
    }
    func applicationDidBecomeActive(_ application: UIApplication) {
        print("Active")
    }
    // [END refresh_token]
    // [START ios_10_data_message]
    // Receive data messages on iOS 10+ directly from FCM (bypassing APNs) when the app is in the foreground.
    // To enable direct data messages, you can set Messaging.messaging().shouldEstablishDirectChannel to true.
    func messaging(_ messaging: Messaging, didReceive remoteMessage: MessagingDelegate) {
        print("Received data message: \(remoteMessage.description)")
    }
    // [END ios_10_data_message]
}

extension UIImage {
    enum JPEGQuality: CGFloat {
        case lowest  = 0
        case low     = 0.25
        case medium  = 0.5
        case high    = 0.75
        case highest = 1
    }

    /// Returns the data for the specified image in JPEG format.
    /// If the image object’s underlying image data has been purged, calling this function forces that data to be reloaded into memory.
    /// - returns: A data object containing the JPEG data, or nil if there was a problem generating the data. This function may return nil if the image has no data or if the underlying CGImageRef contains data in an unsupported bitmap format.
    func jpeg(_ jpegQuality: JPEGQuality) -> Data? {
        return jpegData(compressionQuality: jpegQuality.rawValue)
    }
}

@available(iOS 13.0, *)
@available(iOS 13.0, *)
extension AppDelegate {
    func mimeType(data: Data) -> String {
        
        var b: UInt8 = 0
        data.copyBytes(to: &b, count: 1)

        switch b {
        case 0xFF:
            return "image/jpeg"
        case 0x89:
            return "image/png"
        case 0x47:
            return "image/gif"
        case 0x4D, 0x49:
            return "image/tiff"
        case 0x25:
            return "application/pdf"
        case 0xD0:
            return "application/vnd"
        case 0x46:
            return "text/plain"
        default:
            return "application/octet-stream"
        }
    }
    

//    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
//
//        return MSALPublicClientApplication.handleMSALResponse(url, sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String)
//    }
    
    func application(_ app: UIApplication,
                     open url: URL,
                     options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        
        print("handle url:" + url.absoluteString)
        let oauthCompletion: DropboxOAuthCompletion = {
            if let authResult = $0 {
                switch authResult {
                case .success:
                    print("Success! User is logged into DropboxClientsManager.")
                case .cancel:
                    print("Authorization flow was manually canceled by user!")
                case .error(_, let description):
                    print("Error: \(String(describing: description))")
                }
            }
            //(self.window?.rootViewController as? ViewController)?.checkButtons()
            self.loginType = "Dropbox"
            
           
            
        }
        print("handle url: " + loginType)
        if(url.absoluteString.contains("db-97hr2f3uj6pk3eq")){
//            switch(appPermission) {
//            case .fullDropboxScoped:
                self.canHandleUrl = DropboxClientsManager.handleRedirectURL(url, completion: oauthCompletion)
//            case .fullDropboxScopedForTeamTesting:
//                self.canHandleUrl = DropboxClientsManager.handleRedirectURLTeam(url, completion: oauthCompletion)
//            }
        }
        else if url.absoluteString.contains("googleusercontent"){
            canHandleUrl = GIDSignIn.sharedInstance().handle(url)
            
        }
        else if url.absoluteString.contains("ImageSharePhotoKey"){
            canHandleUrl = true
        }
        else{
            canHandleUrl = MSALPublicClientApplication.handleMSALResponse(url, sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String)
        }

        let userDefaults = UserDefaults(suiteName: self.suiteName)
        if let key = url.absoluteString.components(separatedBy: "=").last,
           let data = userDefaults?.value(forKey: key) as? Data{
            
            let sharedArray = try? PropertyListDecoder().decode([AppPreview].self, from: data)
            
                
            var FileType = userDefaults?.object(forKey: "SharedFileType") as? [String]
            var FilesLength = userDefaults?.object(forKey: "FilesLength") as? Int
           
            var FileExtension = userDefaults?.object(forKey: "FileExtension") as? String
            var FileName = userDefaults?.object(forKey: "FileName") as? String
            var imgData = userDefaults?.object(forKey: "ImagesData") as? [Data]
          
            //var imageArray: [CellModel] = []
            let FeedChannelID = preferences.string(forKey: "LoginFeedChannelID")
            WebRequest.DeleteTempFiles(FeedChannelID: FeedChannelID!, completion: {(data) in
                if(data){
                   
                }
            })
            print("Files Length: \(sharedArray!.count)")
            var count: Int = 0
            for var imageData in sharedArray! {
                //print("Before Compression:\(imgData![count])")
                var type = mimeType(data: imgData![count])
                var c_type = ""

                for (i,file_data) in FileType!.enumerated(){

                    if i == count{
                        c_type = file_data.description;
                        break;
                    }

                }
              
                var imageData1 = UIImage(data: imgData![count])
                //imageData1?.compressTo(10)
                if imageData1 != nil
                {
                    if let image = imageData1!.jpeg(.high) {

                        var img: Data = (imageData1?.resizeImage())!

                        var filename  = UUID().uuidString+".jpg"
                        self.uploadFile(fileData: img, fileName: filename) { (fileURL, e) in
                           if e == nil {
                               do{
                                   let objectData = fileURL!.data(using: String.Encoding.utf8)
                                   let json = try JSONSerialization.jsonObject(with: objectData!, options: JSONSerialization.ReadingOptions.mutableContainers)
                                   if json is Array<AnyObject>{
                                       for js in json as! Array<AnyObject>{
                                           let FileUrl = js["FileUrl"]
                                           let ImageFileLength = js["ImageFileLength"]
                                           WebRequest.Insert_FeebObjects(FeedChannelID: FeedChannelID!, url: FileUrl as! String, ImageFileLength:ImageFileLength as! String, FeedObjectTypeID: "5", completion: {(data1) in
                                           })
                                       }
                                       let storyboard = UIStoryboard.init(name: "Main", bundle: nil)
                                       let homeVC = storyboard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
                                       homeVC.IsSharing = true
                                       let navVC = storyboard.instantiateViewController(withIdentifier: "NavigationController") as! UINavigationController
                                       navVC.viewControllers = [homeVC]
                                       self.window?.rootViewController = navVC
                                       self.window?.makeKeyAndVisible()
                                   }

                                   print("FILE URL: " + fileURL!)
                               }
                               catch _{

                               }

                        }

                        }
                        //imageArray.append(model)
                        print("After Compression:\(image.count)")
                    }
                }

                else{
                    var extn = ""
                    var filename = ""
                    if c_type == "com.adobe.pdf"
                    {
                        extn = ".pdf"
                        filename  = "PDF_" + UUID().uuidString+extn
                    }
                    else if c_type == "public.mpeg-4"{
                        extn = ".mp4"
                        filename  = "VID_" + UUID().uuidString+extn
                    }
                    else if c_type == "public.rtf"{
                        extn = ".txt"
                        filename  = "DOC_" + UUID().uuidString+extn
                    }
                    else if c_type == "public.mp3"{
                        extn = ".mp3"
                        filename  = "AUD_" + UUID().uuidString+extn
                    }
                    else if c_type == "org.openxmlformats.presentationml.presentation"{
                        extn = ".pptx"
                        filename  = "DOC_" + UUID().uuidString+extn
                    }
                    else if c_type == "org.openxmlformats.spreadsheetml.sheet" {
                        extn = ".xlsx"
                        filename  = "DOC_" + UUID().uuidString+extn
                    }
                    else if c_type == "org.openxmlformats.wordprocessingml.document"{
                        extn = ".docx"
                        filename  = "DOC_" + UUID().uuidString+extn
                    }
                    
                    print("data: \(imageData)")
                    print("type: \(type)")

                    var FeedObjectTypeID = "6"
                    if extn == ".pdf" || extn == ".txt" || extn == ".xlsx" || extn == ".docx"{
                        FeedObjectTypeID = "10"
                    }
                    else if extn == ".mp4"{
                        FeedObjectTypeID = "6"
                    }
                    else if extn == ".mp3"{
                        FeedObjectTypeID = "13"
                    }
                    if c_type != "public.url"{
                        self.uploadFile(fileData: imgData![count], fileName: filename) { (fileURL, e) in
                           if e == nil {
                               do{
                                   let objectData = fileURL!.data(using: String.Encoding.utf8)
                                   let json = try JSONSerialization.jsonObject(with: objectData!, options: JSONSerialization.ReadingOptions.mutableContainers)
                                   if json is Array<AnyObject>{
                                       for js in json as! Array<AnyObject>{
                                           let FileUrl = js["FileUrl"]
                                           let ImageFileLength = js["ImageFileLength"]
                                           WebRequest.Insert_FeebObjects(FeedChannelID: FeedChannelID!,
                                                                         url: FileUrl as! String, ImageFileLength:ImageFileLength as! String,
                                                                         FeedObjectTypeID: FeedObjectTypeID, completion: {(data1) in
                                           })
                                       }
                                       let storyboard = UIStoryboard.init(name: "Main", bundle: nil)
                                       let homeVC = storyboard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
                                       homeVC.IsSharing = true
                                       let navVC = storyboard.instantiateViewController(withIdentifier: "NavigationController") as! UINavigationController
                                       navVC.viewControllers = [homeVC]
                                       self.window?.rootViewController = navVC
                                       self.window?.makeKeyAndVisible()
                                   }

                                   print("FILE URL: " + fileURL!)
                               }
                               catch _{

                               }

                        }

                        }
                    }
                    else{
                        var SharedLink = imageData.FileUrl.description
                        let storyboard = UIStoryboard.init(name: "Main", bundle: nil)
                        preferences.set(SharedLink, forKey: "SharedLink")
                        let homeVC = storyboard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
                        homeVC.IsSharing = true
                        let navVC = storyboard.instantiateViewController(withIdentifier: "NavigationController") as! UINavigationController
                        navVC.viewControllers = [homeVC]
                        self.window?.rootViewController = navVC
                        self.window?.makeKeyAndVisible()
                    }
                   
                }
                
                count = count + 1
            }
        
            
            return true
        }
        
        return canHandleUrl
    }
    
  
   
    
    func uploadFile(fileData:Data, fileName:String , completion: @escaping (_ fileURL:String?, _ error:String?) -> Void) {
            print("FILENAME: \(fileName)")
        let FeedChannelID = preferences.string(forKey: "LoginFeedChannelID")
        print("LoginFeedChannelID: \(FeedChannelID)")
            let boundary: String = "------VohpleBoundary4QuqLuM1cE5lMwCy"
            let contentType: String = "multipart/form-data; boundary=\(boundary)"
            let request = NSMutableURLRequest()
        var url = "https://www.grapevine.work/workplace/SendFileToFTP?FolderPath="+FeedChannelID!
            request.url = URL(string: url)
            request.httpShouldHandleCookies = false
            request.timeoutInterval = 60
            request.httpMethod = "POST"
            request.setValue(contentType, forHTTPHeaderField: "Content-Type")
            let body = NSMutableData()
            body.append("--\(boundary)\r\n".data(using: String.Encoding.utf8)!)
            body.append("Content-Disposition: form-data; name=\"fileName\"\r\n\r\n".data(using: String.Encoding.utf8)!)
            body.append("\(fileName)\r\n".data(using: String.Encoding.utf8)!)

            body.append("--\(boundary)\r\n".data(using: String.Encoding.utf8)!)
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"file\"\r\n".data(using: String.Encoding.utf8)!)

            // File is an image
            if fileName.hasSuffix(".jpg") {
                body.append("Content-Type:image/png\r\n\r\n".data(using: String.Encoding.utf8)!)
            // File is a video
            } else if fileName.hasSuffix(".mp4") {
                body.append("Content-Type:video/mp4\r\n\r\n".data(using: String.Encoding.utf8)!)
            }
            else if fileName.hasSuffix(".pdf") {
                print("file type: PDF")
                body.append("Content-Type:application/pdf\r\n\r\n".data(using: String.Encoding.utf8)!)
            }
        else if fileName.hasSuffix(".mo3"){
            body.append("Content-Type:audio/mpeg\r\n\r\n".data(using: String.Encoding.utf8)!)
            
        }
        else if fileName.hasSuffix(".pptx"){
            body.append("Content-Type:application/vnd.openxmlformats-officedocument.presentationml.presentation\r\n\r\n".data(using: String.Encoding.utf8)!)
            
        }
        else if fileName.hasSuffix(".xlsx"){
            body.append("Content-Type:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet\r\n\r\n".data(using: String.Encoding.utf8)!)
            
        }
        else if fileName.hasSuffix(".docx"){
            body.append("Content-Type:application/vnd.openxmlformats-officedocument.wordprocessingml.document\r\n\r\n".data(using: String.Encoding.utf8)!)
            
        }

            body.append(fileData)
            body.append("\r\n".data(using: String.Encoding.utf8)!)


            body.append("--\(boundary)--\r\n".data(using: String.Encoding.utf8)!)
            request.httpBody = body as Data
            let session = URLSession.shared
            let task = session.dataTask(with: request as URLRequest) { (data, response, error) in
                guard let _:Data = data as Data?, let _:URLResponse = response, error == nil else {
                    DispatchQueue.main.async { completion(nil, error!.localizedDescription) }
                    return
                }
                if let response = String(data: data!, encoding: String.Encoding(rawValue: String.Encoding.utf8.rawValue)) {
                    print("XSUploadFile -> RESPONSE: " + response)
                    DispatchQueue.main.async { completion( response, nil) }

                // NO response
                } else { DispatchQueue.main.async { completion(nil, "E_401") } }// ./ If response
            }; task.resume()
        }

   
    
}


func applicationWillResignActive(_ application: UIApplication) {
    // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
    // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
}

func applicationDidEnterBackground(_ application: UIApplication) {
    print("Entered Background")
    // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
    // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
}

func applicationWillEnterForeground(_ application: UIApplication) {
    // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    print("Entered Foreground")
}

func applicationDidBecomeActive(_ application: UIApplication) {
    print("Active 2")
    // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
}



func applicationWillTerminate(_ application: UIApplication) {
    // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
}

final class AppPreview: NSObject, QLPreviewItem {
    var displayName: String
    var fileName: String
    var fileExtension: String
    var FileUrl: URL
    var thumbnail: UIImage?
//    var imagesData: Data

    init(displayName: String, fileName: String, fileExtension: String,FileUrl: URL) {
        self.displayName = displayName
        self.fileName = fileName
        self.fileExtension = fileExtension
        self.FileUrl = FileUrl
//        self.imagesData = data
//        self.FileUrl = FileUrl
        super.init()
    }

    var previewItemTitle: String? {
        return displayName
    }

    var formattedFileName: String {
        return "\(fileName).\(fileExtension)"
    }

    var previewItemURL: URL? {
        return Bundle.main.url(forResource: fileName, withExtension: fileExtension)
    }
    
    enum CodingKeys: String, CodingKey{
        case displayName
        case fileName
        case fileExtension
        case FileUrl
//        case imagesData
    }
}

extension AppPreview: Decodable{
    func decode(from decoder: Decoder) throws {
       //try self.init(from: decoder)
       
       //try self.init(from: nil)
            let values = try decoder.container(keyedBy: CodingKeys.self)
        self.fileName = try values.decode(String.self, forKey: .fileName)
        self.fileExtension = try values.decode(String.self, forKey: .fileExtension)
        self.displayName = try values.decode(String.self, forKey: .displayName)
        self.FileUrl = try values.decode(URL.self, forKey: .FileUrl)
//        self.imagesData = try values.decode(Data.self, forKey: .imagesData)
      
    }
   
}
extension AppPreview: Encodable{
    func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(fileName, forKey: .fileName)
            try container.encode(fileExtension, forKey: .fileExtension)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(FileUrl, forKey: .FileUrl)
//        try container.encode(imagesData,forKey: .imagesData)

        }
}

extension UIImage {
    
    func resizeImage() -> Data?{
        var compressionQuality : CGFloat = 0.7
        var actualHeight = self.size.height
        var actualWidth = self.size.width
        var newWidth: CGFloat = 0
        var newHeight: CGFloat = 0
        var needCompress:Bool = true
        
        let sizeInBytes = 102400
        var scaleFactor = 0.5
        var image: Data?
        while (needCompress) {
            newWidth = actualWidth/scaleFactor
            newHeight = actualHeight/scaleFactor
            
            let rect: CGRect = CGRect(x: 0.0, y: 0.0, width: newWidth, height: newHeight);
                UIGraphicsBeginImageContext(rect.size);
            self.draw(in: rect)
                
            let img: UIImage = UIGraphicsGetImageFromCurrentImageContext()!;
            let imageData: Data = img.jpegData(compressionQuality: compressionQuality)!;
                UIGraphicsEndImageContext();
            
            if imageData.count < sizeInBytes {
                needCompress = false
//                actualWidth = img.size.width
//                actualHeight = img.size.height
                image = imageData
                
            } else {
                scaleFactor = scaleFactor + 0.5
            }
        }
        return image
    }
}


