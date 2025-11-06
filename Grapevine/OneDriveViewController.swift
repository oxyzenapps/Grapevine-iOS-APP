//
//  DropboxViewController.swift
//  Grapevine
//
//  Created by Udai Goyal on 06/07/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//
//
//  ViewController.swift
//  test
//
//  Created by Dzmitry Antonenka on 24/04/21.
//

import UIKit
import SwiftListTreeDataSource
import SwiftyDropbox
import Foundation
//var animationDuration1: TimeInterval { isOS13Available ? 0.3 : 0.05 }

@available(iOS 13.0, *)
@available(iOSApplicationExtension 13.0, *)
class OneDriveViewController: UITableViewController {
    //lazy var items: [OutlineItem] = [DataManager.shared.mockData.items]
    lazy var items: [OutlineItem] = []
    let  preferences = UserDefaults.standard
    typealias TreeItemType = ListTreeDataSource<OutlineItem>.TreeItemType
    var fName: String = ""
    var ParentPath: String = ""
    var accessToken = String()
    let baseURL = "https://graph.microsoft.com/v1.0/me"
    lazy var listTreeDataSource: ListTreeDataSource<OutlineItem> = {
        var dataSource = ListTreeDataSource<OutlineItem>()
        addItems(items, to: dataSource)
        return dataSource
    }()
    
//    func addItem(){
//        var dataSource = ListTreeDataSource<OutlineItem>()
//        addItems(items, to: dataSource)
//        listTreeDataSource = dataSource
//
//    }
    
    @available(iOSApplicationExtension 13.0, *)
    private(set) lazy var diffableDataSource: UITableViewDiffableDataSource<Section, TreeItemType> = {
        return self.createDiffableDataSource()
    }()
    
    enum Section {
        case main
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //let nav = self.navigationController?.navigationBar
        navigationItem.title = ParentPath
        setupTableView()
        setupDataSource()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        reloadUI()
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listTreeDataSource.items.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! Cell
        
        let item = listTreeDataSource.items[indexPath.row]
        
        let left = 51 + 50 * item.level
        cell.lbl?.text = item.value.title
        cell.lblLeadingConstraint.constant = CGFloat(left)
//        cell.disclosureImageView.isHidden = item.subitems.isEmpty
        cell.disclosureImageView.isHidden = true
        if(item.value.fileType == "Folder"){
            cell.disclosureImageView.isHidden = false
            
        }
        else{
            var file_extn = URL(fileURLWithPath: item.value.title).pathExtension
            print("File Extension" + file_extn)
            var icon_name = "otherfile.jpeg"
            if file_extn == "jpg" || file_extn == "jpeg" || file_extn == "png" || file_extn == "gif" {
                icon_name = "photos.png"
            // File is a video
            } else if file_extn == "mp4" {
                icon_name = "video.png"
            }
            else if file_extn == "pdf" {
                icon_name = "pdf.png"
            }
        else if file_extn == "mp3" || file_extn == "ogg" {
            icon_name = "audio.gif"
            
        }
        else if file_extn == "pptx" {
            icon_name = "pptxiconx.png"
            
        }
            else if file_extn == "txt" {
                icon_name = "txt.png"
                
            }
        else if file_extn == "xlsx"{
            icon_name = "xlsxiconx.png"
            
        }
        else if file_extn == "docx" {
            icon_name = "docxiconx.png"
            
        }
            else if file_extn == "zip" {
                icon_name = "docxiconx.png"
                
            }
            print(icon_name)
            cell.fileIcon.image = UIImage(named: icon_name)
        }
        
        
        let transform = CGAffineTransform.init(rotationAngle: item.isExpanded ? CGFloat.pi/2.0 : 0)
        cell.disclosureImageView.transform = transform
                
        return cell
    }
    
