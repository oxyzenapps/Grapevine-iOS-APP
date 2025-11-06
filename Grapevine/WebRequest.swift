//
//  WebRequest.swift
//  Grapevine
//
//  Created by Udai Goyal on 12/03/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit
import Contacts

class WebRequest: NSObject {
    let  preferences = UserDefaults.standard
    
   class func SendOTP(Mobile: String,preferences: UserDefaults,completion: @escaping (Bool) -> Void){
       
        let Mobile = Mobile;
        let urlstring="https://www.grapevine.work/workplace/SendOTP?MobileNo=";
        let combined2 = "\(urlstring)\(Mobile )"
        var OTP="";
        let url = URL(string: combined2)
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        
                        OTP = stringData;
                        preferences.set(OTP.replacingOccurrences(of: "\"", with: ""), forKey: "userOTP");
                        completion(true)
                        //self.txtOTP.text = OTP.replacingOccurrences(of: "\"", with: "");
                    }
                }
            })
            task.resume()
        }
        
    }
    
   class func UpdateToken(ApplicantID: String ,DeviceID: String ,Token: String  )
    {
        let urlstring = "https://www.grapevine.work/workplace/InsertUpdateContactAlertKey?WebsiteID=9&ContactID=\(ApplicantID)&DeviceID=\(Token)&AndroidID=\(DeviceID)&DeviceOS=Apple";
        
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            
                            print(jsonResponse ?? "")
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                        
                        
                        
                    }
                }
            })
            task.resume()
        }
        
        
    }
    func insertCurrentAddress(country: String,state: String,City: String,Locality:String,Pincode: String ,address: String,Latitude: Double,Longitude: Double){
        let urlstring="https://www.oxyzenhomes.com/RentalApp/Property/FindLocalityCity?country=\(country.replacingOccurrences(of: " ", with: "%20"))&state=\(state.replacingOccurrences(of: " ", with: "%20"))&City=\(City.replacingOccurrences(of: " ", with: "%20"))&Locality=\(Locality.replacingOccurrences(of: " ", with: "%20"))&Pincode=\(Pincode.replacingOccurrences(of: " ", with: "%20"))&address=\(address.replacingOccurrences(of: " ", with: "%20"))";
        
        //        let urlstring="https://www.oxyzenhomes.com/RentalApp/Property/FindLocalityCity?country=United%20States&state=Stockton%20St&City=Union%20Square&Locality=San%20Francisco&Pincode=94108&address=Union%20Square,%20Stockton%20St,%20San%20Francisco,%20United%20States,%2094108"
       // var OTP="";
        
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { [self] (data, response, error) in
                
                
                
                if let data = data {
                    
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print("Location")
                        print(stringData) //JSONSerialization
                        do {
                            let newdata : NSDictionary = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions.mutableContainers) as! NSDictionary
                            
                            //var CityID = "";
                            //var LocalityID = "";
                            //var Address=address.replacingOccurrences(of: " ", with: "%20");
                            let Latitude=Latitude;
                            let Longitude=Longitude;
                            //var Pincode=Pincode;
                            //let MobileNo=self.preferences.string(forKey: "UserMobile")
                            for (index, element) in newdata.enumerated() {
                                if(element.key as? String == "CityID")
                                {
                                    //CityID = element.value as! String
                                }
                                else if(element.key as? String == "LocalityID")
                                {
                                    //LocalityID = element.value as! String
                                }
                                
                            }
                            
                            //let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            let ApplicantID=self.preferences.string(forKey: "ApplicantID")
                            
                            WebRequest.InsertCurrentLocation( Latitude: Latitude, Longitude: Longitude , WebsiteID: "9",ContactID: ApplicantID!,FeedID:"0",IP:"")
                            //print(jsonResponse)
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                        
                        //OTP = stringData;
                        
                    }
                }
            })
            task.resume()
        }
    }
  class  func InsertCurrentLocation(Latitude: Double ,Longitude: Double ,WebsiteID: String ,ContactID:String,FeedID:String,IP:String )
    {
        let urlstring = "https://www.grapevine.work/workplace/ode_Insert_Contact_CurrentLocation?PlaceID=&Formatted_address=&Placename=&CityID=&LocalityID=0&ContactID=\(ContactID)&Latitude=\(Latitude)&Longitude=\(Longitude)&Distance=0&LocationMode=CurrentLocationMode&PlaceIDjson=&FeedID=\(FeedID)&CheckINFlag=0&WebsiteID=\(WebsiteID)&IPAddress=\(IP)";
        
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print("Location1")
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            print(jsonResponse ?? "")
                            
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                        
                        
                        
                    }
                }
            })
            task.resume()
        }
        
        
    }
