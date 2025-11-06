
//  ShareViewController.swift
//  ImageShare
//
//  Created by Abhishek on 19/09/17.
//  Copyright © 2017 Nickelfox. All rights reserved.
//

import UIKit
import Social
import MobileCoreServices
import AVKit
import QuickLook
//class ShareViewController: UIViewController {
class ShareViewController:UITableViewController, QLPreviewControllerDataSource{
    
    let sharedKey = "ImageSharePhotoKey"
    let suiteName: String = "group.com.OxyzenHomes.Grapevine.ShareExtension"
    var selectedImages: [UIImage] = []
    var FileType: [String] = []
    var VideoURL :[URL] = []
    var imagesData: [Data] = []
    var player: AVPlayer!
    let avpController = AVPlayerViewController()
//    @IBOutlet weak var imgCollectionView: UICollectionView!
    
    var previews: [Preview] = []//.filter({ QLPreviewController.canPreview($0) })
    var previewItems: [Preview] = []
    let previewVC = QLPreviewController()
    
    let previewGenerator = QLThumbnailGenerator()
    let thumbnailSize = CGSize(width: 60, height: 90)
    let scale = UIScreen.main.scale
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        self.imgCollectionView.delegate = self
//        self.imgCollectionView.dataSource = self
        //previews = [Preview(displayName: "Images", fileName: "IMG_0959", fileExtension: "JPG")].filter({ QLPreviewController.canPreview($0) })
        previewVC.dataSource = self
//        let attributes = [NSAttributedString.Key.foregroundColor: UIColor.white,
//                          NSAttributedString.Key.font: UIFont(name: "Helvetica", size: 18)!] as [NSAttributedString.Key: Any]
//       
//        self.navigationController?.navigationBar.titleTextAttributes = attributes
//        self.navigationItem.title = "Picked Images"
        self.manageImages()
    }
    
    @IBAction func nextAction(_ sender: Any) {
        self.redirectToHostApp()
    }
    
    @IBAction func cancelAction(_ sender: Any) {
        self.extensionContext!.completeRequest(returningItems: [], completionHandler: nil)
    }
    
    func redirectToHostApp() {
        let url = URL(string: "Grapevine://dataUrl=\(sharedKey)")
        var responder = self as UIResponder?
        let selectorOpenURL = sel_registerName("openURL:")
        
        while (responder != nil) {
            if (responder?.responds(to: selectorOpenURL))! {
                let _ = responder?.perform(selectorOpenURL, with: url)
            }
            responder = responder!.next
        }
        
        self.extensionContext!.completeRequest(returningItems: [], completionHandler: nil)
    }
    func videoSnapshot(url: URL) -> UIImage? {
        let asset = AVURLAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        if let cgImage = try? generator.copyCGImage(at: CMTime(seconds: 2, preferredTimescale: 60), actualTime: nil) {
            return UIImage(cgImage: cgImage)
        }
        else {
            return nil
        }
    }
    
    /// Description
    func manageImages() {
        //let group = DispatchGroup()
        let content = extensionContext!.inputItems[0] as! NSExtensionItem
        let contentType = kUTTypeImage as String
        let contentVideoType = kUTTypeMovie as String
        FileType = []
        //var preview =  Preview()
        for (index, attachment) in (content.attachments!).enumerated() {
            
            if attachment.hasItemConformingToTypeIdentifier(contentType) {
                var contentType1 = attachment.registeredTypeIdentifiers()[0]
                FileType.append(contentType1)
                attachment.loadItem(forTypeIdentifier: contentType, options: nil) { [weak self] data, error in
                    
                    if error == nil, let url = data as? URL, let this = self {
                        do {
                            
                            // GETTING RAW DATA
                            let rawData = try Data(contentsOf: url)
                            let userDefaults = UserDefaults(suiteName: self?.suiteName)
                            userDefaults?.set(self?.FileType, forKey: "SharedFileType")
                            
                                    //...
                                    // Iterate & match the URL objects from your checking results
                                    //let url1: URL? = NSURL(fileURLWithPath: url) as URL
                           
                 
                                    let rawImage = UIImage(data: rawData)
                                    //let img = rawImage!.resizeImages()
                                    let imgData = rawImage!.pngData()
                            this.imagesData.append(rawData)
                            let FileExtension: String = url.pathExtension
                            let FileName: String = url.deletingPathExtension().lastPathComponent
                            userDefaults?.set(FileExtension, forKey: "FileExtension")
                            userDefaults?.set(FileName, forKey: "FileName")

                            var preview: [Preview] = [.init(displayName: FileName, fileName: FileName,
                                                            fileExtension: FileExtension,FileUrl: url,FileType: contentType)]//.filter({ QLPreviewController.canPreview($0) })

                                    this.selectedImages.append(rawImage!)
                            this.previewItems.append(preview.first!)
                            userDefaults?.set(this.previewItems.count, forKey: "FilesLength")
                            print(this.sharedKey+":added")
                            userDefaults?.set(try? PropertyListEncoder().encode(this.previewItems), forKey:this.sharedKey)
                            userDefaults?.set(this.imagesData, forKey: "ImagesData")
                            userDefaults?.synchronize()
                           
                                    print("Image URL: \(String(describing: url))")
                  
                            
                            if index == (content.attachments?.count)! - 1 {
                                do{
                                    try this.generatePreviews()
                                }
                                catch let exp{

                                }
                              
                                
//                                DispatchQueue.main.async {
//
//                                    //this.imgCollectionView.reloadData()
//                                    //let userDefaults = UserDefaults(suiteName: "group.com.OxyzenHomes.Grapevine.ShareExtentsion")
//                                    //userDefaults?.set(this.imagesData, forKey: this.sharedKey)
//                                    //userDefaults?.set(this.previews.count, forKey: "FilesLength")
////                                    userDefaults?.set(try? PropertyListEncoder().encode(preview), forKey:this.sharedKey)
//                                    //userDefaults?.synchronize()
//
//
//                                    for item in preview {
//                                        guard let url = item.previewItemURL else { continue }
//                                        //let FileURL = url
//                                        group.enter()
//                                        let request = QLThumbnailGenerator.Request(fileAt: url, size: this.thumbnailSize,
//                                                                                   scale: this.scale,
//                                                                                   representationTypes: .all)
//
//
//                                        this.previewGenerator.generateBestRepresentation(for: request) { (thumbnail, error) in
//
//                                            if let error = error {
//                                                print(error.localizedDescription)
//                                            } else if let thumb = thumbnail {
//                                                item.thumbnail = thumb.uiImage
//                                            }
//
//                                            group.leave()
//                                        }
//                                    }
//
//                                    group.notify(queue: .main) {
//                                        this.tableView.reloadData()
//                                    }
//
//
//                                }
                            }
                        }
                        catch let exp {
                            print("GETTING EXCEPTION \(exp.localizedDescription)")
                        }
                        
                    } else {
                        print("GETTING ERROR")
                        let userDefaults = UserDefaults(suiteName: self?.suiteName)
                        userDefaults?.set("tableviewError", forKey: "tableviewError")
                        let alert = UIAlertController(title: "Error", message: "Error loading image", preferredStyle: .alert)
                        
                        let action = UIAlertAction(title: "Error", style: .cancel) { _ in
                            self?.dismiss(animated: true, completion: nil)
                        }
                        
                        alert.addAction(action)
                        self?.present(alert, animated: true, completion: nil)
                    }
                }
            }
            else{
                var content_Type = attachment.registeredTypeIdentifiers()[0];
                FileType.append(content_Type)
                let userDefaults = UserDefaults(suiteName: self.suiteName)
                userDefaults?.set(FileType, forKey: "SharedFileType")
                userDefaults?.synchronize()
                let group = DispatchGroup()
                print("content type: \(content_Type)")
                    attachment.loadItem(forTypeIdentifier: content_Type, options: nil) { [weak self] data, error in
                        
                        if error == nil, let url = data as? URL, let this = self {
                            do {
                                let rawData = try Data(contentsOf: url)
                                
                                if contentVideoType == content_Type{
                                    let img1 = self!.videoSnapshot(url: url)
                                    let img = img1!.resizeImages()
                                    
                                    this.selectedImages.append(img!)
                                   

                                }
                                let FileExtension: String = url.pathExtension
                                let FileName: String = url.deletingPathExtension().lastPathComponent
                                var preview: [Preview] = [.init(displayName: FileName, fileName: FileName,
                                                                fileExtension: FileExtension,FileUrl: url,FileType: content_Type)]//.filter({ QLPreviewController.canPreview($0) })
    //                            this.previews.append(Preview(displayName: "Image", fileName: FileName, fileExtension: FileExtension,data: imgData!,FileUrl: url))
                                 
                                this.previewItems.append(preview.first!)
                                this.imagesData.append(rawData)
                                //userDefaults?.set(pre,forKey: "PreviewData")
                                userDefaults?.set(FileExtension, forKey: "FileExtension")
                                userDefaults?.set(FileName, forKey: "FileName")
                                userDefaults?.set(this.previewItems.count, forKey: "FilesLength")
                                userDefaults?.set(try? PropertyListEncoder().encode(this.previewItems), forKey:this.sharedKey)
                                userDefaults?.set(this.imagesData, forKey: "ImagesData")
                                userDefaults?.synchronize()
                                 print("Movie URL: \(String(describing: url))")
                                if index == (content.attachments?.count)! - 1 {
                                    do{
                                        try this.generatePreviews()
                                    }
                                    catch let exp{
                                      
                                    }
//                                    DispatchQueue.main.async {
//
//                                        for preview in this.previews {
//                                            //guard let url = preview.previewItemURL else { continue }
//                                            let FileUrl = preview.FileUrl
//                                            group.enter()
//                                            let request = QLThumbnailGenerator.Request(fileAt: FileUrl, size: this.thumbnailSize,
//                                                                                       scale: this.scale,
//                                                                                       representationTypes: .all)
//
//
//                                            this.previewGenerator.generateBestRepresentation(for: request) { (thumbnail, error) in
//
//                                                if let error = error {
//                                                    print(error.localizedDescription)
//                                                } else if let thumb = thumbnail {
//                                                    preview.thumbnail = thumb.uiImage
//                                                }
//
//                                                group.leave()
//                                            }
//                                        }
//
//                                        group.notify(queue: .main) {
//                                            this.tableView.reloadData()
//                                        }
//                                        //this.imgCollectionView.reloadData()
//                                        let userDefaults = UserDefaults(suiteName: "group.com.OxyzenHomes.Grapevine.ShareExtentsion")
////                                        userDefaults?.set(this.imagesData, forKey: this.sharedKey)
//                                        userDefaults?.set(this.previews, forKey: this.sharedKey)
//                                        userDefaults?.synchronize()
//                                    }
                                }
                            }
                            catch let exp {
                                print("GETTING EXCEPTION \(exp.localizedDescription)")
                            }
                            
                        } else {
                            print("GETTING ERROR")
                            let alert = UIAlertController(title: "Error", message: "Error loading video", preferredStyle: .alert)
                            
                            let action = UIAlertAction(title: "Error", style: .cancel) { _ in
                                self?.dismiss(animated: true, completion: nil)
                            }
                            
                            alert.addAction(action)
                            self?.present(alert, animated: true, completion: nil)
                        }
                    }
                
                }

                
        }
        
       
        
        
    }
    
    func generatePreviews() {
        let group = DispatchGroup()
        let userDefaults = UserDefaults(suiteName: self.suiteName)
        //userDefaults?.set("Loop Start", forKey: "Loop Start")
        //userDefaults?.set(self.previewItems.count , forKey: "ArrayCount")
        for preview in self.previewItems {
            //userDefaults?.set("Loop", forKey: "Loop")
            //guard let url = preview.previewItemURL else { continue }
//            userDefaults?.set("Loop End", forKey: "LoopEnd")
//            userDefaults?.set(url, forKey: "Url")
            var url = preview.FileUrl
            let contentVideoType = kUTTypeMovie as String
            var contentType = preview.FileType
            
           
            if contentVideoType == contentType{
                let img1 = self.videoSnapshot(url: url)
                let img = img1!.resizeImages()
                preview.thumbnail = img
            }
            else{
                group.enter()
                let request = QLThumbnailGenerator.Request(fileAt: url, size: self.thumbnailSize, scale: self.scale, representationTypes: .all)


                self.previewGenerator.generateBestRepresentation(for: request) { (thumbnail, error) in

                    if let error = error {
                        userDefaults?.set("error", forKey: "error")
                        print(error.localizedDescription)
                    } else if let thumb = thumbnail {
                        userDefaults?.set("thumbnailvideo", forKey: "thumbnail")
                        preview.thumbnail = thumb.uiImage
                    }

                    group.leave()
                }
            }
            
        }

        group.notify(queue: .main) {
            self.tableView.reloadData()
        }
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return previewItems.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let userDefaults = UserDefaults(suiteName: "group.com.OxyzenHomes.Grapevine.ShareExtentsion")
//        userDefaults?.set("tableview1", forKey: "tableviewstart")
//        userDefaults?.set(indexPath, forKey: "tableviewIndexPath")
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as? ShareImageCollectionCell else {
            //userDefaults?.set("tableviewfailed", forKey: "tableviewfail")
            preconditionFailure()
        }
        //userDefaults?.set("tableviewPassed", forKey: "tableviewPass")
        let preview = previewItems[indexPath.row]
        cell.configure(with: preview)
        
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let userDefaults = UserDefaults(suiteName: "group.com.OxyzenHomes.Grapevine.ShareExtentsion")
//        userDefaults?.set(indexPath.row, forKey: "indexPathrow")
        previewVC.currentPreviewItemIndex = indexPath.row
        
        navigationController?.pushViewController(previewVC, animated: true)
        
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
//        let userDefaults = UserDefaults(suiteName: "group.com.OxyzenHomes.Grapevine.ShareExtentsion")
//        userDefaults?.set( previewItems.count, forKey: "previewscount")
        return previewItems.count
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
//        let userDefaults = UserDefaults(suiteName: "group.com.OxyzenHomes.Grapevine.ShareExtentsion")
//        userDefaults?.set(index, forKey: "previewsindex")
        return previewItems[index] as! QLPreviewItem
    }
}
//
//class Preview: NSObject , QLPreviewItem {
//
//
//    var displayName: String = ""
//    var fileName: String = ""
//    var fileExtension: String = ""
//    var FileUrl: URL?
//    var thumbnail: UIImage?
//    var imagesData: Data?
//    override init(){
//        super.init()
//    }
//        var previewItemTitle: String? {
//            return displayName
//        }
//
//        var formattedFileName: String {
//            return "\(fileName).\(fileExtension)"
//        }
//
//        var previewItemURL: URL? {
//            return Bundle.main.url(forResource: fileName, withExtension: fileExtension)
//        }
//}
final class Preview: NSObject, QLPreviewItem {
    var displayName: String
    var fileName: String
    var fileExtension: String
    var FileUrl: URL
    var thumbnail: UIImage?
    var FileType: String
//    var imagesData: Data

