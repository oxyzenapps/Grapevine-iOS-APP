//
//  ShareContactViewController.swift
//  Grapevine
//
//  Created by Udai Goyal on 11/03/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit

class ShareContactViewController: UIViewController {
var myIndex=0
    var todos=[PhoneContact]()
    let  preferences = UserDefaults.standard
    @IBOutlet weak var ShareContactTableView: UITableView!
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor=UIColor.black.withAlphaComponent(0.8)
        self.showAnimate()
        self.ShareContactTableView.delegate = self
            self.ShareContactTableView.dataSource = self
       
        // Do any additional setup after loading the view.
    }
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    func showAnimate(){
        self.view.transform=CGAffineTransform(scaleX: 1.3, y: 1.3)
        self.view.alpha=0.0
        UIView.animate(withDuration: 0.25, animations: {
            self.view.alpha=1.0
            self.view.transform=CGAffineTransform(scaleX: 1.3, y: 1.3)
        });
        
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

}
extension ShareContactViewController: UITableViewDelegate, UITableViewDataSource{
   
    
//    func checkBoxToggle(sender: PhoneContactCell) {
//        if let selectedIndexPath = phoneContactTableView.indexPath(for: sender)
//        {
//            var isChecked=todos[selectedIndexPath.row].isMarked
//            todos[selectedIndexPath.row].isMarked = !todos[selectedIndexPath.row].isMarked
//            isChecked=todos[selectedIndexPath.row].isMarked
//            phoneContactTableView.reloadRows(at: [selectedIndexPath], with: .automatic)
//        }
//    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return todos.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell=ShareContactTableView.dequeueReusableCell(withIdentifier: "ShareContactCellID", for: indexPath) as! ShareContactViewCell
//        cell.delegate=self
        cell.contactName.text=todos[indexPath.row].givenName+" "+todos[indexPath.row].familyName
        //cell.checkBoxButton.isSelected=todos[indexPath.row].isMarked
        return cell
    }
   
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        myIndex=indexPath.row
        ShareContactTableView.deselectRow(at: indexPath, animated: true)
        
    }
}