class func InsertContactDetails(FriendFeedChannelID: String ,UserFeedChannelIID: String ,
                                       PubnubChannel: String,ContactNo: String,ContactName: String,ContactEmail: String,VcardString: String,Contactid: String,FeedID: String)
             {
                 
                 var urlstring: String = "https://www.grapevine.work/workplace/InsertContactDetails?FriendFeedChannelID=\(FriendFeedChannelID)&UserFeedChannelIID=\(UserFeedChannelIID)&PubnubChannel=\(PubnubChannel)&ContactNo=\(ContactNo)&ContactName=\(ContactName)&ContactEmail=\(ContactEmail)&VcardString=\(VcardString)&Contactid=\(Contactid)&FeedID=\(FeedID)";
                 urlstring = urlstring.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
                 let url = URL(string: urlstring)
                 
                 let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
                 if let usableUrl = url {
                     let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                         if let data = data {
                             if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                                 print(stringData) //JSONSerialization
                                 do {
                                     let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                                     
                                     print(jsonResponse ?? "")
                                 }catch _ {
                                     print ("OOps not good JSON formatted response")
                                 }
                                 
                                 
                                 
                             }
                         }
                     })
                     task.resume()
                 }
                 
                 
             }
    
    class func crm_insert_feed_objects(WebsiteID: String ,FeedID: String ,FeedObjectFilePath: String ,FeedChannelID: String , FileSize: String ,ObjectSourceID: String ,ObjectID: String ,PlayDuration: String ,FeedObjectAccessTypeID: String ,CloudApplicationID: String ,VideoImagePath: String ,Folder: String ,FeedObjectTypeID: String,SourceFileName: String,completion: @escaping (String) -> Void ){
        var output: String = ""
        //var FeedObjectFilePath1 = FeedObjectFilePath.replacingOccurrences(of: "?", with: "!")
        
        var urlString = "https://www.grapevine.work/workplace/crm_insert_feed_object?WebsiteID=\(WebsiteID)&FeedID=\(FeedID)&FeedObjectFilePath=\(FeedObjectFilePath)&FeedChannelID=\(FeedChannelID)&FileSize=\(FileSize)&ObjectSourceID=\(ObjectSourceID)&FeedObjectTypeID=\(FeedObjectTypeID)&ObjectID=\(ObjectID)&PlayDuration=\(PlayDuration)&FeedObjectAccessTypeID=\(FeedObjectAccessTypeID)&CloudApplicationID=\(CloudApplicationID)&VideoImagePath=\(VideoImagePath)&Folder=\(Folder)&SourceFileName=\(SourceFileName)"
         urlString = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!
        print(urlString)
        //urlString urlSting.replaceOccurrences(of: "?", with: <#T##String#>, options: .literal, range: nil)
        let url = URL(string: urlString)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
//                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            output = stringData.replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "\n", with: "")
                            
                            completion(output)
                           
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                        
                        
                        
                    }
                }
            })
            task.resume()
        }
        
    }
    