    enum CodingKeys: String, CodingKey {
            
           case displayName
           case fileName
           case fileExtension
           case FileUrl
           case FileType
        
//        case imagesData
         
        }
    
    init(displayName: String, fileName: String, fileExtension: String,FileUrl: URL,FileType: String) {
        self.displayName = displayName
        self.fileName = fileName
        self.fileExtension = fileExtension
//        self.imagesData = data
        self.FileUrl = FileUrl
        self.FileType = FileType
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
}

extension Preview: Decodable{
    func decode(from decoder: Decoder) throws {
       //try self.init(from: decoder)
       
       //try self.init(from: nil)
            let values = try decoder.container(keyedBy: CodingKeys.self)
        self.fileName = try values.decode(String.self, forKey: .fileName)
        self.fileExtension = try values.decode(String.self, forKey: .fileExtension)
        self.displayName = try values.decode(String.self, forKey: .displayName)
        self.FileUrl = try values.decode(URL.self, forKey: .FileUrl)
        self.FileType = try values.decode(String.self, forKey: .FileType)
//        self.imagesData = try values.decode(Data.self, forKey: .imagesData)
      
    }
   
}
extension Preview: Encodable{
    func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(fileName, forKey: .fileName)
            try container.encode(fileExtension, forKey: .fileExtension)
        try container.encode(displayName, forKey: .displayName)
        try container.encode(FileUrl, forKey: .FileUrl)
        try container.encode(FileType, forKey: .FileType)
//        try container.encode(imagesData,forKey: .imagesData)

        }
}

