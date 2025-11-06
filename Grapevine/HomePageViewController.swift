//
//  HomePageViewController.swift
//  rental
//
//  Created by user142117 on 8/30/19.
//  Copyright © 2019 OxyzenHomes. All rights reserved.
//

import UIKit
import WebKit
import CoreLocation
import Contacts
import ContactsUI
import Photos
import FacebookShare
import MapKit
import AVFoundation
import GoogleSignIn
import GoogleAPIClientForREST
//import HSGoogleDrivePicker
import SwiftyDropbox
import MSAL
//import HSGoogleDrivePicker
@available(iOS 13.0, *)
class HomePageViewController: UIViewController,UIImagePickerControllerDelegate,CLLocationManagerDelegate,
                                WKNavigationDelegate, CNContactPickerDelegate, CNContactViewControllerDelegate,
                              URLSessionDelegate, GIDSignInDelegate
//,WKUIDelegate
{
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!) {
           if let _ = error {
               GOOGLE_DRIVE_LOGGED_IN = false
               print(error.localizedDescription)
               self.googleDriveService.authorizer = nil
                           self.googleUser = nil
           } else {
               GOOGLE_DRIVE_LOGGED_IN = true;
               self.googleDriveService.authorizer = user.authentication.fetcherAuthorizer()
                           self.googleUser = user
               
                   //LoadGDrive()
              
               
               print("Authenticate successfully")
           }
       }
       
       func sign(_ signIn: GIDSignIn!, didDisconnectWith user: GIDGoogleUser!, withError error: Error!) {
           print("Did disconnect to user")
       }
    
    let kClientID = "e2480e40-920f-4b28-8792-b5942b22c1bd"
    let kRedirectUri = "msauth.com.OxyzenHomes.Grapevine://auth"
    let kAuthority = "https://login.microsoftonline.com/consumers"
    let kGraphEndpoint = "https://graph.microsoft.com/"
    
    let kScopes: [String] = ["user.read","files.read","files.read.all","files.readwrite","files.readwrite.all"]
    let baseURL = "https://graph.microsoft.com/v1.0/me"
    var accessToken = String()
    var applicationContext : MSALPublicClientApplication?
    var webViewParamaters : MSALWebviewParameters?
    var currentAccount: MSALAccount?
    
    let DropboxView = DropboxViewController()
    let OneDriveView = OneDriveViewController()
    
    var GOOGLE_DRIVE_LOGGED_IN: Bool = false
    let googleDriveService = GTLRDriveService()
        var googleUser: GIDGoogleUser?
    var cellItems: [CellModel] = []
    @IBOutlet weak var imgCollectionView: UICollectionView!
    var imagePicker: UIImagePickerController?
    
    var IsSharing: Bool = false
    var IsFullScreenOn: Bool = false
    var ImagesList: Array<UIImage> = []
    var DocFiles: Array<Data> = []
    var DownloadFuncCallCount: Int = 0
    var documentInteractionController: UIDocumentInteractionController = UIDocumentInteractionController()
    var Extension: String = ""
    var isFileDownloaded: Int = 0
    var assetCollection: PHAssetCollection!
    var album1: PHAssetCollection!
    var pdfUrl: URL?
    let location=CLLocationManager()
    var Latitude=""
    var Longitude=""
    var HomePage = WKWebView()
    var phoneContact=[PhoneContact]()
    var filter: ContactsFilter = .none
    var timer: Timer!
    var Sharecontacts: [CNContact] = []
    let contactsStore = CNContactStore()
    @IBOutlet var webViewContainer: UIView!
    //@IBOutlet weak var webViewContainer: UIView!
    let  preferences = UserDefaults.standard
    weak var progressBar2: UIProgressView!
    weak var progressBar1: UIProgressView!
    let sharedKey = "ImageSharePhotoKey"
    func platformViewDidLoadSetup() {
                
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(appCameToForeGround(notification:)),
                                               name: UIApplication.willEnterForegroundNotification,
                                               object: nil)
        
    }
    @objc func appCameToForeGround(notification: Notification) {
        self.loadCurrentAccount()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.dismissKeyboard))
        
           view.addGestureRecognizer(tap)
        
        do {
            try self.initMSAL()
        } catch let error {
            print(error)
            //self.updateLogging(text: "Unable to create Application Context \(error)")
        }
        
        self.loadCurrentAccount()
        self.platformViewDidLoadSetup()
        
//        let NotificationDetail = preferences.object(forKey: "NotificationDetail")
//
//        print("Home Page Notification Detail: \(NotificationDetail)")
//
//        guard let resultNew = NotificationDetail as? [String:Any] else
//        {return
//        }
//
//        let data_load = resultNew["data_load"]  as! String
//
//       // let data_load = NotificationDetail["data_load"] as? String


        let UserSignUp = preferences.string(forKey: "UserSignUp");
        if (UserSignUp == "LoggedOut") {
            
            let storyBoard : UIStoryboard = UIStoryboard(name: "HomePage", bundle:nil)
            let nextViewController = storyBoard.instantiateViewController(withIdentifier: "Main") as! ViewController
            self.present(nextViewController, animated:true, completion:nil)
        }
        else{
            let DeviceID=UIDevice.current.identifierForVendor!.uuidString;
            print("DeviceID: \(DeviceID)")
            let fcmToken=self.preferences.string(forKey: "fcmToken")
            let ApplicantID=self.preferences.string(forKey: "ApplicantID")
            if ApplicantID != nil && ApplicantID != ""
            {
                WebRequest.UpdateToken(ApplicantID: ApplicantID ?? "",DeviceID: DeviceID ,Token: fcmToken ?? ""  )
            }
           
            setBackground()
            var score:Int = 0
            let Latitude = preferences.string(forKey: "Latitude");
            let Longitude = preferences.string(forKey: "Longitude");
            let MobileNo = preferences.string(forKey: "UserMobile");
            //let OTP = preferences.string(forKey: "userOTP");
            if Latitude == nil{
                score = 1;
            }
            if Longitude == nil{
                score = 1;
            }
            if score == 0{
                getAddressFromLatLon(pdblLatitude: Latitude!, withLongitude: Longitude!)
            }
            
//            let statusBarView = UIView(frame: UIApplication.shared.statusBarFrame)
//            //let statusBarColor = UIColor(red: 32/255, green: 149/255, blue: 215/255, alpha: 1.0)
//            view.addSubview(statusBarView)
//            statusBarView.backgroundColor = .white
            
            
//            guard let statusBar = UIApplication.shared.value(forKeyPath: "statusBarWindow.statusBar") as? UIView else { return }
//
//            statusBar.backgroundColor = UIColor.white


//            let urlstring="https://www.grapevine.work/workplace/userlogin?email_id=\(MobileNo!)&type=signinbtn";
            var urlstring: String = "https://www.grapevine.work/workplace/GrapevineLogin?email_id=\(MobileNo!)&type=signinbtn";
            if(IsSharing){
                let LoginFeedChannelID = preferences.string(forKey: "LoginFeedChannelID")
                let ApplicantID = preferences.string(forKey: "ApplicantID")
                var SharedLink = preferences.string(forKey: "SharedLink")
                var PageTo = "SharePost"
                if SharedLink != nil{
                    PageTo = "Index"
                }
                urlstring = urlstring + "&PageTo=\(PageTo)&FeedChannelID=" + LoginFeedChannelID! + "&ContactID=" + ApplicantID!
                
//                var urlstring1: String = "https://www.grapevine.work/\(PageTo)";
//
//            var urlstring2: String = "&Page=Profile" ;
//
//            var urlstring3: String = "&ContactID=" + ApplicantID!;
//
//                var urlstring4: String =  "&backpage=https://www.grapevine.work/Grapevine/Index.html";
//
//                urlstring = urlstring1 + urlstring2 + urlstring3 + urlstring4;
                print("SharePost URL:"+urlstring);
//                urlstring = "https://www.grapevine.work/workplace/SharePost?FeedChannelID=0&Page=Profile&type=ShareLink&Link=" + SharedLink!.replace("&", "!") + "&FeedChannelID=" + LoginFeedChannelID! + "&ContactID=" + ApplicantID! + "&backpage=https://www.grapevine.work/Grapevine/Index.html";
               // urlstring = "https://www.grapevine.work/workplace/SharePost?FeedChannelID=" + LoginFeedChannelID! + "&Page=Profile&type=ShareImage&Link=&ContactID=" + ApplicantID! + "&backpage=https://www.grapevine.work/Grapevine/Index.html"
            }
           //urlstring = "https://www.grapevine.work/QRCode.html"
            //        let urlstring="https://m.oxyzenhomes.com/Web/Loginpage?type=signinbtn&email_id=\(MobileNo!)&OTP=\(OTP!)&Viewtype=iPhone";
            
            //let StartUrl = +"\(MobileNo)"+"&OTP=\(OTP)";
          
            
            let url = URL(string: urlstring)!
//            if(!IsSharing){
                WKWebsiteDataStore.default().removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: Date(timeIntervalSince1970: 0), completionHandler: {})
//            }

//            HomePage.load(URLRequest(url: url))
//            HomePage.navigationDelegate = self
            
            switch AVCaptureDevice.authorizationStatus(for: .video) {
            case .authorized:
                loadWebView(url: url)
            case .notDetermined:
              AVCaptureDevice.requestAccess(for: .video) { granted in
                if granted {
                  DispatchQueue.main.async { [weak self] in
                    self?.loadWebView(url: url)
                  }
                }
              }
            default:
              print("Camera access not authorized.")
            }
        }
        
        // Do any additional setup after loading the view.
    }
    
    private func loadWebView(url: URL) {
      guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
        // Without the camera permission, the webview won't have `navigation.mediaDevices`.
        let alert = UIAlertController(title: "Camera Permission", message: "You need to allow the app to access the camera before loading the webview.", preferredStyle: .alert)
        present(alert, animated: true)
        return
      }
      //guard HomePage == nil else { fatalError("WebView is already loaded.") }
        let webConfiguration = WKWebViewConfiguration()
        webConfiguration.allowsInlineMediaPlayback = true
        webConfiguration.mediaPlaybackRequiresUserAction = false
        //webConfiguration.userInteractionEnabled = true
        HomePage = WKWebView(frame: .zero, configuration: webConfiguration)
        //self.automaticallyAdjustsScrollViewInsets  = true
      //HomePage = WKWebView()
        //HomePage.isUserInteractionEnabled = true
        //HomePage.scrollView.isScrollEnabled = true
        HomePage.frame = view.bounds
        
        
      view.addSubview(HomePage)
        
        
            let statusBarView =  UIView()
            statusBarView.frame = UIApplication.shared.statusBarFrame
            statusBarView.backgroundColor = UIColor.white
            view.addSubview(statusBarView)
        
