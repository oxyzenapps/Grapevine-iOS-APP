//
//  PhoneContactPopupViewController.swift
//  Grapevine
//
//  Created by Udai Goyal on 05/03/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit
import simd

class PhoneContactPopupViewController: UIViewController {
    
    


    //let todos=["A","B","C"]
    //var todos=[Todo(title: "A", isMarked: false),
               //Todo(title: "B", isMarked: false),
               //Todo(title: "C", isMarked: false)]
    var todos=[PhoneContact]()
    let  preferences = UserDefaults.standard
    @IBOutlet weak var phoneContactTableView: UITableView!
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor=UIColor.black.withAlphaComponent(0.8)
        self.showAnimate()
        
        phoneContactTableView.delegate=self
        phoneContactTableView.dataSource=self
        
        // Do any additional setup after loading the view.
    }
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }

//    @IBAction func closePhoneContactPoUp(_ sender: Any) {
//        //self.view.removeFromSuperview()
//        self.removenimate()
//    }
    
    @IBAction func closePhoneContactPopUp(_ sender: Any) {
        self.removenimate()
    }
    func showAnimate(){
        self.view.transform=CGAffineTransform(scaleX: 1.3, y: 1.3)
        self.view.alpha=0.0
        UIView.animate(withDuration: 0.25, animations: {
            self.view.alpha=1.0
            self.view.transform=CGAffineTransform(scaleX: 1.3, y: 1.3)
        });
        
    }
    @IBAction func addSelectedPhoneContac(_ sender: Any) {
        var SelectedContacts=[PhoneContact]()
        SelectedContacts = todos.filter({$0.isMarked == true})
        //var ContactType=preferences.string(forKey: "ContactType")
        
        for x in SelectedContacts{
            let Mobile:String=x.number
           
            let Email: String=x.Email
            let UserName: String=x.givenName+" "+x.familyName
            let ApplicantID: String = preferences.string(forKey: "ApplicantID") ?? ""
            SendInvitation(Mobile: Mobile, ApplicantID: ApplicantID, Email: Email, UserName: UserName)
        }
        self.removenimate()
    }
    func SendInvitation(Mobile: String ,ApplicantID: String ,Email: String ,UserName: String )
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
    func removenimate(){
       
        UIView.animate(withDuration: 0.25, animations: {
            self.view.alpha=1.0
            self.view.transform=CGAffineTransform(scaleX: 1.3, y: 1.3)
        },completion: {
            (finished:Bool) in
            if(finished){
                self.view.removeFromSuperview()
            }
        });
        
    }
    /*
     
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
extension PhoneContactPopupViewController: UITableViewDelegate, UITableViewDataSource,ListTableViewCellDelegate{
    func checkBoxToggle(sender: PhoneContactCell) {
        if let selectedIndexPath = phoneContactTableView.indexPath(for: sender)
        {
            //var isChecked=todos[selectedIndexPath.row].isMarked
            todos[selectedIndexPath.row].isMarked = !todos[selectedIndexPath.row].isMarked
            //isChecked=todos[selectedIndexPath.row].isMarked
            phoneContactTableView.reloadRows(at: [selectedIndexPath], with: .automatic)
        }
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todos.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell=phoneContactTableView.dequeueReusableCell(withIdentifier: "phoneContactCellID", for: indexPath) as! PhoneContactCell
        cell.delegate=self
        cell.nameLabel.text=todos[indexPath.row].givenName+" "+todos[indexPath.row].familyName
        cell.checkBoxButton.isSelected=todos[indexPath.row].isMarked
        return cell
    }
}