extension ShareViewController {
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()

        if let footer = tableView.tableFooterView {
            let newSize = footer.systemLayoutSizeFitting(CGSize(width: tableView.bounds.width, height: 0))
            footer.frame.size.height = newSize.height
        }
    }
}
//
//extension ShareViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
//
//    func collectionView(_ collectionView: UICollectionView,
//                        layout collectionViewLayout: UICollectionViewLayout,
//                        sizeForItemAt indexPath: IndexPath) -> CGSize {
//
//        let viewWidth = UIScreen.main.bounds.size.width
//        let width = (viewWidth - 40) / 3
//        return CGSize(width: width, height: width)
//    }
//
//    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//
//    }
//
//    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
//        return self.selectedImages.count
//    }
//
//    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
//        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ShareImageCollectionCell", for: indexPath) as! ShareImageCollectionCell
//
//            cell.configure(image: selectedImages[indexPath.row])
//
//
//        return cell
//    }
//}


extension UIImage {
    
    
    func resizeImages() -> UIImage?{
        let compressionQuality : CGFloat = 0.7
        var actualHeight = self.size.height
        var actualWidth = self.size.width
        var newWidth: CGFloat = 0
        var newHeight: CGFloat = 0
        var needCompress:Bool = true
        
        let sizeInBytes = 102400
        var scaleFactor = 0.5
        var image: UIImage?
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
                actualWidth = img.size.width
                actualHeight = img.size.height
                image = img
                
            } else {
                scaleFactor = scaleFactor + 0.5
            }
        }
        return image
    }
    
    
//    class func resizeImage(image: UIImage, width: CGFloat, height: CGFloat) -> UIImage {
//        UIGraphicsBeginImageContext(CGSize(width: width, height: height))
//        image.draw(in: CGRect(x: 0, y: 0, width: width, height: height))
//        let newImage = UIGraphicsGetImageFromCurrentImageContext()
//        UIGraphicsEndImageContext()
//        return newImage!
//    }
        
}