//        HomePage.translatesAutoresizingMaskIntoConstraints = false
//
//        view.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "H:|[v0]|", options: NSLayoutConstraint.FormatOptions(), metrics: nil, views: ["v0":HomePage]))
//        view.addConstraints(NSLayoutConstraint.constraints(withVisualFormat: "V:|-20-[v0]|", options: NSLayoutConstraint.FormatOptions(), metrics: nil, views: ["v0":HomePage]))
        
        URLCache.shared.removeAllCachedResponses()

        // Delete any associated cookies
        if let cookies = HTTPCookieStorage.shared.cookies {
            for cookie in cookies {
                HTTPCookieStorage.shared.deleteCookie(cookie)
            }
        }

        HomePage.load(URLRequest(url: url))
        HomePage.navigationDelegate = self
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation] )  {
        
        guard let locationValue:CLLocationCoordinate2D=manager.location?.coordinate else{
            return
        }
        // self.dismiss(animated: true, completion: nil)
        //print("My Location =\(locationValue.latitude)\(locationValue.longitude)")
        preferences.set(locationValue.latitude, forKey: "Latitude")
        preferences.set(locationValue.longitude, forKey: "Longitude")
        let Latitude = preferences.string(forKey: "Latitude");
        let Longitude = preferences.string(forKey: "Longitude");
        getAddressFromLatLon(pdblLatitude: Latitude!, withLongitude: Longitude!)
      
        //Latitude=String(locationValue.latitude)
        //Longitude=String (locationValue.longitude)
    }
    @objc func dismissKeyboard() {
        //Causes the view (or one of its embedded text fields) to resign the first responder status.
        view.endEditing(true)
    }
    
    let scopes = "account_info.read files.content.read files.content.write files.metadata.read files.metadata.write sharing.write".components(separatedBy: " ")
    func LoadDropBox(completion: @escaping (Bool) -> Void ){
        // OAuth 2 code flow with PKCE that grants a short-lived token with scopes, and performs refreshes of the token automatically.
        
        if DropboxClientsManager.authorizedClient != nil{
            print("client logged in")
            let client = DropboxClientsManager.authorizedClient!
            
            
            client.files.listFolder(path: "").response(queue: DispatchQueue(label: "MyCustomSerialQueue")) { response, error in
                if let result = response {
                    print(Thread.current)  // Output: <NSThread: 0x61000007bec0>{number = 4, name = (null)}
                    print(Thread.main)     // Output: <NSThread: 0x608000070100>{number = 1, name = (null)}
                    print(result)
                    
                 
                    for entry in result.entries {
                        let entryName  = entry.name as NSString
                        let fileId = ""
                        //entry.path as String
                        var fileType = "Folder"
                        
                        
                    if let details = entry as? Files.FileMetadata{
                     
                    let entryName  = entry.name as NSString
                    let pathExtension = entryName.pathExtension
                     
                                    fileType = "File"            // Only Make Reference To Valid File Types
                  
                        let FileName = entry.name
                        
                    //self.dropBoxDataVault[entry.name] = [entry.pathLower!, details.contentHash!]
                    // print("Unique Hash For Remote File \(entryName) == \(details.contentHash!)")
                          
                     
                    }
                        self.DropboxView.items += [OutlineItem(title: entryName as String,subitems: [],fileType: fileType,fileId:fileId, FileSize: 0)]
                      print("Completed *________*")
                        }
                    completion(true)
                    
                }
            }
            
            
//            client.sharing.createSharedLink(path: "/test.txt").response(queue: DispatchQueue(label: "MyCustomSerialQueue")) { response, error in
//                if let link = response {
//                    print(link.url)
//                } else {
//                    print(error!)
//                }
//            })
            

        }
        else{
            print("client not logged in")
        
        
            let scopeRequest = ScopeRequest(scopeType: .user, scopes: scopes, includeGrantedScopes: false)
            DropboxClientsManager.authorizeFromControllerV2(
                UIApplication.shared,
                controller: self,
                loadingStatusDelegate: nil,
                openURL: { (url: URL) -> Void in UIApplication.shared.open(url, options: [:], completionHandler: nil) },
                scopeRequest: scopeRequest
            )

            // Note: this is the DEPRECATED authorization flow that grants a long-lived token.
            // If you are still using this, please update your app to use the `authorizeFromControllerV2` call instead.
            // See https://dropbox.tech/developers/migrating-app-permissions-and-access-tokens
        
        
//            DropboxClientsManager.authorizeFromController(UIApplication.shared,
//                                                          controller: self,
//                                                          openURL: { (url: URL) -> Void in
//                                                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
//                                                          })
        }
    }
    