//    class func CreateApplicationFilePost(FileLink: String,FileSize: String,CloudApplicationID: String,SourceFileName: String,ActivityID: String,FriendFeedChannelID: String,FeedByContactID: String,preferences: UserDefaults){
//        
////        let ActivityID = self.preferences.string(forKey: "ActivityID")
////        let FriendFeedChannelID = self.preferences.string(forKey: "FeedChannelIDToShare")
////                    let FeedByContactid=self.preferences.string(forKey: "ApplicantID")
//                    
//        WebRequest.crm_Insert_Feed_Post(FeedChannelID: FriendFeedChannelID, WorkTeamID: "0", FeedObjectTypeID: "10", FeedByID: "1", FeedVisibilityID: "3", ApplicationFeedEventType_ID: "1", FormatText: "", Target_ID: "1", BOTID: "0", FeedByContactid: FeedByContactID, MemberContactID: "", Type: "Feelings", VisibilityExceptFriendList: "", VisibilitySpecificFriendList: "", CustomFriendListID: "", IsMessageFeed: "0", IsPosted: "1", ActivityID: ActivityID, ListingID: "0", FeedID: "0",preferences: preferences){ (data) in
//            //let FileLink: String = "https://drive.google.com/file/d/"+ident!+"/view?usp=drivesdk"
//            DispatchQueue.main.async {
//                WebRequest.crm_insert_feed_objects(WebsiteID: "9", FeedID: data, FeedObjectFilePath: FileLink, FeedChannelID: FriendFeedChannelID, FileSize:FileSize, ObjectSourceID: "4", ObjectID: "0", PlayDuration: "0.0", FeedObjectAccessTypeID: "2", CloudApplicationID: CloudApplicationID, VideoImagePath: "", Folder: "", FeedObjectTypeID: "10",SourceFileName:SourceFileName){(data1) in
//                    print(data1)
//                }
//                   }
//           
//                        
//                    }
//    }
    
    class func crm_Insert_Feed_Post(FeedChannelID: String,WorkTeamID: String,FeedObjectTypeID: String,FeedByID:String,FeedVisibilityID: String,ApplicationFeedEventType_ID: String,FormatText: String,Target_ID: String,BOTID: String,FeedByContactid: String,MemberContactID: String,Type: String,VisibilityExceptFriendList: String,VisibilitySpecificFriendList: String,CustomFriendListID: String,IsMessageFeed: String,IsPosted: String,ActivityID: String,ListingID: String,FeedID: String,preferences: UserDefaults,completion: @escaping (String) -> Void){
       var output: String=""
        let urlstring = "https://www.grapevine.work/workplace/crm_Insert_Feed_Post?FeedChannelID=\(FeedChannelID)&WorkTeamID=\(WorkTeamID)&FeedObjectTypeID=\(FeedObjectTypeID)&FeedByID=\(FeedByID)&FeedVisibilityID=\(FeedVisibilityID)&ApplicationFeedEventType_ID=\(ApplicationFeedEventType_ID)&FormatText=\(FormatText)&Target_ID=\(Target_ID)&BOTID=\(BOTID)&FeedByContactid=\(FeedByContactid)&MemberContactID=\(MemberContactID)&Type=\(Type)&VisibilityExceptFriendList=\(VisibilityExceptFriendList)&VisibilitySpecificFriendList=\(VisibilitySpecificFriendList)&CustomFriendListID=\(CustomFriendListID)&IsMessageFeed=\(IsMessageFeed)&IsPosted=\(IsPosted)&ActivityID=\(ActivityID)&ListingID=\(ListingID)&FeedID=\(FeedID)";
        
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
//                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            output = stringData.replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "\n", with: "")
                            preferences.set(output, forKey: "ContactFeedID")
                            completion(output)
                            print(output )
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                        
                        
                        
                    }
                }
            })
            task.resume()
        }
        
    }
   class func SendInvitation(Mobile: String ,ApplicantID: String ,Email: String ,UserName: String )
    {
        let urlstring = "https://www.grapevine.work/workplace/SendInvitation?MobileNo=\(Mobile)&ApplicantID=\(ApplicantID)&Email=\(Email)&UserName=\(UserName)";

        let url = URL(string: urlstring)

        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary

                            print(jsonResponse ?? "")
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }



                    }
                }
            })
            task.resume()
        }


    }
    
    class func Get_User_DetailOverFeedChannelID(FeedChannelID: String,preferences: UserDefaults)
    {
        
        var urlstring: String = "https://www.grapevine.work/OxyzenCRM/get_LoginUser_detail?FeedChannelID=\(FeedChannelID)";
        urlstring = urlstring.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            let full_name: String = jsonResponse?["full_name"] as! String
                            let mobile: String = jsonResponse?["mobile"] as! String
                            let email: String = jsonResponse?["email"] as! String
                            preferences.set(full_name, forKey: "Group_Contact_Name")
                            preferences.set(mobile, forKey: "Group_Contact_Mobile")
                            preferences.set(email, forKey: "Group_Contact_Email")
                            preferences.set("Yes",forKey: "Group_Contact_IsAdded")
                            print(jsonResponse ?? "")
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                        
                        
                        
                    }
                }
            })
            task.resume()
        }
    }
    class func GetAllFeedContacts(FeedID: String ,ContactNo: String,preferences: UserDefaults )
     {
         let urlstring = "https://www.grapevine.work/workplace/GetAllFeedContacts?FeedID=\(FeedID)&ContactNo=\(ContactNo)&ActionType=Get";

         let url = URL(string: urlstring)

         let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
         if let usableUrl = url {
             let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                 if let data = data {
                     if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                         print(stringData) //JSONSerialization
                         do {
                             var _: String = ""
                             let data: NSData = stringData.data(using: .utf8)! as NSData
                             let anyobj: AnyObject? = try JSONSerialization.jsonObject(with: data as Data, options: JSONSerialization.ReadingOptions()) as AnyObject
                                     // convert NSData to 'AnyObject'
                             if  anyobj is Array<AnyObject> {


                                 for json in anyobj as! Array<AnyObject>{
                                 let vcard = (json["VcardString"] as AnyObject? as? String) ?? "" // to get rid of null
                                     preferences.set(vcard, forKey: "VcardString")


                                }// for

                            }
                            

                         }catch _ {
                             print ("OOps not good JSON formatted response")
                         }



                     }
                 }
             })
             task.resume()
         }


     }
    
    class func GetloginDetailsOverContactID(ContactID: String,preferences: UserDefaults){
        if ContactID == "" || ContactID == nil{
            return;
        }
        let urlstring = "https://www.grapevine.work/workplace/GetloginDetailsOverContactID?ssn=\(ContactID)";

        let url = URL(string: urlstring)

        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            
                            let mobile = jsonResponse?["mobile"]
                            let FeedChannelID: String = jsonResponse?["FeedChannelID"] as! String
                            preferences.set(mobile,forKey: "LoginUserMobileNo")
                            preferences.set(FeedChannelID,forKey:"LoginFeedChannelID")
                            print(jsonResponse ?? "")
                           

                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }



                    }
                }
            })
            task.resume()
        }
    }
    class func crm_feed_Get_leadthread_from_mobile(AssociateMobileNo: String,LeadMobileNo: String,preferences: UserDefaults){
        let urlstring = "https://www.grapevine.work/OxyzenCRM/crm_feed_Get_leadthread_from_mobile?AssociateMobileNo=\(AssociateMobileNo)&LeadMobileNo=\(LeadMobileNo)";
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
//                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            let LeadThreadID: String = stringData.replacingOccurrences(of: "\"", with: "").replacingOccurrences(of: "\n", with: "")
                            preferences.set(LeadThreadID, forKey: "LeadThreadID1")
                            print(LeadThreadID )
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                    }
                }
            })
            task.resume()
        }
    }
    
    class func Whatsappmail(leadthreadid: String,kbcdescription:String,Project_ID: String,ShareWhat: String,preferences: UserDefaults,completion: @escaping (AnyObject) -> Void)
    {
        
        let urlstring = "https://www.grapevine.work/OxyzenCRM/crm_sendWhatsappto_Leadthread?LeadThreadID=\(leadthreadid)&KnowledgeBaseContentDescription=\(kbcdescription)&Project_ID=\(Project_ID)&ShareWhat=\(ShareWhat)"
        let url = URL(string: urlstring)
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            let anyobj: AnyObject = jsonResponse?["_crm_show_docpath"] as AnyObject

                        completion(anyobj)
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                    }
                }
            })
            task.resume()
        }
    }
    
    class func Crm_Add_Activity(LeadThreadID: String, OldActivityThreadID: String, ActivitySubTypeID: String, ActivityChannelID: String,
                                ActivityDescription: String, schedule_date: String, Schedule_Enddate: String, AssociateID: String, ActivityReport: String, OldActivityReport: String,
                                Enddatetime: String, ActivityTagtypedata: String, ActivityLocationTypeID: String,completion: @escaping (String) -> Void){
        
        var urlstring: String = "https://www.grapevine.work/OxyzenCRM/Crm_Add_Activity?LeadThreadID=\(LeadThreadID)&OldActivityThreadID=\(OldActivityThreadID)&ActivitySubTypeID=\(ActivitySubTypeID)&ActivityChannelID=\(ActivityChannelID)&ActivityDescription=\(ActivityDescription)&schedule_date=\(schedule_date)&Schedule_Enddate=\(Schedule_Enddate)&AssociateID=\(AssociateID)&ActivityReport\(ActivityReport)&OldActivityReport=\(OldActivityReport)&Enddatetime=\(Enddatetime)&ActivityTagtypedata=\(ActivityTagtypedata)&ActivityLocationTypeID=\(ActivityLocationTypeID)";
        urlstring = urlstring.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            
                            let anyobj: AnyObject? = jsonResponse?["ActionResult"] as AnyObject
                            
                            
                            let anyobj1: AnyObject? = anyobj?["result"] as AnyObject? // to get rid of null
                           
                            if anyobj1 is Array<AnyObject>{
                                for js in anyobj1 as! Array<AnyObject>{
                                    let abc: String = js as! String
                                    
                                    let data: NSData = abc.data(using: .utf8)! as NSData
                                    let anyobj: AnyObject? = try JSONSerialization.jsonObject(with: data as Data, options: JSONSerialization.ReadingOptions()) as AnyObject
                                    
                                    if  anyobj is Array<AnyObject> {
                                        for json1 in anyobj as! Array<AnyObject>{
                                            let activitythreadid = (json1["activitythreadid"] as AnyObject? as? String) ?? ""
                                            completion(activitythreadid)
                                            //preferences.set(vcard, forKey: "VcardString")
//                                            if CallStage == "1st"{
//                                                let LeadThreadID: String = preferences.string(forKey: "LeadThreadID") ?? ""
//                                                WebRequest.Crm_Add_Activity(LeadThreadID: LeadThreadID, OldActivityThreadID: activitythreadid, ActivitySubTypeID: "", ActivityChannelID: "CHN-1", ActivityDescription:"Outgoing Call", schedule_date: "", Schedule_Enddate: "", AssociateID: AssociateID, ActivityReport: "", OldActivityReport: "", Enddatetime: "", ActivityTagtypedata: "", ActivityLocationTypeID: "",preferences: preferences,CallStage: "")
//                                            }
                                        }
                                    }
                                    
                                }
                            }
                            
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                    }
                }
            })
            task.resume()
        }
        
        
    }
    
    
    class func DeleteTempFiles(FeedChannelID: String,completion: @escaping (Bool) -> Void){
     
        var urlstring: String = "https://www.grapevine.work/workplace/DeleteFileFromFtp?FeedChannelID=\(FeedChannelID)&FeedObjectFilePath=";
        urlstring = urlstring.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                            completion(true)
                           
                    }
                }
            })
            task.resume()
        }
        
        
    }
    class func Insert_FeebObjects(FeedChannelID: String, url: String, ImageFileLength: String,FeedObjectTypeID: String,
                                  completion: @escaping (Bool) -> Void){
   

        var urlstring: String = "https://www.grapevine.work/workplace/UpdateTempFile?FeedChannelID=\(FeedChannelID)&url=\(url)&ImageFileLength=\(ImageFileLength)&FeedObjectTypeID=\(FeedObjectTypeID)";
        urlstring = urlstring.addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) ?? ""
        let url = URL(string: urlstring)
        
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                       
                            completion(true)
                    }
                }
            })
            task.resume()
        }
        
    }
    class func crm_updateleadstage(ThreadStageID: String,Targetconversiondate: String,LeadThreadID: String,completion: @escaping (String) -> Void){        
        
        let urlstring = "https://www.grapevine.work/OxyzenCRM/crm_updateleadstage?threadstageid=\(ThreadStageID)&Targetconversiondate=\(Targetconversiondate)&Leadthreadid=\(LeadThreadID)"
        let url = URL(string: urlstring)
        let session = URLSession.shared // or let session = URLSession(configuration: URLSessionConfiguration.default)
        if let usableUrl = url {
            let task = session.dataTask(with: usableUrl, completionHandler: { (data, response, error) in
                if let data = data {
                    if let stringData = String(data: data, encoding: String.Encoding.utf8) {
                        print(stringData) //JSONSerialization
                        do {
                            let jsonResponse = try JSONSerialization.jsonObject(with: data, options: JSONSerialization.ReadingOptions()) as? NSDictionary
                            //let anyobj: AnyObject = jsonResponse?["_crm_show_docpath"] as AnyObject

                        completion("")
                        }catch _ {
                            print ("OOps not good JSON formatted response")
                        }
                    }
                }
            })
            task.resume()
        }
    }
    
}