    func LoadOneDriveFiles(fileName:String, folderId:String, completion: (String) -> Void){
        let OneDriveView = OneDriveViewController()
            var BearerToken = "Bearer \(accessToken)"
            //let request = NSMutableURLRequest(url: NSURL(string: "\(baseURL)/me/drive/special/approot:/\(fileName):/content")! as URL)
        //let request = NSMutableURLRequest(url: NSURL(string: "https://graph.microsoft.com/v1.0/me/drive/root/delta")! as URL)
        let request = NSMutableURLRequest(url: NSURL(string: "\(baseURL)/drive/items/\(folderId)/children")! as URL)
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
                                    OneDriveView.items += [OutlineItem(title: FolderName as String,subitems: [],fileType: fileType,fileId:fileId, FileSize: size)]
                                }
                                
                            }
                            
                        }
                    }
                }
                DispatchQueue.main.async {
                    OneDriveView.accessToken = self.accessToken
                           self.present(OneDriveView,animated: true)
                       }
            } // <- Swift Dictionary
            
            print(result)

            }.resume()

        
    }
    
   
    
    func GetFileSharedLink(folderName: String,FileID: String,FileSize: Int, completion: @escaping (String) -> Void ){
        //let client = DropboxClientsManager.authorizedClient!
       
        var BearerToken = "Bearer \(accessToken)"
        var url: String = "\(baseURL)/drive/items/\(FileID)/createLink"
        var reqUrl: URL = NSURL(string: url)! as URL
        print(BearerToken)
        print(url)
    let request = NSMutableURLRequest(url: reqUrl)
        request.httpMethod = "POST"
    //request.setValue("application/json", forHTTPHeaderField: "Content-type")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let requestDictionary: [String: Any] = ["type": "view"]
        do {
            // convert parameters to Data and assign dictionary to httpBody of request
            request.httpBody = try JSONSerialization.data(withJSONObject: requestDictionary, options: .prettyPrinted)
          } catch let error {
            print(error.localizedDescription)
            return
          }
        request.setValue(BearerToken, forHTTPHeaderField: "Authorization")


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
        print(result)
        if let json = result as? [String:Any]{
            for item in json{
                let val = item.key
                if val == "link"{
                    let items = item.value
                   if let x = items as? [String:Any]
                    {
                        for y in x {
                            
                                    var keyname = y.key
                                    var keyval = y.value
                                    if keyname == "webUrl"{
                                        print("File Link: \(keyval)")
                                        completion(keyval as! String)
                                    }
                                }
                    }
                   
                        
                    }
                
            }
        }
    }.resume()
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = listTreeDataSource.items[indexPath.row]
        var it: [OutlineItem] = items
        var Foldername = item.value.title
        //let client = DropboxClientsManager.authorizedClient!
        var fileType = item.value.fileType
        var FolderID = item.value.fileId
        var FileSize = item.value.FileSize
        if(fileType == "Folder"){
            LoadOneDriveFiles(fileName: Foldername, folderId: FolderID){(data1) in
            }
            
        }
        else{
            GetFileSharedLink(folderName: ParentPath+"/"+Foldername,FileID:FolderID,FileSize: FileSize){(data) in
                var FileUrl = data
                let ActivityID = self.preferences.string(forKey: "ActivityID")
                let FriendFeedChannelID = self.preferences.string(forKey: "FeedChannelIDToShare")
                            let FeedByContactid=self.preferences.string(forKey: "ApplicantID")
                
                self.CreateApplicationFilePostDropbox(FileLink: FileUrl, FileSize: String(FileSize), CloudApplicationID: "8",SourceFileName: Foldername)

            }

        }
        

        
       
        
    }
    
    func CreateApplicationFilePostDropbox(FileLink: String,FileSize: String,CloudApplicationID: String,SourceFileName: String){
        
        let ActivityID = self.preferences.string(forKey: "ActivityID")
        let FriendFeedChannelID = self.preferences.string(forKey: "FeedChannelIDToShare")
                    let FeedByContactid=self.preferences.string(forKey: "ApplicantID")
                    
        WebRequest.crm_Insert_Feed_Post(FeedChannelID: FriendFeedChannelID!, WorkTeamID: "0", FeedObjectTypeID: "10", FeedByID: "1", FeedVisibilityID: "3", ApplicationFeedEventType_ID: "1", FormatText: "", Target_ID: "1", BOTID: "0", FeedByContactid: FeedByContactid!, MemberContactID: "", Type: "Feelings", VisibilityExceptFriendList: "", VisibilitySpecificFriendList: "", CustomFriendListID: "", IsMessageFeed: "0", IsPosted: "1", ActivityID: ActivityID!, ListingID: "0", FeedID: "0",preferences: self.preferences){ (data) in
            //let FileLink: String = "https://drive.google.com/file/d/"+ident!+"/view?usp=drivesdk"
           
            WebRequest.crm_insert_feed_objects(WebsiteID: "9", FeedID: data, FeedObjectFilePath: FileLink, FeedChannelID: FriendFeedChannelID!, FileSize:FileSize, ObjectSourceID: "4", ObjectID: "0", PlayDuration: "0.0", FeedObjectAccessTypeID: "2", CloudApplicationID: CloudApplicationID, VideoImagePath: "", Folder: "", FeedObjectTypeID: "10",SourceFileName:SourceFileName){(data1) in
                DispatchQueue.main.async {
                    //
                    let alert = UIAlertController(title: "Alert", message: "File has been shared.", preferredStyle: UIAlertController.Style.alert)
                    alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: { (action: UIAlertAction!) in
                        self.dismiss(animated: false)
                        }))
                    self.present(alert, animated: true, completion: nil)
                
                }
            }
                        
                    }
    }
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    override func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
}

@available(iOS 13.0, *)
@available(iOSApplicationExtension 13.0, *)
extension OneDriveViewController {
    func setupTableView() {
        tableView.register(UINib(nibName: "Cell", bundle: nil), forCellReuseIdentifier: "Cell")
        tableView.register(DetailTextCell.self, forCellReuseIdentifier: "TitleDetailCell")
    }
    func setupDataSource() {
        if isOS13Available {
            if #available(iOS 14.0, *) {
                self.tableView.dataSource = self.diffableDataSource
            } else {
                // Fallback on earlier versions
            }
        } else {
            self.tableView.dataSource = self
        }
    }
    func reloadUI(animating: Bool = true) {
        if isOS13Available {
            if #available(iOS 14.0, *) {
                var diffableSnaphot = NSDiffableDataSourceSnapshot<Section, TreeItemType>()
                diffableSnaphot.appendSections([.main])
                diffableSnaphot.appendItems(listTreeDataSource.items, toSection: .main)
                self.diffableDataSource.apply(diffableSnaphot, animatingDifferences: animating)
            } else {
                // Fallback on earlier versions
            }
         
            
        } else {
            self.tableView.reloadData()
        }
    }
}

// MARK: - Actions


@available(iOS 13, *)
fileprivate extension OneDriveViewController {
    func createDiffableDataSource() -> UITableViewDiffableDataSource<Section, TreeItemType> {
        let dataSource = UITableViewDiffableDataSource<Section, TreeItemType>(
            tableView: tableView,
            cellProvider: { tableView, indexPath, _ in
                return self.tableView(self.tableView, cellForRowAt: indexPath)
            }
        )
        return dataSource
    }
}