//    func LoadGDrive(){
//        let picker = HSDrivePicker()
//
//        picker.pick(from: self) {
//            (manager, file) in
//
//
//            guard let fileName = file?.name else {
//                print("No file picked")
//                return
//            }
//
//            //update the label
//            print("selected: \(fileName)")
//
//            //Download the file
//            let destURL =  URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent(fileName)
//            let destinationPath = destURL.path
//            let ident = file?.identifier
//
//
//
//            self.googleDriveService.executeQuery(GTLRDriveQuery_FilesGet.queryForMedia(withFileId: ident!)) { (ticket, file, error) in
//                    guard let data = (file as? GTLRDataObject)?.data else {
//                        return
//                    }
//                let size = data.count
//
//                let FileLink: String = "https://drive.google.com/file/d/"+ident!+"/view?usp=drivesdk"
//
//                let ActivityID = self.preferences.string(forKey: "ActivityID")
//                let FriendFeedChannelID = self.preferences.string(forKey: "FeedChannelIDToShare")
//                            let FeedByContactid=self.preferences.string(forKey: "ApplicantID")
//
//
//                self.CreateApplicationFilePost(FileLink: FileLink, FileSize: String(size), CloudApplicationID: "6",SourceFileName: fileName)
//                }
//
//
//
////            manager?.downloadFile(file, toPath: destinationPath, withCompletionHandler: { error in
////
////                if error != nil {
////                    print("Error downloading : \(error?.localizedDescription ?? "")")
////                } else {
////                    print("Success downloading to : \(destinationPath)")
////                }
////
////            })
//        }
//    }
    
    func CreateApplicationFilePost(FileLink: String,FileSize: String,CloudApplicationID: String,SourceFileName: String){
        
        let ActivityID = self.preferences.string(forKey: "ActivityID")
        let FriendFeedChannelID = self.preferences.string(forKey: "FeedChannelIDToShare")
                    let FeedByContactid=self.preferences.string(forKey: "ApplicantID")
                    
        WebRequest.crm_Insert_Feed_Post(FeedChannelID: FriendFeedChannelID!, WorkTeamID: "0", FeedObjectTypeID: "10", FeedByID: "1", FeedVisibilityID: "3", ApplicationFeedEventType_ID: "1", FormatText: "", Target_ID: "1", BOTID: "0", FeedByContactid: FeedByContactid!, MemberContactID: "", Type: "Feelings", VisibilityExceptFriendList: "", VisibilitySpecificFriendList: "", CustomFriendListID: "", IsMessageFeed: "0", IsPosted: "1", ActivityID: ActivityID!, ListingID: "0", FeedID: "0",preferences: self.preferences){ (data) in
            //let FileLink: String = "https://drive.google.com/file/d/"+ident!+"/view?usp=drivesdk"
           
            WebRequest.crm_insert_feed_objects(WebsiteID: "9", FeedID: data, FeedObjectFilePath: FileLink, FeedChannelID: FriendFeedChannelID!, FileSize:FileSize, ObjectSourceID: "4", ObjectID: "0", PlayDuration: "0.0", FeedObjectAccessTypeID: "2", CloudApplicationID: CloudApplicationID, VideoImagePath: "", Folder: "", FeedObjectTypeID: "10",SourceFileName:SourceFileName){(data1) in
                
            }
                        
                    }
    }
    
    func getCurrentLatLong(){
        self.location.requestAlwaysAuthorization()
        self.location.requestWhenInUseAuthorization()
        location.delegate=self
        location.desiredAccuracy=kCLLocationAccuracyNearestTenMeters
        location.startUpdatingLocation()
    }
    func webView(_ webView: WKWebView, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        guard let serverTrust = challenge.protectionSpace.serverTrust  else {
            completionHandler(.useCredential, nil)
            return
        }
        let credential = URLCredential(trust: serverTrust)
        completionHandler(.useCredential, credential)
        
    }
    
    func LoadOneDriveFiles(fileName:String, folderId:String, completion: (String) -> Void){
        
            var BearerToken = "Bearer \(accessToken)"
            //let request = NSMutableURLRequest(url: NSURL(string: "\(baseURL)/me/drive/special/approot:/\(fileName):/content")! as URL)
        //let request = NSMutableURLRequest(url: NSURL(string: "https://graph.microsoft.com/v1.0/me/drive/root/delta")! as URL)
        let request = NSMutableURLRequest(url: NSURL(string: "\(baseURL)/drive/root/children")! as URL)
            request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
            request.setValue(BearerToken, forHTTPHeaderField: "Authorization")


            //request.httpBody = ("This is a test text file" as NSString).data(using: String.Encoding.utf8.rawValue)
        URLSession.shared.dataTask(with: request as URLRequest) { data, response, error in
            
            if let error = error {
                print(error)
                //self.updateLogging(text: "Couldn't get graph result: \(error)")
                return
            }
            
            guard let result = try? JSONSerialization.jsonObject(with: data!, options: []) else {
               
                //self.updateLogging(text: "Couldn't deserialize result JSON")
                return
            }
            print("One Drive Data")
            
            if let json = result as? [String:Any]{
                for item in json{
                    let val = item.key
                    if val == "value"{
                        let items = item.value
                        let x: [Any] = items as! [Any]
                        for y in x {
                            if let tt = y as? [String:Any]{
                                var isFolder: Bool = false
                                var isFile: Bool = false
                                var isRoot: Bool = false
                                var FolderName: String = ""
                                var fileType: String = "File"
                                var size: Int = 0
                                var fileId: String = ""
                                for t in tt {
                                    var keyname = t.key
                                    var keyval = t.value
                                    if keyname == "name" && keyval as! String == "root"{
                                        isRoot = true
                                        break
                                        
                                    }
                                    else if keyname == "name" && keyval as! String != "root"{
                                        isRoot = false
                                        FolderName = keyval as! String
                                    }
                                    if keyname == "size"{
                                        size = keyval as! Int
                                    }
                                    if keyname == "folder"{
                                        isFolder = true
                                        fileType = "Folder"
                                    }
                                    else if keyname == "file"{
                                        isFile = true
                                    }
                                    else if keyname == "id"{
                                        fileId = keyval as! String
                                    }
                                }
                                var abc = ""
                                if(!isRoot){
                                    self.OneDriveView.items += [OutlineItem(title: FolderName as String,subitems: [],fileType: fileType,fileId:fileId,FileSize: size)]
                                }
                                
                            }
                            
                        }
                    }
                }
                DispatchQueue.main.async {
                    self.OneDriveView.accessToken = self.accessToken
                           self.present(self.OneDriveView,animated: true)
                       }
            } // <- Swift Dictionary
            
            print(result)

            }.resume()

        
    }
    
    func getAddressFromLatLon(pdblLatitude: String, withLongitude pdblLongitude: String) {
        
        var center : CLLocationCoordinate2D = CLLocationCoordinate2D()
        let lat: Double = Double("\(pdblLatitude)")!
        //21.228124
        let lon: Double = Double("\(pdblLongitude)")!
        //72.833770
        let ceo: CLGeocoder = CLGeocoder()
        center.latitude = lat
        center.longitude = lon
        
        let loc: CLLocation = CLLocation(latitude:center.latitude, longitude: center.longitude)
        
        
        ceo.reverseGeocodeLocation(loc, completionHandler:
            {(placemarks, error) in
                if (error != nil)
                {
                    print("reverse geodcode fail: \(error!.localizedDescription)")
                }
                let pm = placemarks! as [CLPlacemark]
                
                if pm.count > 0 {
                    let pm = placemarks![0]
                    
                    var addressString : String = ""
                    if pm.name != nil {
                        addressString = addressString + pm.name! + ", "
                    }
                    if pm.subLocality != nil {
                        addressString = addressString + pm.subLocality! + ", "
                    }
                    if pm.subAdministrativeArea != nil {
                        addressString = addressString + pm.locality! + ", "
                    }
                    if pm.administrativeArea != nil {
                        addressString = addressString + pm.administrativeArea! + ", "
                    }
                    if pm.country != nil {
                        addressString = addressString + pm.country! + ", "
                    }
                    if pm.postalCode != nil {
                        addressString = addressString + pm.postalCode! + " "
                    }
                    let ApplicantID=self.preferences.string(forKey: "ApplicantID")
                    let FeedID=self.preferences.string(forKey: "CheckinFeeID");
                    
                    WebRequest.InsertCurrentLocation( Latitude: center.latitude, Longitude: center.longitude , WebsiteID: "9",ContactID: ApplicantID ?? "",FeedID:FeedID ?? "0",IP:"")
                    

                    
                    print(addressString)
                }
        })
        
    }
    
    override func didReceiveMemoryWarning() {
            super.didReceiveMemoryWarning()
            // Dispose of any resources that can be recreated.
        }
    override func dismiss(animated flag: Bool, completion: (() -> Void)?)
    {
        if self.presentedViewController != nil {
            super.dismiss(animated: flag, completion: completion)
        }
    }

    
    func setSpeakerStates(enabled: Bool)
       {
           let session = AVAudioSession.sharedInstance()
           var _: Error?
           try? session.setCategory(AVAudioSession.Category.playAndRecord)
           try? session.setMode(AVAudioSession.Mode.voiceChat)
           if enabled {
               try? session.overrideOutputAudioPort(AVAudioSession.PortOverride.speaker)
           } else {
               try? session.overrideOutputAudioPort(AVAudioSession.PortOverride.none)
           }
           try? session.setActive(true)
       }
   
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if let url = navigationAction.request.url {
            if(IsFullScreenOn){
                IsFullScreenOn = false
                HomePage.scrollView.contentInsetAdjustmentBehavior = .always
                UIApplication.shared.isStatusBarHidden = false
                let paddingConstant:CGFloat = 0.1

                        HomePage.translatesAutoresizingMaskIntoConstraints = true

                        HomePage.topAnchor.constraint(equalTo: self.view.topAnchor, constant: paddingConstant).isActive = false
                HomePage.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: -0.2).isActive = false
                        HomePage.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: paddingConstant).isActive = false
                        HomePage.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -paddingConstant).isActive = false
                
                view.addSubview(HomePage)
                  
                  
                      let statusBarView =  UIView()
                      statusBarView.frame = UIApplication.shared.statusBarFrame
                      statusBarView.backgroundColor = UIColor.white
                      view.addSubview(statusBarView)
            }
            if url.absoluteString.contains("backtologin") {
                decisionHandler(.allow)
                preferences.set("LoggedOut", forKey: "UserSignUp")
                let storyBoard : UIStoryboard = UIStoryboard(name: "HomePage", bundle:nil)
                let nextViewController = storyBoard.instantiateViewController(withIdentifier: "Main") as! ViewController
                
                self.present(nextViewController, animated:true, completion:nil)
                return
            }
            else if url.absoluteString.contains("GDRIVE") || url.absoluteString.contains("DropBoxFile") || url.absoluteString.contains("ONEDRIVE"){
                var values: Array<Substring>;
            
                let bkpUrl: String = url.absoluteString.replacingOccurrences(of: "intent://GDRIVE&", with: "").replacingOccurrences(of: "#Intent;scheme=http;", with: "").replacingOccurrences(of: "intent://DropBoxFile&", with: "")
                values = bkpUrl.split(separator: "&");
                
                for x in values{
                    if x.contains("ActivityID"){
                        let arr = x.split(separator: "=");
                        if arr.count > 1
                        {
                            preferences.set(arr[1], forKey: "ActivityID")
                        }
                        
                    } else if (x.contains("FeedChannelID")) {
                        let arr = x.split(separator: "=");
                        preferences.set(arr[1], forKey: "FeedChannelIDToShare")
                    }
                }
                
                
                if(!GOOGLE_DRIVE_LOGGED_IN && url.absoluteString.contains("GDRIVE")){
                    
                    setupGoogleSignIn()
                }
                else if(url.absoluteString.contains("ONEDRIVE")){
                    LoadOneDrive()
                }
                else {
                    if url.absoluteString.contains("DropBoxFile")
                    {
                        
                        LoadDropBox{(data1) in
                            DispatchQueue.main.async {
                                       self.present(self.DropboxView,animated: true)
                                   }
                        }
                    }
                    else if url.absoluteString.contains("GDRIVE")
                    {
                        //LoadGDrive()
                    }
                    
                }
            }
            else if url.absoluteString.contains("SpeakerOn"){
                setSpeakerStates(enabled: true)
            }
            else if url.absoluteString.contains("SpeakerOff"){
                setSpeakerStates(enabled: false)
            }
            
            else if url.absoluteString.contains("OpenFullScreenMode"){
                var values: Array<Substring>;
                let bkpUrl: String = url.absoluteString.replacingOccurrences(of: "intent://OpenFullScreenMode&", with: "").replacingOccurrences(of: "#Intent;scheme=http;", with: "")
                values = bkpUrl.split(separator: "=");
                var isFullScreen: String = String(values[1])
                if(isFullScreen == "true"){
                    IsFullScreenOn = true
                    HomePage.scrollView.contentInsetAdjustmentBehavior = .never
                    UIApplication.shared.isStatusBarHidden = true

                    let paddingConstant:CGFloat = 0.1

                            HomePage.translatesAutoresizingMaskIntoConstraints = false
//
                    HomePage.topAnchor.constraint(equalTo: self.view.topAnchor, constant: paddingConstant).isActive = true
                    HomePage.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: 1.0).isActive = true
                            HomePage.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: paddingConstant).isActive = true
                            HomePage.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -paddingConstant).isActive = true
                    
                    
                  view.addSubview(HomePage)


                        let statusBarView =  UIView()
                        statusBarView.frame = UIApplication.shared.statusBarFrame
                        statusBarView.backgroundColor = UIColor.clear
                        view.addSubview(statusBarView)


                }
                else if (isFullScreen == "false"){
                    IsFullScreenOn = false
                    HomePage.scrollView.contentInsetAdjustmentBehavior = .always
                    UIApplication.shared.isStatusBarHidden = false
                    let paddingConstant:CGFloat = 0.1

                            HomePage.translatesAutoresizingMaskIntoConstraints = true

                            HomePage.topAnchor.constraint(equalTo: self.view.topAnchor, constant: paddingConstant).isActive = false
                    HomePage.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: -0.2).isActive = false
                            HomePage.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: paddingConstant).isActive = false
                            HomePage.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -paddingConstant).isActive = false
                    
                    let statusBarView =  UIView()
                    statusBarView.frame = UIApplication.shared.statusBarFrame
               
                    statusBarView.backgroundColor = UIColor.white
                
                    view.addSubview(statusBarView)
                }
            }
            else if url.absoluteString.contains("CheckInFlag=0")
            {
                let arr=url.absoluteString.split(separator: "=");
                let FeedID=arr[2].replacingOccurrences(of: "#Intent;scheme", with: "");
                preferences.set(FeedID, forKey: "CheckinFeeID")
                getCurrentLatLong();
               
            }
            else if url.absoluteString.contains("GetAllContacts") ||
                        url.absoluteString.contains("getcontacts")
            {
                self.requestAccess(completionHandler: { (permission) in
                               print("The user said \(permission)")
                           })
                //let contacts = PhoneContact.getContacts() // here calling the getContacts methods
                   // var arrPhoneNumbers = [String]()
                if url.absoluteString.contains("getcontacts"){
                    
                    preferences.set("getContacts", forKey: "ContactType")
                    var values: Array<Substring>;
                                                   
                    let bkpUrl: String = url.absoluteString.replacingOccurrences(of: "intent://getcontacts&", with: "").replacingOccurrences(of: "#Intent;scheme=https", with: "");
                    values = bkpUrl.split(separator: "&");
                    for x in values{
                        if x.contains("FriendFeedChannelID"){
                            let arr = x.split(separator: "=");
                            preferences.set(arr[1], forKey: "FriendFeedChannelID")
                        } else if (x.contains("UserFeedChannelID")) {
                            let arr = x.split(separator: "=");
                            preferences.set(arr[1], forKey: "UserFeedChannelID")
                        } else if (x.contains("PubnubChannel")) {
                            let arr = x.split(separator: "=");
                            preferences.set(arr[1], forKey: "PubnubChannel")
                        }
                    }
                }
                else if url.absoluteString.contains("GetAllContacts")
                {
                    preferences.set("GetAllContacts", forKey: "ContactType")
                }
                
             //var allContacts = GetContactsListArray()
                let vc = CNContactPickerViewController()
                
                vc.delegate = self
                present(vc,animated: true)
                //To Invite the contact
                //popOverVC=UIStoryboard(name:"Main",bundle:nil).instantiateViewController(withIdentifier: "contactListPopUpID")as! PhoneContactPopupViewController
//                popOverVC.todos=allContacts
//                self.addChild(popOverVC)
//                popOverVC.view.frame=self.view.frame
//                self.view.addSubview(popOverVC.view)
//                popOverVC.didMove(toParent: self)
               
                //To Share The Contact
                //                var allContacts = GetContactsListArray()
                //                   let popOverVC=UIStoryboard(name:"Main",bundle:nil).instantiateViewController(withIdentifier: "ShareContactPopUpID")as! ShareContactViewController
                //                   popOverVC.todos=allContacts
                //                   self.addChild(popOverVC)
                //                   popOverVC.view.frame=self.view.frame
                //                   self.view.addSubview(popOverVC.view)
                //                   popOverVC.didMove(toParent: self)
            }
            else if url.absoluteString.contains("OpenDrop"){
                DropboxClientsManager.unlinkClients()
                
                LoadDropBox{(data1) in
                    DispatchQueue.main.async {
                        self.DropboxView.ParentPath = ""
                               self.present(self.DropboxView,animated: true)
                           }

                }
                
            }
            else if url.absoluteString.contains("openGdrive"){
                setupGoogleSignIn()
            }
            else if url.absoluteString.contains("OpenOneDrive"){
                LoadOneDrive()
            }
            else if url.absoluteString
                        .contains("opencontact"){
                var values: Array<Substring>;
                var FeedID: String = "";
                var ContactNo: String="";
                var BtnType: String="";
           // intent://opencontact&FeedID=@Model.FeedID&ContactNo=@Model._FeedContacts[0].ContactNo&BtnType=Create#Intent;
                let bkpUrl: String = url.absoluteString.replacingOccurrences(of: "intent://opencontact&", with: "").replacingOccurrences(of: "#Intent;", with: "");
                values = bkpUrl.split(separator: "&");
                for x in values{
                    if x.contains("FeedID"){
                        let arr = x.split(separator: "=");
                        FeedID = String(arr[1])
                    } else if (x.contains("ContactNo")) {
                        let arr = x.split(separator: "=");
                        if(arr.count>1){
                            ContactNo = String(arr[1])
                        }
                        
                    } else if (x.contains("BtnType")) {
                        let arr = x.split(separator: "=");
                        BtnType = String(arr[1])
                    }
                }
                
                WebRequest.GetAllFeedContacts(FeedID: FeedID, ContactNo: ContactNo,preferences: preferences)
                
                timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.OpenCreateContact), userInfo: nil, repeats: true)
                
            }
            else if url.absoluteString.contains("AddToNewContact"){
                var values: Array<Substring>;
                var Number: String = "";
                var Name: String="";
                var Email: String="";
                let url1 =  url.description.removingPercentEncoding
          
                let bkpUrl: String = url1?.replacingOccurrences(of: "intent://AddToNewContact&", with: "").replacingOccurrences(of: "#Intent;", with: "") ?? "";
                values = bkpUrl.split(separator: "&");
              
                for x in values {
                    if (x.contains("ContactToAdd")) {
                        let arr = x.split(separator: "=")
                        Number=String(arr[1]);
                    }
                    else if(x.contains("ContactEmail")) {
                        let arr = x.split(separator: "=")
                        Email=String(arr[1]);
                    }
                    else if(x.contains("ContactName")) {
                        let arr = x.split(separator: "=")
                        Name=String(arr[1]);
                    }

            }
                Name = Name.replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "\n", with: "").replacingOccurrences(of: "/", with: "")
                
                let VcardString = "BEGIN:VCARD \n" +
                "VERSION:2.1 \n" +
                "FN:\(Name) \n" +
                "N:;\(Name) \n" +
                "TITLE:Admin \n" +
                "TEL;CELL:\(Number) \n" +
                "TEL;WORK;VOICE: \n" +
                "EMAIL;WORK;INTERNET:\(Email) \n" +
                //"URL:www.facebook.com \n" +
                "ADR;WORK:;; \n" +
                "ORG: \n" +
                "END:VCARD"
                preferences.set(VcardString, forKey: "VcardString")
                timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.OpenCreateContact), userInfo: nil, repeats: true)
            }
            else if url.absoluteString.contains("CallToLeadUser"){
                var values: Array<Substring>;
               
                var MobileNumber: String = ""
                var FeedChannelID: String = ""
                var LeadThreadID: String = ""
                var ProjectName: String = ""
                let url1 =  url.description.removingPercentEncoding
                let Associate_ID: String = ""
           
                let bkpUrl: String = url1?.replacingOccurrences(of: "intent://CallToLeadUser&", with: "").replacingOccurrences(of: "#Intent;", with: "") ?? "";
                values = bkpUrl.split(separator: "&");
              
                for x in values {
                    if (x.contains("Mobile")) {
                        let arr = x.split(separator: "=")
                        MobileNumber=String(arr[1]);
                    }
                    else if(x.contains("FeedChannelID")) {
                        let arr = x.split(separator: "=")
                        FeedChannelID=String(arr[1]);
                    }
                    else if(x.contains("LeadThreadID")) {
                        let arr = x.split(separator: "=")
                        LeadThreadID=String(arr[1]);
                    }
                    else if(x.contains("ProjectName")) {
                        let arr = x.split(separator: "=")
                        ProjectName=String(arr[1]);
                    }
                    
                }
                preferences.set("",forKey: "LeadThreadID1")
                preferences.set(LeadThreadID,forKey: "LeadThreadID")
                CreateContactFolder(FeedChannelID: FeedChannelID,LeadThreadID: LeadThreadID,Associate_ID: Associate_ID, ProjectName: ProjectName,CreateType: "");
                
                if let url = URL(string: "tel://\(MobileNumber)"),
                        UIApplication.shared.canOpenURL(url) {
                        UIApplication.shared.open(url, options: [:], completionHandler: nil)
                }
//                String uri = "tel:" + MobileNumber;
//                Intent intent = new Intent(Intent.ACTION_DIAL, Uri.parse(uri));
//                intent.setData(Uri.parse(uri));
//                startActivity(intent);
            }
            else if url.absoluteString.contains("GetDirection"){
                var values: Array<Substring>;
                var Lat: String = "";
                var Long:String = "";
                let url1 =  url.description.removingPercentEncoding
                
                let bkpUrl: String = url1?.replacingOccurrences(of: "intent://GetDirection&", with: "").replacingOccurrences(of: "#Intent;", with: "").replacingOccurrences(of: "scheme=https;", with: "") ?? "";
                values = bkpUrl.split(separator: "&");
                
                for x in values {
                    if (x.contains("Latitude")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            Lat = String(arr[1]);
                        }

                    } else if (x.contains("Longitude")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            Long = String(arr[1]);
                        }

                    }
                }
                
                self.openMapForPlace(lat1: Lat as NSString, lng1: Long as NSString)
            }
            else if url.absoluteString.contains("ShareToAnother")
            {
                var val = url.description.removingPercentEncoding
                var url1 = val?.replacingOccurrences(of: "intent://ShareToAnother&", with: "").replacingOccurrences(of: "#Intent;scheme=https;", with: "").replacingOccurrences(of: "https", with: "https:") ?? "";
                
                let textToShare = [ url1 ]
                       let activityViewController = UIActivityViewController(activityItems: textToShare, applicationActivities: nil)
                       activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
                       
                       // exclude some activity types from the list (optional)
                       //activityViewController.excludedActivityTypes = [ UIActivity.ActivityType.airDrop, UIActivity.ActivityType.postToFacebook ]
                       
                       // present the view controller
                       self.present(activityViewController, animated: true, completion: nil)
                //var url1="intent://ShareToAnother&amp;https://www.grapevine.work/workplace/SingleFeed?FeedID=3538905&amp;LoginContactID=APL-5#Intent;scheme=https;"
            }
            else if url.absoluteString.starts(with: "geo:"){
                let val = url.description.removingPercentEncoding?.split(separator: "?")
                var url1: String = String(val?[0] ?? "")
                let val1 = url1.replacingOccurrences(of: "geo:", with: "").split(separator: ",")
                let lat = val1[0]
                let long = val1[1]
                self.openMapForPlace(lat1: lat as NSString, lng1: long as NSString)
            }
            else if url.absoluteString.contains("ShareCRMFile")
            {
                var values: Array<Substring>;
                var MediaType: String = "";
                var LeadID:String = "";
                var Items: String = "";
                var mobile: String = "";
                var ProjectID: String = "";
                var FacebookUserID: String = "";
                var ShareWhat: String = "1";
                var AssociateID: String = "";
                var Project_Name: String = "";
                var FeedChannelID: String = "";
                let url1 =  url.description.removingPercentEncoding
                let Associate_ID: String = ""
           
                let bkpUrl: String = url1?.replacingOccurrences(of: "intent://ShareCRMFile&", with: "").replacingOccurrences(of: "#Intent;", with: "") ?? "";
                values = bkpUrl.split(separator: "&");
              
                for x in values {
                    if (x.contains("LeadID")) {
                        let arr = x.split(separator: "=")
                        LeadID = String(arr[1]);

                    } else if (x.contains("Items")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            Items = String(arr[1]);
                        }

                    } else if (x.contains("mobile")) {
                        let arr = x.split(separator: "=")
                        mobile = String(arr[1]);

                    } else if (x.contains("MediaType")) {
                        let arr = x.split(separator: "=")
                        MediaType = String(arr[1]);

                    } else if (x.contains("ProjectID")) {
                        let arr = x.split(separator: "=")
                        ProjectID = String(arr[1]);

                    } else if (x.contains("FacebookUserID")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            FacebookUserID = String(arr[1]);
                        }
                    }
                    else if (x.contains("ShareWhat")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            ShareWhat = String(arr[1]);
                        }
                    } else if (x.contains("AssociateID")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            AssociateID = String(arr[1]);
                        }
                    }
                    else if (x.contains("FeedChannelID")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            FeedChannelID = String(arr[1]);
                        }
                    }
                    else if (x.contains("Project_Name")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            Project_Name = String(arr[1]);
                        }
                    }
                    
                }
                CreateContactFolder(FeedChannelID: FeedChannelID, LeadThreadID: LeadID, Associate_ID: AssociateID, ProjectName: Project_Name,CreateType: "Share");
                var ActivitySubTypeID: String = "AST-17";
                var ActivityChannelID: String = "";
                var ActivityDescription: String = "Project Info, Images, Documents  Shared";
                if MediaType == "WhatsApp"
                {
                    ActivityChannelID = "CHN-4"
                    do{
                        
                            mobile = mobile.replacingOccurrences(of: "+", with: "").replacingOccurrences(of: "-", with: "")
                        if ShareWhat != "5"{
                            preferences.set("WhatsAppShare", forKey: "DownloadType")
                            preferences.set("ShareWhat", forKey: ShareWhat)
                            timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.OpenFileThroughIntent), userInfo: nil, repeats: true)
                            self.DownloadFuncCallCount = 0
                            self.isFileDownloaded = 0
                            WebRequest.Whatsappmail(leadthreadid: LeadID, kbcdescription: "", Project_ID: ProjectID, ShareWhat: ShareWhat, preferences: preferences){ (data) in
                                self.isFileDownloaded = 0
                                var twDataArray = (data as! NSArray) as Array
                                //self.DownloadFuncCallCount = twDataArray.count
                            
                             
                                if  data is Array<AnyObject> {
                                    for json1 in data as! Array<AnyObject>{
                                       // self.DownloadFuncCallCount = self.DownloadFuncCallCount + 1
                                        var bkpUrl : String = (json1["ArticleFilePath"] as AnyObject? as? String) ?? ""
                                        bkpUrl = bkpUrl.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
                                        let url: URL? = URL(string: bkpUrl)
                                        let Extension: String? = url?.pathExtension
                                        if ShareWhat == "1"{
                                            if Extension == "png" || Extension == "jpg" || Extension == "jpeg"{
                                                self.DownloadFuncCallCount =  self.DownloadFuncCallCount + 1
                                                self.DownloadFiles(FileURL: bkpUrl)
                                            }
                                        }
                                        else if ShareWhat == "2"{
                                             if(Extension == "xlsx" || Extension == "xls" || Extension == "doc" || Extension == "docx" || Extension == "ppt" || Extension == "pptx" || Extension == "txt" || Extension == "pdf")
                                            {
                                                self.DownloadFuncCallCount =  self.DownloadFuncCallCount + 1
                                                self.DownloadFiles(FileURL: bkpUrl)
                                            }
                                        }
                                       
                                        
                                    
                                    }
                                }
                                print("items length: \(self.DownloadFuncCallCount)")
                                print("done")
                            }
                        }
                        else if ShareWhat == "5"{
                            WebRequest.Whatsappmail(leadthreadid: LeadID, kbcdescription: "", Project_ID: ProjectID, ShareWhat: ShareWhat, preferences: preferences){ (data) in
                                var MediaText: String = ""
                                
                                   if  data is Array<AnyObject> {
                                       for json1 in data as! Array<AnyObject>{
                                          // self.DownloadFuncCallCount = self.DownloadFuncCallCount + 1
                                           var bkpUrl : String = (json1["ArticleFilePath"] as AnyObject? as? String) ?? ""
                                           bkpUrl = bkpUrl.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
                                           if MediaText == ""{
                                               MediaText = bkpUrl
                                           }
                                           else {
                                               MediaText = MediaText + ", " + bkpUrl
                                           }
                                       }
                                   }
                                mobile = mobile.replacingOccurrences(of: "+", with: "").replacingOccurrences(of: "-", with: "")
                                //let phoneNumber =  "+989160000000" // you need to change this number
                                let appURL = URL(string: "https://api.whatsapp.com/send?phone=\(mobile)&text=\(MediaText)")!
                                if UIApplication.shared.canOpenURL(appURL) {
                                    if #available(iOS 10.0, *) {
                                        UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
                                    }
                                    else {
                                        UIApplication.shared.openURL(appURL)
                                    }
                                }
                                
                            }
                           
                        }
                    }
                    catch let error{
                       
                    }
                }
                else if MediaType == "Messenger"{
                    ActivityChannelID = "CHN-4"
                    do{
                        
                            mobile = mobile.replacingOccurrences(of: "+", with: "").replacingOccurrences(of: "-", with: "")
                        if ShareWhat != "5"{
                            preferences.set("MessengerShare", forKey: "DownloadType")
                            preferences.set("ShareWhat", forKey: ShareWhat)
                            timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.OpenFileThroughIntent), userInfo: nil, repeats: true)
                            self.DownloadFuncCallCount = 0
                            self.isFileDownloaded = 0
                            WebRequest.Whatsappmail(leadthreadid: LeadID, kbcdescription: "", Project_ID: ProjectID, ShareWhat: ShareWhat, preferences: preferences){ (data) in
                                self.isFileDownloaded = 0
                                var twDataArray = (data as! NSArray) as Array
                                //self.DownloadFuncCallCount = twDataArray.count
                            
                             
                                if  data is Array<AnyObject> {
                                    for json1 in data as! Array<AnyObject>{
                                       // self.DownloadFuncCallCount = self.DownloadFuncCallCount + 1
                                        var bkpUrl : String = (json1["ArticleFilePath"] as AnyObject? as? String) ?? ""
                                        bkpUrl = bkpUrl.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
                                        let url: URL? = URL(string: bkpUrl)
                                        let Extension: String? = url?.pathExtension
                                        if ShareWhat == "1"{
                                            if Extension == "png" || Extension == "jpg" || Extension == "jpeg"{
                                                self.DownloadFuncCallCount =  self.DownloadFuncCallCount + 1
                                                self.DownloadFiles(FileURL: bkpUrl)
                                            }
                                        }
                                        else if ShareWhat == "2"{
                                            if(Extension == "xlsx" || Extension == "xls" || Extension == "doc" || Extension == "docx" || Extension == "ppt" || Extension == "pptx" || Extension == "txt" || Extension == "pdf")
                                            {
                                                self.DownloadFuncCallCount =  self.DownloadFuncCallCount + 1
                                                self.DownloadFiles(FileURL: bkpUrl)
                                            }
                                        }
                                       
                                        
                                    
                                    }
                                }
                                print("items length: \(self.DownloadFuncCallCount)")
                                print("done")
                            }
                        }
                        else if ShareWhat == "5"{
                            WebRequest.Whatsappmail(leadthreadid: LeadID, kbcdescription: "", Project_ID: ProjectID, ShareWhat: ShareWhat, preferences: preferences){ (data) in
                                var MediaText: String = ""
                                
                                   if  data is Array<AnyObject> {
                                       for json1 in data as! Array<AnyObject>{
                                          // self.DownloadFuncCallCount = self.DownloadFuncCallCount + 1
                                           var bkpUrl : String = (json1["ArticleFilePath"] as AnyObject? as? String) ?? ""
                                           bkpUrl = bkpUrl.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
                                           if MediaText == ""{
                                               MediaText = bkpUrl
                                           }
                                           else {
                                               MediaText = MediaText + ", " + bkpUrl
                                           }
                                       }
                                   }
                                mobile = mobile.replacingOccurrences(of: "+", with: "").replacingOccurrences(of: "-", with: "")
                                //let phoneNumber =  "+989160000000" // you need to change this number
                                let appURL = URL(string: "https://api.whatsapp.com/send?phone=\(mobile)&text=\(MediaText)")!
                                if UIApplication.shared.canOpenURL(appURL) {
                                    if #available(iOS 10.0, *) {
                                        UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
                                    }
                                    else {
                                        UIApplication.shared.openURL(appURL)
                                    }
                                }
                                
                            }
                           
                        }
                    }
                    catch let error{
                       
                    }
                }
                                                         
                                                           
                WebRequest.Crm_Add_Activity(LeadThreadID: LeadID, OldActivityThreadID: "", ActivitySubTypeID: ActivitySubTypeID, ActivityChannelID: ActivityChannelID, ActivityDescription:ActivityDescription, schedule_date: "", Schedule_Enddate: "", AssociateID: AssociateID, ActivityReport: "", OldActivityReport: "", Enddatetime: "", ActivityTagtypedata: "", ActivityLocationTypeID: ""){ (data1) in
                    
                    WebRequest.Crm_Add_Activity(LeadThreadID: LeadID, OldActivityThreadID:data1, ActivitySubTypeID: "", ActivityChannelID: ActivityChannelID, ActivityDescription:ActivityDescription, schedule_date: "", Schedule_Enddate: "", AssociateID: AssociateID, ActivityReport: "", OldActivityReport: "", Enddatetime: "", ActivityTagtypedata: "", ActivityLocationTypeID: ""){
                        (data) in
                        
                        let ThreadStageID: String = "LTS12";
                        WebRequest.crm_updateleadstage(ThreadStageID: ThreadStageID, Targetconversiondate: "", LeadThreadID: LeadID){(response) in
                            
                        }
                        
                    }
                    
                }
       
                
            }
            else if url.absoluteString.contains("createcontact"){
                CreateContactFolder(FeedChannelID: "", LeadThreadID: "", Associate_ID: "", ProjectName: "",CreateType: "");
//                let phoneNumber = "+123123123"
////                if let url = URL(string: "tel:\(phoneNumber)") {
////                    UIApplication.shared.open(url)
////                }
//                if let url = URL(string: "tel://\(phoneNumber)"),
//                        UIApplication.shared.canOpenURL(url) {
//                        UIApplication.shared.open(url, options: [:], completionHandler: nil)
//
//                }
                
//                preferences.set("",forKey: "LeadThreadID1")
//                preferences.set("LTH-94096-0000013423",forKey: "LeadThreadID")
//                WebRequest.crm_feed_Get_leadthread_from_mobile(AssociateMobileNo: "7798541455", LeadMobileNo: "9167167587", preferences: preferences)
//                timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.LeadActivityOnCall), userInfo: nil, repeats: true)
              
            }
            else if
                url.absoluteString.contains("downloadfile")
                    || url.absoluteString.contains("downloadreceipt")
                    || url.absoluteString.contains("ShareFileToOtherApp")
            {
                var urlType: String = ""
                if url.absoluteString.contains("downloadfile")
                    || url.absoluteString.contains("downloadreceipt"){
                    urlType = "downloadfile"
                }
                else if url.absoluteString.contains("ShareFileToOtherApp"){
                    urlType = "ShareFileToOtherApp"
                }
                preferences.set(urlType, forKey: "DownloadType")
                //let url1 =  url.description.removingPercentEncoding
                var fileURL: String = url.description
                fileURL = fileURL.replacingOccurrences(of: "https//", with: "https://").replacingOccurrences(of: "http//", with: "http://")
                //let url1 = "https://cdn.grapevine.work/grapevine.work/feedChannelImages/26/Logo/image/0b3b5522-d9dd-4c1e-896d-76ed9a579396.jpg"
                let bkpUrl: String = fileURL.replacingOccurrences(of: "intent://downloadfile&", with: "").replacingOccurrences(of: "intent://downloadreceipt&", with: "").replacingOccurrences(of: "#Intent", with: "").replacingOccurrences(of: ";scheme=http;", with: "").replacingOccurrences(of: "intent://ShareFileToOtherApp&", with: "") ;
                
                ImagesList = []
                self.isFileDownloaded = 0
                self.DownloadFuncCallCount = 1
                timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.OpenFileThroughIntent), userInfo: nil, repeats: true)
                DownloadFiles(FileURL: bkpUrl)
   
            }
            else if url.absoluteString.contains("https://wa.me"){
//                let value = url.absoluteString.split(separator: "/")
//                var Mobile: String = String(value[2]);
//                Mobile = Mobile.replacingOccurrences(of: "+", with: "").replacingOccurrences(of: "-", with: "")
//                //let phoneNumber =  "+989160000000" // you need to change this number
//                let appURL = URL(string: "https://api.whatsapp.com/send?phone=\(Mobile)&text=")!
//                if UIApplication.shared.canOpenURL(appURL) {
//                    if #available(iOS 10.0, *) {
//                        UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
//                    }
//                    else {
//                        UIApplication.shared.openURL(appURL)
//                    }
//                }
                
                whatsappShareWithImages()
            }
            else if url.absoluteString.contains("GetLeadFiles")
            {
                var values: Array<Substring>;
                var ProjectID: String = "";
                var LeadID:String = "";
                let url1 =  url.description.removingPercentEncoding
                let bkpUrl: String = url1?.replacingOccurrences(of: "intent://GetLeadFiles&", with: "").replacingOccurrences(of: "#Intent;", with: "").replacingOccurrences(of: "scheme=http;", with: "") ?? "";
                values = bkpUrl.split(separator: "&");
                for x in values {
                    if (x.contains("LeadThreadID")) {
                        let arr = x.split(separator: "=")
                        LeadID = String(arr[1]);

                    } else if (x.contains("ProjectID")) {
                        let arr = x.split(separator: "=")
                        if(arr.count>1){
                            ProjectID = String(arr[1]);
                        }

                    }
                }
                preferences.set("GetLeadFiles", forKey: "DownloadType")
                timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.OpenFileThroughIntent), userInfo: nil, repeats: true)
                self.DownloadFuncCallCount = 0
                self.isFileDownloaded = 0
                
                var Mobile: String = "+916396911076"
                
                WebRequest.Whatsappmail(leadthreadid: LeadID, kbcdescription: "", Project_ID: ProjectID, ShareWhat: "1", preferences: preferences){ (data) in
                    self.isFileDownloaded = 0
//                    var twDataArray = (data as! NSArray) as Array
//                    //self.DownloadFuncCallCount = twDataArray.count
//                    var MediaText: String = ""
//
//                       if  data is Array<AnyObject> {
//                           for json1 in data as! Array<AnyObject>{
//                              // self.DownloadFuncCallCount = self.DownloadFuncCallCount + 1
//                               var bkpUrl : String = (json1["ArticleFilePath"] as AnyObject? as? String) ?? ""
//                               bkpUrl = bkpUrl.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
//                               if MediaText == ""{
//                                   MediaText = bkpUrl
//                               }
//                               else {
//                                   MediaText = MediaText + ", " + bkpUrl
//                               }
//                           }
//                       }
//                    Mobile = Mobile.replacingOccurrences(of: "+", with: "").replacingOccurrences(of: "-", with: "")
//                    //let phoneNumber =  "+989160000000" // you need to change this number
//                    let appURL = URL(string: "https://api.whatsapp.com/send?phone=\(Mobile)&text=\(MediaText)")!
//                    if UIApplication.shared.canOpenURL(appURL) {
//                        if #available(iOS 10.0, *) {
//                            UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
//                        }
//                        else {
//                            UIApplication.shared.openURL(appURL)
//                        }
//                    }
//
                    if  data is Array<AnyObject> {
                        for json1 in data as! Array<AnyObject>{
                           // self.DownloadFuncCallCount = self.DownloadFuncCallCount + 1
                            var bkpUrl : String = (json1["ArticleFilePath"] as AnyObject? as? String) ?? ""
                            bkpUrl = bkpUrl.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
                            let url: URL? = URL(string: bkpUrl)
                            let Extension: String? = url?.pathExtension

//                            if(Extension == "xlsx" || Extension == "xls" || Extension == "doc" || Extension == "docx" || Extension == "ppt" || Extension == "pptx" || Extension == "txt" || Extension == "pdf")
                            if(Extension == "png" || Extension == "jpeg" || Extension == "jpg")
                            {
                                self.DownloadFuncCallCount =  self.DownloadFuncCallCount + 1
                                self.DownloadFiles(FileURL: bkpUrl)
                            }


                        }
                    }
                    print("items length: \(self.DownloadFuncCallCount)")
                    print("done")
                }
            }
            else if url.absoluteString.contains("open=sharedlink"){
                var url1 = url.absoluteString.removingPercentEncoding
                url1 = url1?.replacingOccurrences(of: "intent://", with: "")
                    .replacingOccurrences(of: "#Intent;scheme=https;open=sharedlink;end", with: "")
                    .replacingOccurrences(of: "https", with: "https:")
                let SharedUrl: URL = URL(string: url1!)!
                if UIApplication.shared.canOpenURL(SharedUrl) {
                    UIApplication.shared.open(SharedUrl, options: [:], completionHandler: nil)
                    //If you want handle the completion block than
                    UIApplication.shared.open(SharedUrl, options: [:], completionHandler: { (success) in
                         print("Open url : \(success)")
                    })
                }
                
                    
            }
            else if url.absoluteString.contains("ContactID") || url.absoluteString.contains("ApplicantID")
            {
                
                if url.absoluteString.contains("ContactID")
                {
                    let ApplicantID=getQueryStringParameter(url: url.absoluteString,param: "ContactID");
                    preferences.set(ApplicantID, forKey: "ApplicantID")
                    let fcmToken=self.preferences.string(forKey: "fcmToken")
                     let DeviceID=UIDevice.current.identifierForVendor!.uuidString;
                    WebRequest.UpdateToken(ApplicantID: ApplicantID ?? "",DeviceID: DeviceID ,Token: fcmToken ?? ""  )
                    WebRequest.GetloginDetailsOverContactID(ContactID: ApplicantID ?? "",preferences: preferences)
                }
                else if url.absoluteString.contains("ApplicantID")
                {
                    let ApplicantID=getQueryStringParameter(url: url.absoluteString,param: "ApplicantID");
                    preferences.set(ApplicantID, forKey: "ApplicantID")
                    let fcmToken=self.preferences.string(forKey: "fcmToken")
                    let DeviceID=UIDevice.current.identifierForVendor!.uuidString;
                    WebRequest.UpdateToken(ApplicantID: ApplicantID ?? "",DeviceID: DeviceID ,Token: fcmToken ?? ""  )
                    WebRequest.GetloginDetailsOverContactID(ContactID: ApplicantID ?? "",preferences: preferences)
                }
                
                
            }
        }
        
        decisionHandler(.allow)
    }
    
    private func setupGoogleSignIn() {
        GIDSignIn.sharedInstance().delegate = self
        //GIDSignIn.sharedInstance().uiDelegate = self
        GIDSignIn.sharedInstance().shouldFetchBasicProfile = true;
        GIDSignIn.sharedInstance()?.presentingViewController = self
//        GIDSignIn.sharedInstance().allowsSignInWithBrowser = false;
//        GIDSignIn.sharedInstance().allowsSignInWithWebView = true;
        GIDSignIn.sharedInstance().scopes = [kGTLRAuthScopeDrive]
        GIDSignIn.sharedInstance().signIn()
    }
    func requestAccess(completionHandler: @escaping (Permission) -> ()) {
           self.contactsStore.requestAccess(for: .contacts, completionHandler: { (granted, error) in
               if granted {
                   completionHandler(.granted)
               } else {
                   completionHandler(.denied)
               }
           })
       }
    enum Permission {
        case granted
        case denied
    }
    
    typealias AccountCompletion = (MSALAccount?) -> Void

    func updateCurrentAccount(account: MSALAccount?) {
        self.currentAccount = account
        //self.updateAccountLabel()
        //self.updateSignOutButton(enabled: account != nil)
    }
    
    func loadCurrentAccount(completion: AccountCompletion? = nil) {
        
        guard let applicationContext = self.applicationContext else { return }
        
        let msalParameters = MSALParameters()
        msalParameters.completionBlockQueue = DispatchQueue.main
                
        // Note that this sample showcases an app that signs in a single account at a time
        // If you're building a more complex app that signs in multiple accounts at the same time, you'll need to use a different account retrieval API that specifies account identifier
        // For example, see "accountsFromDeviceForParameters:completionBlock:" - https://azuread.github.io/microsoft-authentication-library-for-objc/Classes/MSALPublicClientApplication.html#/c:objc(cs)MSALPublicClientApplication(im)accountsFromDeviceForParameters:completionBlock:
        applicationContext.getCurrentAccount(with: msalParameters, completionBlock: { (currentAccount, previousAccount, error) in
            
            if let error = error {
                print(error)
                //self.updateLogging(text: "Couldn't query current account with error: \(error)")
                return
            }
            
            if let currentAccount = currentAccount {
                
                //self.updateLogging(text: "Found a signed in account \(String(describing: currentAccount.username)). Updating data for that account...")
                
                self.updateCurrentAccount(account: currentAccount)
                
                if let completion = completion {
                    completion(self.currentAccount)
                }
                
                return
            }
            
            //self.updateLogging(text: "Account signed out. Updating UX")
            self.accessToken = ""
            self.updateCurrentAccount(account: nil)
            
            if let completion = completion {
                completion(nil)
            }
        })
    }
    
    func LoadOneDrive(){
        self.loadCurrentAccount { (account) in
            
            guard let currentAccount = account else {
                
                // We check to see if we have a current logged in account.
                // If we don't, then we need to sign someone in.
                self.acquireTokenInteractively()
                return
            }
            
            self.acquireTokenSilently(currentAccount)
            
        }
    }
    
    func acquireTokenInteractively() {
        
        guard let applicationContext = self.applicationContext else { return }
        guard let webViewParameters = self.webViewParamaters else { return }

        let parameters = MSALInteractiveTokenParameters(scopes: kScopes, webviewParameters: webViewParameters)
        parameters.promptType = .selectAccount
        
        applicationContext.acquireToken(with: parameters) { (result, error) in
            
            if let error = error {
                
                //self.updateLogging(text: "Could not acquire token: \(error)")
                return
            }
            
            guard let result = result else {
                
                //self.updateLogging(text: "Could not acquire token: No result returned")
                return
            }
            
            self.accessToken = result.accessToken
            //self.updateLogging(text: "Access token is \(self.accessToken)")
            self.LoadOneDriveFiles(fileName: "", folderId: ""){(data) in
                
            }
            self.updateCurrentAccount(account: result.account)
            self.getContentWithToken()
        }
    }
    
    func getContentWithToken() {
        
        // Specify the Graph API endpoint
        let graphURI = getGraphEndpoint()
        let url = URL(string: graphURI)
        var request = URLRequest(url: url!)
        
        // Set the Authorization header for the request. We use Bearer tokens, so we specify Bearer + the token we got from the result
        request.setValue("Bearer \(self.accessToken)", forHTTPHeaderField: "Authorization")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                //self.updateLogging(text: "Couldn't get graph result: \(error)")
                return
            }
            
            guard let result = try? JSONSerialization.jsonObject(with: data!, options: []) else {
                
                //self.updateLogging(text: "Couldn't deserialize result JSON")
                return
            }
            
            //self.updateLogging(text: "Result from Graph: \(result))")
            
            }.resume()
    }
    
    func initMSAL() throws {
        
        guard let authorityURL = URL(string: kAuthority) else {
            //self.updateLogging(text: "Unable to create authority URL")
            return
        }
        
        let authority = try MSALAADAuthority(url: authorityURL)
        
        let msalConfiguration = MSALPublicClientApplicationConfig(clientId: kClientID,
                                                                  redirectUri: kRedirectUri,
                                                                  authority: authority)
        self.applicationContext = try MSALPublicClientApplication(configuration: msalConfiguration)
        self.initWebViewParams()
    }
    
    func initWebViewParams() {
        self.webViewParamaters = MSALWebviewParameters(authPresentationViewController: self)
    }
    
    func acquireTokenSilently(_ account : MSALAccount!) {
        
        guard let applicationContext = self.applicationContext else { return }
        
        /**
         
         Acquire a token for an existing account silently
         
         - forScopes:           Permissions you want included in the access token received
         in the result in the completionBlock. Not all scopes are
         guaranteed to be included in the access token returned.
         - account:             An account object that we retrieved from the application object before that the
         authentication flow will be locked down to.
         - completionBlock:     The completion block that will be called when the authentication
         flow completes, or encounters an error.
         */
        
        let parameters = MSALSilentTokenParameters(scopes: kScopes, account: account)
        
        applicationContext.acquireTokenSilent(with: parameters) { (result, error) in
            
            if let error = error {
                
                let nsError = error as NSError
                
                // interactionRequired means we need to ask the user to sign-in. This usually happens
                // when the user's Refresh Token is expired or if the user has changed their password
                // among other possible reasons.
                
                if (nsError.domain == MSALErrorDomain) {
                    
                    if (nsError.code == MSALError.interactionRequired.rawValue) {
                        
                        DispatchQueue.main.async {
                            self.acquireTokenInteractively()
                        }
                        return
                    }
                }
                
                //self.updateLogging(text: "Could not acquire token silently: \(error)")
                return
            }
            
            guard let result = result else {
                
                //self.updateLogging(text: "Could not acquire token: No result returned")
                return
            }
            
            self.accessToken = result.accessToken
            
            self.LoadOneDriveFiles(fileName: "", folderId: ""){(data) in
                
            }
            //self.updateLogging(text: "Refreshed Access token is \(self.accessToken)")
            //self.updateSignOutButton(enabled: true)
            self.getContentWithToken()
        }
    }
    
    func getGraphEndpoint() -> String {
        return kGraphEndpoint.hasSuffix("/") ? (kGraphEndpoint + "v1.0/me/") : (kGraphEndpoint + "/v1.0/me/");
    }
    
    
    func openMapForPlace(lat1 : NSString,lng1 : NSString) {
        
        
        let latitude:CLLocationDegrees =  lat1.doubleValue
        let longitude:CLLocationDegrees =  lng1.doubleValue
        
        let regionDistance:CLLocationDistance = 10000
        let coordinates = CLLocationCoordinate2DMake(latitude, longitude)
        var center : CLLocationCoordinate2D = CLLocationCoordinate2D()
        let ceo: CLGeocoder = CLGeocoder()
                center.latitude = latitude
                center.longitude = longitude

                let loc: CLLocation = CLLocation(latitude:center.latitude, longitude: center.longitude)


                ceo.reverseGeocodeLocation(loc, completionHandler:
                    {(placemarks, error) in
                        if (error != nil)
                        {
                            print("reverse geodcode fail: \(error!.localizedDescription)")
                        }
                        let pm = placemarks! as [CLPlacemark]

                        if pm.count > 0 {
                            let pm = placemarks![0]
                            print(pm.country)
                            print(pm.locality)
                            print(pm.subLocality)
                            print(pm.thoroughfare)
                            print(pm.postalCode)
                            print(pm.subThoroughfare)
                            var addressString : String = ""
                            if pm.subLocality != nil {
                                addressString = addressString + pm.subLocality! + ", "
                            }
                            if pm.thoroughfare != nil {
                                addressString = addressString + pm.thoroughfare! + ", "
                            }
                            if pm.locality != nil {
                                addressString = addressString + pm.locality! + ", "
                            }
                            if pm.country != nil {
                                addressString = addressString + pm.country! + ", "
                            }
                            if pm.postalCode != nil {
                                addressString = addressString + pm.postalCode! + " "
                            }


                            print(addressString)
                            
                            let regionSpan = MKCoordinateRegion(center: coordinates, latitudinalMeters: regionDistance, longitudinalMeters: regionDistance)
                            let options = [
                                MKLaunchOptionsMapCenterKey: NSValue(mkCoordinate: regionSpan.center),
                                MKLaunchOptionsMapSpanKey: NSValue(mkCoordinateSpan: regionSpan.span)
                            ]
                            let placemark = MKPlacemark(coordinate: coordinates, addressDictionary: nil)
                            let mapItem = MKMapItem(placemark: placemark)
                            mapItem.name = addressString
                            mapItem.openInMaps(launchOptions: options)
                      }
                })
        
       
        
    }
    
    func DownloadFiles(FileURL: String){
        let fetchOptions = PHFetchOptions()
        fetchOptions.predicate = NSPredicate(format: "title = %@", "Grapevine")
        let collections = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: fetchOptions)
                    
                    if let album = collections.firstObject as? PHAssetCollection {
                        var abc: String = ""
                        print("Album exists")
                        album1 = album
                                        guard let url = URL(string : FileURL)else{ return }
                                        let urlSession = URLSession(configuration: .default, delegate: self, delegateQueue: OperationQueue())
                                        let downloadTask = urlSession.downloadTask(with: url)
                                        downloadTask.resume()
                       
                        
                        
                        //completion(album: album)
                    } else {
                        print("Album not exists")
                        var placeholder: PHObjectPlaceholder?
                                    
                        PHPhotoLibrary.shared().performChanges({
                            let createAlbumRequest = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: "Grapevine")
                                        placeholder = createAlbumRequest.placeholderForCreatedAssetCollection
                                    }) { success, error in
                                        //var album: PHAssetCollection?
                                        if success {
                                            let collectionFetchResult = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [placeholder?.localIdentifier ?? ""], options: nil)
                                            self.album1 = collectionFetchResult.firstObject as? PHAssetCollection
                                            
                                            guard let url = URL(string : FileURL)else{ return }
                                            let urlSession = URLSession(configuration: .default, delegate: self, delegateQueue: OperationQueue())
                                            let downloadTask = urlSession.downloadTask(with: url)
                                            downloadTask.resume()
                                            
                                            
                                        }
                                        
                                        //completion(album: album)
                                    }

                    }
    }
     func whatsappShareWithImages()
    {
      
        let urlWhats = "whatsapp://app"
        if let urlString = urlWhats.addingPercentEncoding(withAllowedCharacters:CharacterSet.urlQueryAllowed) {
            if let whatsappURL = URL(string: urlString) {
                let tempFile = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Documents/whatsAppTmp.wai")
                if UIApplication.shared.canOpenURL(whatsappURL as URL) {
                    for x in ImagesList{
                        if let imageData = x.jpegData(compressionQuality: 1.0) {
                            
                            do {
                                try imageData.write(to: tempFile, options: .atomic)
                                
                                
                                
                            } catch {
                                print(error)
                            }
                        }
                    }
//                    let activityViewController = UIActivityViewController(activityItems: ImagesList , applicationActivities: nil)
//                        activityViewController.popoverPresentationController?.sourceView = self.view
//
//                        self.present(activityViewController, animated: true, completion: nil)
                    
                    self.documentInteractionController = UIDocumentInteractionController(url: tempFile)
                    self.documentInteractionController.uti = "net.whatsapp.image"
                    self.documentInteractionController.presentOpenInMenu(from: CGRect.zero, in: self.view, animated: true)
//                    if let image = UIImage(named: "whatsappIcon") {
//                        if let imageData = image.jpegData(compressionQuality: 1.0) {
//                            let tempFile = URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Documents/whatsAppTmp.wai")
//                            do {
//                                try imageData.write(to: tempFile, options: .atomic)
//
//                                self.documentInteractionController = UIDocumentInteractionController(url: tempFile)
//                                self.documentInteractionController.uti = "net.whatsapp.image"
//                                self.documentInteractionController.presentOpenInMenu(from: CGRect.zero, in: self.view, animated: true)
//
//                            } catch {
//                                print(error)
//                            }
//                        }
//                    }
                    
                } else {
                    // Cannot open whatsapp
                }
            }
        }
 
    }
    
    
   @objc func OpenFileThroughIntent(){
       var DownloadType: String = preferences.string(forKey: "DownloadType")!
       var IsDownloaded: Int = self.isFileDownloaded
       var DownloadFuncCallCount: Int =  self.DownloadFuncCallCount
       print("Timer Items: \(IsDownloaded)")
       print("DownloadFuncCallCount: \(DownloadFuncCallCount)")
       print("IsDownloaded: \(IsDownloaded)")
       if IsDownloaded != 0 && IsDownloaded == DownloadFuncCallCount && (DownloadType == "downloadfile" || DownloadType == "ShareFileToOtherApp" || DownloadType == "WhatsAppShare" || DownloadType == "GetLeadFiles"){
            timer.invalidate()
            var destinationPath: URL = self.pdfUrl!
            var isTrue: Bool = Extension == "xlsx" || Extension == "xls" || Extension == "doc" || Extension == "docx" || Extension == "ppt" || Extension == "pptx" || Extension == "txt" || Extension == "pdf" || Extension == "mp3" || Extension == "m4a"
            if DownloadType == "ShareFileToOtherApp" || DownloadType == "WhatsAppShare" || DownloadType == "GetLeadFiles"{
                isTrue = true
            }
            if isTrue
            {
                do{
                    let fileData = try Data(contentsOf: destinationPath)
                    if DownloadType == "ShareFileToOtherApp"{
                       
                        let activityViewController = UIActivityViewController(activityItems: ["Grapevine", fileData], applicationActivities: nil)
                        self.present(activityViewController, animated:true, completion:nil)
                    }
                    else if DownloadType == "WhatsAppShare"
                    {
                        let ShareWhat: String = preferences.string(forKey: "ShareWhat")!
                        if ShareWhat == "1"{
                            let activityController = UIActivityViewController(activityItems: ImagesList, applicationActivities: nil)
                                self.present(activityController, animated: true, completion: nil)
                        }
                        else if ShareWhat == "2"{
                            let activityController = UIActivityViewController(activityItems: DocFiles, applicationActivities: nil)
                                self.present(activityController, animated: true, completion: nil)
                        }
                    }
                    else if DownloadType == "GetLeadFiles"{
                        
                       // let photo = SharePhoto(image: image, userGenerated: true)
                        
//                        let content = SharePhotoContent()
//                        for x in ImagesList{
//                            let photo = SharePhoto(image: x, isUserGenerated: true)
//                            content.photos += [photo]
//                        }
//
//
//                                let dialog = self.dialog(withContent: content)
//
//                                // Recommended to validate before trying to display the dialog
//                                do {
//                                    try dialog.validate()
//                                } catch {
//                                   // presentAlert(for: error)
//                                }
//
//                                dialog.show()
                    }
                }
                catch let error{
                    print("Error:\(error.localizedDescription)")
                }
                
            }
            
          
        }
      
    }
