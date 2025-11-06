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
var isOS13Available: Bool {
    if #available(iOS 14.0, *) {
        return true
    }
    return false
}
var animationDuration: TimeInterval { isOS13Available ? 0.3 : 0.05 }

@available(iOS 13.0, *)
class DropboxViewController: UITableViewController {
    //lazy var items: [OutlineItem] = [DataManager.shared.mockData.items]
    lazy var items: [OutlineItem] = []
    let  preferences = UserDefaults.standard
    typealias TreeItemType = ListTreeDataSource<OutlineItem>.TreeItemType
    var fName: String = ""
    var ParentPath: String = ""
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
    
    @available(iOSApplicationExtension 14.0, *)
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
    
    func LoadDropBox(folderName: String, completion: @escaping (DropboxViewController) -> Void ){
        var outLineItem: [OutlineItem] = []
        let client = DropboxClientsManager.authorizedClient!
        let DropboxView = DropboxViewController()
        var FolderName = ""
        if (ParentPath == ""){
            FolderName = "/"+folderName
            
        }
        else{
            FolderName = "/"+ParentPath+"/"+folderName
        }
        client.files.listFolder(path: FolderName).response(queue: DispatchQueue(label: "MyCustomSerialQueue")) { response, error in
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
                            fileType = "File"            // Only Make Reference To Valid File Types
                    }
                    outLineItem += [OutlineItem(title: entryName as String,subitems: [],fileType: fileType,fileId:fileId ,  FileSize:0)]
                    DropboxView.items += [OutlineItem(title: entryName as String,subitems: [],fileType: fileType,fileId:fileId,FileSize: 0)]
                    DropboxView.ParentPath = FolderName
                   
                }
                completion(DropboxView)
                
               
            }
        }
    }
    
    func GetFileSharedLink(folderName: String, completion: @escaping (Sharing.SharedLinkMetadata) -> Void ){
        let client = DropboxClientsManager.authorizedClient!
        
        client.sharing.listSharedLinks(path: folderName)
            .response { response, error in
                if let response = response {
                   //print(response)
                    if let theFirstTheBest = response.links.first {
                        
                        print("dropbox data")
//                        if let size = theFirstTheBest.total{
//                            print(size)
//                        }
                        //print(theFirstTheBest.FileSize)
                        //print(theFirstTheBest.size)
                                            print(theFirstTheBest.url)
                        
                        completion(theFirstTheBest)
                                         }
                    else{
                        client.sharing.createSharedLinkWithSettings(path: folderName)
                                      .response { response, error in
                                          if let response = response {
                                              self.GetFileSharedLink(folderName: folderName){ (data) in
                                                  completion(data)
                                              }
                      
                                          }
                                          else{
                                              print(error)
                                          }
                                      }
                    }
                }
                else{
                    print(error)
                }
            }
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = listTreeDataSource.items[indexPath.row]
        var it: [OutlineItem] = items
        var Foldername = item.value.title
        let client = DropboxClientsManager.authorizedClient!
        var fileType = item.value.fileType
        if(fileType == "Folder"){
            LoadDropBox(folderName: Foldername, completion: {(data1) in
                DispatchQueue.main.async {
                    self.present(data1,animated: true)

                        
                    
                    //self.listTreeDataSource.toggleExpand(item: item)

//                if let cell = tableView.cellForRow(at: indexPath) as? Cell {
//                    // hack for animation to work with diffable data source animation.
//                    UIView.animate(withDuration: animationDuration) {
//                        let transform = CGAffineTransform.init(rotationAngle: item.isExpanded ? CGFloat.pi/2.0 : 0)
//                        cell.disclosureImageView.transform = transform
//                    }
//                }
//
//                self.reloadUI(animating: true)
                }
            })
        }
        else{
            GetFileSharedLink(folderName: ParentPath+"/"+Foldername){(data) in
                //var FileSize = data.FileSize
                var FileSize = "0"
                var url = data.url
                var FileName = data.name
                print("URL:\(data)")
                
                let ActivityID = self.preferences.string(forKey: "ActivityID")
                let FriendFeedChannelID = self.preferences.string(forKey: "FeedChannelIDToShare")
                            let FeedByContactid=self.preferences.string(forKey: "ApplicantID")
                
                self.CreateApplicationFilePostDropbox(FileLink: url, FileSize: FileSize, CloudApplicationID: "7",SourceFileName: FileName)
//                WebRequest.CreateApplicationFilePost(FileLink: url, FileSize: FileSize!, CloudApplicationID: "7",SourceFileName: FileName,ActivityID: ActivityID!,FriendFeedChannelID:FriendFeedChannelID!,FeedByContactID: FeedByContactid!,preferences:self.preferences)
            }

            
//            if let cell = tableView.cellForRow(at: indexPath) as? Cell {
//                // hack for animation to work with diffable data source animation.
//                UIView.animate(withDuration: animationDuration) {
//                    let transform = CGAffineTransform.init(rotationAngle: item.isExpanded ? CGFloat.pi/2.0 : 0)
//                    cell.disclosureImageView.transform = transform
//                }
//            }
//
//            self.reloadUI(animating: true)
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
extension DropboxViewController {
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
fileprivate extension DropboxViewController {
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
