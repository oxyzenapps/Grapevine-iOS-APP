//
//  ViewController.swift
//  rental
//
//  Created by user142117 on 8/30/19.
//  Copyright © 2019 OxyzenHomes. All rights reserved.
//

import UIKit
import Photos
import CoreLocation
import Contacts

@available(iOS 13.0, *)
class View1Controller: UIViewController, CLLocationManagerDelegate,UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    let location=CLLocationManager()
    var Latitude=""
    var Longitude=""
    let backgroundimageview = UIImageView()
    let  preferences = UserDefaults.standard
    
    
    @IBOutlet var btnOTP: UIButton!
    @IBOutlet var txtOTP: UITextField!
    @IBOutlet var txtMobile: UITextField!
    let contactsStore = CNContactStore()
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // setBackground()
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(HomePageViewController.dismissKeyboard))
        view.addGestureRecognizer(tap)
        txtOTP.isHidden = true
        let UserSignUp = preferences.string(forKey: "UserSignUp");
        if (UserSignUp == "LoggedIn") {
            let storyBoard : UIStoryboard = UIStoryboard(name: "Main", bundle:nil)
            let nextViewController = storyBoard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
            self.present(nextViewController, animated:true, completion:nil)
        }
        else{
            setBackground()
            
            //txtOTP.isHidden = true
        }
        // Do any additional setup after loading the view, typically from a nib.
    }
    @objc func dismissKeyboard() {
        //Causes the view (or one of its embedded text fields) to resign the first responder status.
        view.endEditing(true)
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation] )  {
        
        guard let locationValue:CLLocationCoordinate2D=manager.location?.coordinate else{
            return
        }
        // self.dismiss(animated: true, completion: nil)
        //print("My Location =\(locationValue.latitude)\(locationValue.longitude)")
        preferences.set(locationValue.latitude, forKey: "Latitude")
        preferences.set(locationValue.longitude, forKey: "Longitude")
        //Latitude=String(locationValue.latitude)
        //Longitude=String (locationValue.longitude)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if AVCaptureDevice.authorizationStatus(for: AVMediaType.video) ==  AVAuthorizationStatus.authorized {
            // Already Authorized
        } else {
            AVCaptureDevice.requestAccess(for: AVMediaType.video, completionHandler: { (granted: Bool) -> Void in
                if granted == true {
                    // User granted
                } else {
                    // User rejected
                }
            })
        }
        
       
        
        PHPhotoLibrary.requestAuthorization { (PHAuthorizationStatus) in
            if PHAuthorizationStatus == .authorized {
                //  Permission Authorized
            } else if PHAuthorizationStatus == .restricted {
                //  Permission Restricted
            } else if PHAuthorizationStatus == .notDetermined {
                //  Permission Not Determined
            } else if PHAuthorizationStatus == .denied {
                //  Permission Denied
            }
        }
        
        self.requestAccess(completionHandler: { (permission) in
                       print("The user said \(permission)")
                   })
        
        let alertController = UIAlertController(title: "Warning", message: "Please enable location to find your near properties.", preferredStyle: .alert)
        let settingsAction = UIAlertAction(title: "Settings", style: .default) { (_) -> Void in
            guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                return
            }
            if UIApplication.shared.canOpenURL(settingsUrl) {
                UIApplication.shared.open(settingsUrl, completionHandler: { (success) in })
            }
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .default, handler: nil)
        alertController.addAction(cancelAction)
        alertController.addAction(settingsAction)
        self.location.requestAlwaysAuthorization()
        self.location.requestWhenInUseAuthorization()
        location.delegate=self
        location.desiredAccuracy=kCLLocationAccuracyNearestTenMeters
        location.startUpdatingLocation()
        //        if CLLocationManager.locationServicesEnabled(){
        //
        //            switch CLLocationManager.authorizationStatus() {
        //
        //            case .notDetermined:
        //                self.present(alertController, animated: true, completion: nil)
        //                print("No access")
        //            case .restricted:
        //                self.present(alertController, animated: true, completion: nil)
        //                print("No access")
        //            case .denied:
        //                self.present(alertController, animated: true, completion: nil)
        //                print("No access")
        //            case .authorizedAlways:
        //                //self.dismiss(animated: true, completion: nil)
        //                  print("access")
        //
        //            case .authorizedWhenInUse:
        //                //self.dismiss(animated: true, completion: nil)
        //
        //                print("Access")
        //            }
        //        } else {
        //            print("Location services are not enabled")
        //        }
        
        
        
        let UserSignUp = preferences.string(forKey: "UserSignUp");
        if (UserSignUp == "LoggedIn") {
            let storyBoard : UIStoryboard = UIStoryboard(name: "Main", bundle:nil)
            let nextViewController = storyBoard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
            self.present(nextViewController, animated:true, completion:nil)
        }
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
    @IBAction func btnSignIn(_ sender: Any) {
        let text = btnOTP.titleLabel?.text
        
        if(text?.elementsEqual("SEND OTP")==true)
        {
            if let MobileNo = txtMobile.text{
                if (MobileNo == ""){
                    let alertController = UIAlertController(title: "WARNING", message: "Please enter your mobile no.", preferredStyle: .alert)
                    
                    let cancelAction = UIAlertAction(title: "OK", style: .default, handler: nil)
                    alertController.addAction(cancelAction)
                    self.present(alertController, animated: true, completion: nil)
                }
                else if((txtMobile.text!.count)>10 || (txtMobile.text!.count)<10)
                {
                    let alertController = UIAlertController(title: "WARNING", message: "Invalid mobile no.", preferredStyle: .alert)
                    
                    let cancelAction = UIAlertAction(title: "CANCEL", style: .default, handler: nil)
                    alertController.addAction(cancelAction)
                    self.present(alertController, animated: true, completion: nil)
                }
                else if validate(value: MobileNo) == false{
                    let alertController = UIAlertController(title: "WARNING", message: "Invalid mobile no.", preferredStyle: .alert)
                    
                    let cancelAction = UIAlertAction(title: "CANCEL", style: .default, handler: nil)
                    alertController.addAction(cancelAction)
                    self.present(alertController, animated: true, completion: nil)
                }
                else{
                    preferences.set(MobileNo, forKey: "UserMobile")
                    SendOTP(Mobile : MobileNo)
                    
                    
                }
            }
            
            
        }
        else{
            let OTP = preferences.string(forKey: "userOTP");
            let userOTP=txtOTP.text;
            
            if(userOTP==OTP){
                print("Logged In");
                preferences.set("LoggedIn", forKey: "UserSignUp")
                let storyBoard : UIStoryboard = UIStoryboard(name: "Main", bundle:nil)
                let nextViewController = storyBoard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
                self.present(nextViewController, animated:true, completion:nil)
            }
        }
        
        
    }
    func validate(value: String) -> Bool {
        
        let phoneNumberRegex = "^[6-9]\\d{9}$"
        let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneNumberRegex)
        let isValidPhone = phoneTest.evaluate(with: value)
        print(isValidPhone)
        return isValidPhone
        
    }
    func SendOTP(Mobile: String){
        btnOTP.setTitle("Verify OTP", for: .normal)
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
                        self.preferences.set(OTP.replacingOccurrences(of: "\"", with: ""), forKey: "userOTP");
                        //self.txtOTP.text = OTP.replacingOccurrences(of: "\"", with: "");
                    }
                }
            })
            task.resume()
        }
        
        
        //txtOTP.text=OTP;
            txtOTP.isHidden = false
    }
    
    func setBackground(){
        view.addSubview(backgroundimageview)
        backgroundimageview.translatesAutoresizingMaskIntoConstraints = false;
        backgroundimageview.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        backgroundimageview.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        backgroundimageview.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        backgroundimageview.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        backgroundimageview.image = UIImage(named: "SplashImageRental2");
        txtOTP.isHidden = true
        view.sendSubviewToBack(backgroundimageview)
        return
}
}