//    func dialog(withContent content: SharingContent) -> ShareDialog {
//          return ShareDialog(
//              viewController: self,
//              content: content,
//              delegate: self
//          )
//      }
    
   
    
    func CreateContactFolder(FeedChannelID: String ,LeadThreadID: String ,Associate_ID: String ,ProjectName: String,CreateType: String )
    {
        let contactStore = CNContactStore()
        let group = CNMutableGroup()
        let groupSave = CNSaveRequest()
        var PName: String = ProjectName
        if(PName == ""){
            PName = "Grapevine-CRM";
        }
        do {
        let groups = try contactStore.groups(matching: nil)
            let filteredGroups = groups.filter { $0.name == PName }
            var workGroup = try filteredGroups.first
            
            if(filteredGroups.count>0){
                  workGroup = filteredGroups.first
            }
            else{
                group.name = PName
                groupSave.add(group, toContainerWithIdentifier: nil)
                do {
                try contactStore.execute(groupSave)
                    workGroup = group
                print("New Identifer saved: \(group.identifier)")
                } catch let error{
                print(error)
                print()
                }
            }
            
            var predicate: NSPredicate? = nil
            preferences.set(workGroup?.identifier, forKey: "Group_Contact_GroupID")
            if let object = [
                workGroup?.identifier
            ] as? [String] {
                predicate = CNGroup.predicateForGroups(withIdentifiers: object)
            }
            let foundGroups = try? contactStore.groups(matching: predicate)

            let group = foundGroups?.first! as? CNGroup
            print("FOUND GROUP: \(group?.name) & \(group?.identifier)")
            
            if FeedChannelID != nil && FeedChannelID != "" && FeedChannelID != "0"{
                WebRequest.Get_User_DetailOverFeedChannelID(FeedChannelID: FeedChannelID,preferences: preferences)
            }
            preferences.set(CreateType, forKey: "ContactCreateType")
            preferences.set(LeadThreadID, forKey: "LeadThreadID")
            timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.CreateGroupContact), userInfo: nil, repeats: true)
        }
        catch{
        }
    }
    
    @objc func CreateGroupContact(LeadThreadID: String){
        let Group_Contact_IsAdded = preferences.string(forKey: "Group_Contact_IsAdded")
        if Group_Contact_IsAdded != nil && Group_Contact_IsAdded != "" && Group_Contact_IsAdded == "Yes"{
            preferences.set("", forKey: "Group_Contact_IsAdded")
            timer.invalidate()
            
            let Group_Contact_Name: String = preferences.string(forKey: "Group_Contact_Name") ?? ""
            let Group_Contact_Mobile: String = preferences.string( forKey: "Group_Contact_Mobile") ?? ""
            let Group_Contact_Email: String = preferences.string( forKey: "Group_Contact_Email") ?? ""
            
            let VcardString = "BEGIN:VCARD \n" +
            "VERSION:2.1 \n" +
            "FN:\(Group_Contact_Name) \n" +
            "N:;\(Group_Contact_Name) \n" +
            "TITLE:Admin \n" +
            "TEL;CELL:\(Group_Contact_Mobile) \n" +
            "TEL;WORK;VOICE: \n" +
            "EMAIL;WORK;INTERNET:\(Group_Contact_Email) \n" +
            //"URL:www.facebook.com \n" +
            "ADR;WORK:;; \n" +
            "ORG: \n" +
            "END:VCARD"
            
            let store = CNContactStore()
                    let contact = CNMutableContact()

                    // Name
            contact.givenName = Group_Contact_Name

                    // Phone
                    contact.phoneNumbers.append(CNLabeledValue(
                        label: "mobile", value: CNPhoneNumber(stringValue: Group_Contact_Mobile )))
                    
            contact.emailAddresses.append(CNLabeledValue(
                label: "email", value: Group_Contact_Email as NSString))
                    // Save
            let Group_Contact_GroupID: String = preferences.string(forKey: "Group_Contact_GroupID") ?? ""
            var predicate: NSPredicate? = nil
            let contactStore = CNContactStore()
            if let object = [
                Group_Contact_GroupID
            ] as? [String] {
                predicate = CNGroup.predicateForGroups(withIdentifiers: object)
            }
            let foundGroups = try? contactStore.groups(matching: predicate)

            //let group = foundGroups?.first
            let group = foundGroups?.first! as? CNGroup
            let request2 = CNSaveRequest()
            
            request2.addMember(contact, to: group!.copy() as! CNGroup)
              request2.add(contact, toContainerWithIdentifier: nil)
               
              do{
              try store.execute(request2)
              } catch let error{
              print(error)
              }
            
            let CreateType: String = preferences.string(forKey: "ContactCreateType") ?? ""
            if CreateType == "" {
                let MyMobile: String = preferences.string(forKey: "LoginUserMobileNo") ?? ""
                if MyMobile == nil || MyMobile == ""{
                    let ApplicantID: String = preferences.string(forKey: "ApplicantID") ?? ""
                    preferences.set(Group_Contact_Mobile, forKey: "LeadMobileNo")
                    WebRequest.GetloginDetailsOverContactID(ContactID: ApplicantID, preferences: preferences)
                    timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.GetLoginUserMobileNo), userInfo: nil, repeats: true)
                }
                else{
                    WebRequest.crm_feed_Get_leadthread_from_mobile(AssociateMobileNo: MyMobile, LeadMobileNo: Group_Contact_Mobile, preferences: preferences)
                    timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.LeadActivityOnCall), userInfo: nil, repeats: true)
                }
                
            }
            

        }
    }
   @objc func LeadActivityOnCall(){
       let LeadThreadID1: String = preferences.string(forKey: "LeadThreadID1") ?? ""
       if LeadThreadID1 != nil && LeadThreadID1 != ""{
           timer.invalidate()
           preferences.set("",forKey: "LeadThreadID1")
           var ApplicantID: String = preferences.string(forKey: "ApplicantID") ?? ""
           //ApplicantID = "APL-104786"
           WebRequest.Crm_Add_Activity(LeadThreadID: LeadThreadID1, OldActivityThreadID: "", ActivitySubTypeID: "AST-2", ActivityChannelID: "CHN-1", ActivityDescription: "Outgoing Call", schedule_date: "", Schedule_Enddate: "", AssociateID: ApplicantID, ActivityReport: "", OldActivityReport: "", Enddatetime: "", ActivityTagtypedata: "", ActivityLocationTypeID: ""){ (data) in
               
               let LeadThreadID: String = self.preferences.string(forKey: "LeadThreadID") ?? ""
               
               WebRequest.Crm_Add_Activity(LeadThreadID: LeadThreadID, OldActivityThreadID: data, ActivitySubTypeID: "", ActivityChannelID: "CHN-1", ActivityDescription:"Outgoing Call", schedule_date: "", Schedule_Enddate: "", AssociateID: ApplicantID, ActivityReport: "", OldActivityReport: "", Enddatetime: "", ActivityTagtypedata: "", ActivityLocationTypeID: ""){ (data1) in
                   
               }
           }
       }
        
    }
    
    @objc func GetLoginUserMobileNo(){
        let MyMobile: String = preferences.string(forKey: "LoginUserMobileNo") ?? ""
        if MyMobile != nil || MyMobile != ""{
            timer.invalidate()
            let LeadMobileNo: String = preferences.string(forKey: "LoginUserMobileNo") ?? ""
            WebRequest.crm_feed_Get_leadthread_from_mobile(AssociateMobileNo: MyMobile, LeadMobileNo: LeadMobileNo, preferences: preferences)
        }
    }
   
  
    
    @objc func OpenCreateContact(){
        let vcard=preferences.string(forKey: "VcardString")
        if vcard != nil && vcard != ""
        {
            timer.invalidate()
            self.preferences.set("", forKey: "VcardString")
            let documentsPath =    NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)[0]
               //vcfFile = new File(vdfdirectory, "android_"+ Calendar.getInstance().getTimeInMillis() + ".vcf");
            let time = Int64(NSDate().timeIntervalSince1970 * 1000)
               let fileUrl = URL.init(fileURLWithPath: documentsPath.appending("/"+String(time)+".vcf"))
               let data: NSData?
               do{
                   if let data1 = vcard?.data(using: .utf8) {
                       let contacts =  try! CNContactVCardSerialization.contacts(with: data1)
                       
                       data = try!  CNContactVCardSerialization.data(with: contacts) as NSData
                           
                               do{
                                   try data?.write(to: fileUrl, options: .atomic)
                                   //let store = CNContactStore()
                                   let mutableContact = contacts.first?.mutableCopy()as! CNMutableContact
                                   
                                   let contactVC = CNContactViewController(forUnknownContact: mutableContact)
                                   contactVC.contactStore = CNContactStore()
                                   contactVC.delegate = self
                                   contactVC.allowsActions = false
                                   let navigationController = UINavigationController(rootViewController: contactVC) //For presenting the vc you have to make it navigation controller otherwise it will not work, if you already have navigatiation controllerjust push it you dont have to make it a navigation controller
                                   self.present(navigationController, animated: true, completion: nil)
                                   
            //                                                 let saveRequest = CNSaveRequest()
            //                                                 saveRequest.add(mutableContact, toContainerWithIdentifier:nil)
            //                                                 try store.execute(saveRequest)
            //                                                             print("saved")

                                   print(fileUrl.absoluteString)
                               }
                               catch{
                                   print("Failed to write")
                               }
                           
                           
                       
                           //let contact = contacts.first
                       
                       
                   }
                  
               }
        }
       
        
    }
    // For Multiple selection of Contacts
    func contactPicker(_ picker: CNContactPickerViewController, didSelect contacts: [CNContact]) {
        print("\n\n \(contacts)")
        //let contactStore = CNContactStore()
        
        let ContactType = preferences.string(forKey: "ContactType")
        //("GetAllContacts", forKey: "ContactType")
        let ApplicantID: String = preferences.string(forKey: "ApplicantID") ?? ""
        if ContactType == "GetAllContacts"{
            for x in contacts{
                var EmailID: String=""
                if let emailValue : CNLabeledValue = x.emailAddresses.first
                   {
                       EmailID = emailValue.value as String
                   }
                var Mobile: String=""
                if let MobileValue : CNLabeledValue = x.phoneNumbers.first
                   {
                    if let fulMobNumVar  = MobileValue.value as? CNPhoneNumber {
                           if let MccNamVar = fulMobNumVar.value(forKey: "digits") as? String
                            {
                               Mobile = MccNamVar
                            }
                        }
                    
                   }
               
                let UserName: String=x.givenName+" "+x.familyName
                
                WebRequest.SendInvitation(Mobile: Mobile, ApplicantID: ApplicantID, Email: EmailID, UserName: UserName)
            }
        }
        else if ContactType == "getContacts"{
           
            if(contacts.count>0){
                let FriendFeedChannelID: String = preferences.string(forKey: "FriendFeedChannelID") ?? ""
                let ContactID: String = preferences.string(forKey: "ApplicantID") ?? ""
                Sharecontacts=contacts
                WebRequest.crm_Insert_Feed_Post(FeedChannelID: FriendFeedChannelID, WorkTeamID: "0", FeedObjectTypeID: "3", FeedByID: "1", FeedVisibilityID: "4", ApplicationFeedEventType_ID: "1", FormatText: "", Target_ID: "1", BOTID: "0", FeedByContactid: ContactID, MemberContactID: "", Type: "", VisibilityExceptFriendList: "", VisibilitySpecificFriendList: "", CustomFriendListID: "", IsMessageFeed: "1", IsPosted: "1", ActivityID: "0", ListingID: "0", FeedID: "0",preferences: preferences){ (data) in
                 var FeedID = data
                    self.preferences.set("0", forKey: "ContactFeedID")
                    let FriendFeedChannelID: String = self.preferences.string(forKey: "FriendFeedChannelID") ?? ""
                    let UserFeedChannelID: String = self.preferences.string(forKey: "UserFeedChannelID") ?? ""
                    let PubnubChannel: String = self.preferences.string(forKey: "PubnubChannel") ?? ""
                    
                    
                    let ContactID: String = self.preferences.string(forKey: "ApplicantID") ?? ""
                    for contact in self.Sharecontacts{
                        do{
                            var data = Data()
                            try data = CNContactVCardSerialization.data(with: [contact])
                            let fileManager = FileManager.default
                            do {
                                let documentDirectory = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor:nil, create:false)
                                let fileURL = documentDirectory.appendingPathComponent("someName").appendingPathExtension("vcf")
                                try
                                data.write(to: fileURL)
                                var EmailID: String=""
                                if let emailValue : CNLabeledValue = contact.emailAddresses.first
                                   {
                                       EmailID = emailValue.value as String
                                   }
                                var Mobile: String=""
                                if let MobileValue : CNLabeledValue = contact.phoneNumbers.first
                                   {
                                    if let fulMobNumVar  = MobileValue.value as? CNPhoneNumber {
                                           if let MccNamVar = fulMobNumVar.value(forKey: "digits") as? String
                                            {
                                               Mobile = MccNamVar
                                            }
                                        }
                                    
                                   }

                               // var Vcard: String = data.base64EncodedString().description
                                let UserName: String=contact.givenName+" "+contact.familyName
                                let FamilyName = contact.familyName
                                let givenName = contact.givenName
                                let address = contact.postalAddresses
                                let organizationName = contact.organizationName
                                let VcardString = "BEGIN:VCARD \n" +
                                "VERSION:2.1 \n" +
                                "FN:\(UserName) \n" +
                                "N:\(FamilyName);\(givenName) \n" +
                                "TITLE:Admin \n" +
                                "TEL;CELL:\(Mobile) \n" +
                                "TEL;WORK;VOICE:\(Mobile) \n" +
                                "EMAIL;WORK;INTERNET:\(EmailID) \n" +
                                //"URL:www.facebook.com \n" +
                                "ADR;WORK:;;\(address) \n" +
                                "ORG:\(organizationName) \n" +
                                "END:VCARD"
                                WebRequest.InsertContactDetails(FriendFeedChannelID: FriendFeedChannelID, UserFeedChannelIID: UserFeedChannelID, PubnubChannel: PubnubChannel, ContactNo: Mobile, ContactName: UserName, ContactEmail: EmailID, VcardString: VcardString, Contactid: ContactID, FeedID: FeedID)
                            } catch {
                                print(error)
                            }
                        }catch{
                            print("Some Error")
                        }
                    }
                    
                }
            }
            //timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.loop), userInfo: nil, repeats: true)
            
    //                            let request = CNContactFetchRequest(keysToFetch: [CNContactIdentifierKey as NSString, CNContactFormatter.descriptorForRequiredKeys(for: .fullName)])
    //                            do {
    //                                try contactStore.enumerateContacts(with: request) { contact, stop in
    //                                    contacts1.append(contact)
    //                                }
    //                            } catch {
    //                                print(error)
    //                            }
                                
            
        }
      
    }
    @objc func loop() {
        let FeedID: String = self.preferences.string(forKey: "ContactFeedID") ?? "0"
        if FeedID != nil && FeedID != "0" {
            // your code here
            timer.invalidate()
            self.preferences.set("0", forKey: "ContactFeedID")
            let FriendFeedChannelID: String = preferences.string(forKey: "FriendFeedChannelID") ?? ""
            let UserFeedChannelID: String = preferences.string(forKey: "UserFeedChannelID") ?? ""
            let PubnubChannel: String = preferences.string(forKey: "PubnubChannel") ?? ""
            
            
            let ContactID: String = preferences.string(forKey: "ApplicantID") ?? ""
            for contact in Sharecontacts{
                do{
                    var data = Data()
                    try data = CNContactVCardSerialization.data(with: [contact])
                    let fileManager = FileManager.default
                    do {
                        let documentDirectory = try fileManager.url(for: .documentDirectory, in: .userDomainMask, appropriateFor:nil, create:false)
                        let fileURL = documentDirectory.appendingPathComponent("someName").appendingPathExtension("vcf")
                        try
                        data.write(to: fileURL)
                        var EmailID: String=""
                        if let emailValue : CNLabeledValue = contact.emailAddresses.first
                           {
                               EmailID = emailValue.value as String
                           }
                        var Mobile: String=""
                        if let MobileValue : CNLabeledValue = contact.phoneNumbers.first
                           {
                            if let fulMobNumVar  = MobileValue.value as? CNPhoneNumber {
                                   if let MccNamVar = fulMobNumVar.value(forKey: "digits") as? String
                                    {
                                       Mobile = MccNamVar
                                    }
                                }
                            
                           }

                       // var Vcard: String = data.base64EncodedString().description
                        let UserName: String=contact.givenName+" "+contact.familyName
                        let FamilyName = contact.familyName
                        let givenName = contact.givenName
                        let address = contact.postalAddresses
                        let organizationName = contact.organizationName
                        let VcardString = "BEGIN:VCARD \n" +
                        "VERSION:2.1 \n" +
                        "FN:\(UserName) \n" +
                        "N:\(FamilyName);\(givenName) \n" +
                        "TITLE:Admin \n" +
                        "TEL;CELL:\(Mobile) \n" +
                        "TEL;WORK;VOICE:\(Mobile) \n" +
                        "EMAIL;WORK;INTERNET:\(EmailID) \n" +
                        //"URL:www.facebook.com \n" +
                        "ADR;WORK:;;\(address) \n" +
                        "ORG:\(organizationName) \n" +
                        "END:VCARD"
                        WebRequest.InsertContactDetails(FriendFeedChannelID: FriendFeedChannelID, UserFeedChannelIID: UserFeedChannelID, PubnubChannel: PubnubChannel, ContactNo: Mobile, ContactName: UserName, ContactEmail: EmailID, VcardString: VcardString, Contactid: ContactID, FeedID: FeedID)
                    } catch {
                        print(error)
                    }
                }catch{
                    print("Some Error")
                }
            }
        }
    }
    //for Single Selection of Contact
//    func contactPicker(_ picker:CNContactPickerViewController,didSelect contact: CNContact)
//    {
//        let name = contact.givenName + " " + contact.familyName
//        print("\n\n \(name)")
//    }
   
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    
    func GetContactsListArray() -> [PhoneContact]{
        phoneContact.removeAll()
        var allContacts = [PhoneContact]()
        for contact in PhoneContact.getContacts(filter:filter) {
            
            for ContctNumVar: CNLabeledValue in contact.phoneNumbers {
                if let fulMobNumVar  = ContctNumVar.value as? CNPhoneNumber {
                    //let countryCode = fulMobNumVar.value(forKey: "countryCode") get country code
                       if let MccNamVar = fulMobNumVar.value(forKey: "digits") as? String {
                           // arrPhoneNumbers.append(MccNamVar)
                           var EmailID: String=""
                           if let emailValue : CNLabeledValue = contact.emailAddresses.first
                              {
                                  EmailID = emailValue.value as String
                              }
                       
                        
                           phoneContact.append(PhoneContact(givenName: contact.givenName, middleName: contact.middleName, familyName: contact.familyName, number: MccNamVar, numberLabel: "",Email: EmailID, isMarked: false))
                           
                           var filterdArray = [PhoneContact]()
                           if self.filter == .mail {
                                          filterdArray = phoneContact.filter({ $0.givenName.count > 0 }) // getting all email
                                      } else if self.filter == .message {
                                          filterdArray = phoneContact.filter({ $0.number.count > 0 })
                                      } else {
                                          filterdArray = phoneContact
                                      }
                           allContacts.append(contentsOf: filterdArray)
                    }
                }
            }
            
          
        }
        allContacts=removeDuplicateElements(post: phoneContact)
        return allContacts
    }
    func removeDuplicateElements(post: [PhoneContact]) -> [PhoneContact] {
        var uniquePosts = [PhoneContact]()
        for post in phoneContact {
            if !uniquePosts.contains(where: {$0.givenName == post.givenName }) {
                uniquePosts.append(post)
            }
        }
        return uniquePosts
    }
    func getQueryStringParameter(url: String, param: String) -> String? {
        guard let url = URLComponents(string: url) else { return nil }
        return url.queryItems?.first(where: { $0.name == param })?.value
    }
    
    
    
    func setBackground(){
        
        view.addSubview(HomePage)
        HomePage.translatesAutoresizingMaskIntoConstraints = false;
        HomePage.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        HomePage.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        HomePage.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        HomePage.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        
        HomePage.navigationDelegate = self
        HomePage.scrollView.bounces = false
        view.sendSubviewToBack(HomePage)
    }
    

    
   
    
//    extension HomePageViewController: UIImagePickerController,UINavigationController{
//        func imagePickerController(_ picker: UIImagePickerController, didFinishPickiMediaWithInfo info: [UIImagePickerController.InfoKey : Any]?)
//        {
//            print("\(info)")
//            picker.dismiss(animated: true, completion: nil)
//        }
//        func imagePickerControllerDidCancel(_ picker:UIImagePickerController){
//            picker.dismiss(animated: true, completion: nil)
//        }
//    }
}

//extension HomePageViewController: SharingDelegate {
//
//    func sharer(_ sharer: Sharing, didCompleteWithResults results: [String : Any]) {
//        print(results)
//    }
//
//    func sharer(_ sharer: Sharing, didFailWithError error: Error) {
//        //presentAlert(for: error)
//        print(error.localizedDescription)
//    }
//
//    func sharerDidCancel(_ sharer: Sharing) {
//        //presentAlert(title: "Cancelled", message: "Sharing cancelled")
//    }
//}
@available(iOS 13.0, *)
extension HomePageViewController: URLSessionDownloadDelegate{
    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask, didFinishDownloadingTo location: URL) {
        print("File Downloaded Path: ",location)
        
        guard let url =  downloadTask.originalRequest?.url else {
            return
        }
        
        let docPath = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
        let path = url.lastPathComponent
        let destinationPath = docPath.appendingPathComponent(url.lastPathComponent)
        self.Extension = url.pathExtension
        
        
        
        try? FileManager.default.removeItem(at: destinationPath)
        do {
            try FileManager.default.copyItem(at: location, to: destinationPath)
            self.pdfUrl = destinationPath;
            self.isFileDownloaded = self.isFileDownloaded + 1
            print("downloaded items: \(self.isFileDownloaded)")
            var DownloadType: String = preferences.string(forKey: "DownloadType")!
            if (DownloadType != "ShareFileToOtherApp"){
                if Extension == "jpg" || Extension == "png" || Extension == "gif" || Extension == "jpeg"{
                   
                    let imageData = try Data(contentsOf: destinationPath)
                    //guard let video = UIVideo()
                    guard let image = UIImage(data: imageData) else { return  }
                    if(image != nil)
                    {
                        ImagesList += [image]
                    }
                    
                    print("images items: \(ImagesList.count)")
                    PHPhotoLibrary.shared().performChanges({
                       
                        
                        let assetRequest = PHAssetChangeRequest.creationRequestForAsset(from: image)
                                   let placeholder = assetRequest.placeholderForCreatedAsset
                                   guard let _placeholder = placeholder else {
                                       //completion?(success: false, error: nil);
                                       return;
                                       
                                   }
                                   
                        let albumChangeRequest = PHAssetCollectionChangeRequest(for: self.album1)
                        albumChangeRequest?.addAssets([_placeholder] as NSFastEnumeration)
                               }) { success, error in
                                  // completion?(success: success, error: error)
                               }
                }
                else if Extension == "mp4" || Extension == "mkv" || Extension == "gif" || Extension == "3gp" || Extension == "wmv" || Extension == "webm" || Extension == "m4v"{
                    
                    PHPhotoLibrary.shared().performChanges({
                        let assetRequest = PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: URL(fileURLWithPath: destinationPath.path))
                        let placeholder = assetRequest?.placeholderForCreatedAsset
                        guard let _placeholder = placeholder else {
                            //completion?(success: false, error: nil);
                            return;
                            
                        }
                        let albumChangeRequest = PHAssetCollectionChangeRequest(for: self.album1)
                        albumChangeRequest?.addAssets([_placeholder] as NSFastEnumeration)
                                }) { completed, error in
                                    if completed {
                                        print("Video is saved!")
                                    }
                                }
                            }
                else if  Extension == "xlsx" || Extension == "xls" || Extension == "doc" || Extension == "docx" || Extension == "ppt" || Extension == "pptx" || Extension == "txt" || Extension == "pdf" || Extension == "mp3" || Extension == "m4a"{
                    let imageData = try Data(contentsOf: destinationPath)
                    DocFiles += [imageData]
                }
            }
            
            
            
        }
        catch let Error{
            print("Copy Error: \(Error.localizedDescription)")
        }
    }
    
    
}


@available(iOS 13.0, *)
extension HomePageViewController:  UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [String : Any]) {
        let image = info[UIImagePickerController.InfoKey.originalImage.rawValue] as! UIImage
        let model = CellModel(image: image)
        self.cellItems.append(model)
        self.imgCollectionView.reloadData()
        picker.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
}

@available(iOS 13.0, *)
extension HomePageViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.cellItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ImageCollectionCell", for: indexPath) as! ImageCollectionCell
        cell.item = self.cellItems[indexPath.row]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let dimension = (self.view.frame.size.width - 40)/3
        return CGSize(width: dimension, height: dimension)
    }

}
