//
//  LoginScreenViewController.swift
//  Grapevine
//
//  Created by Udai Goyal on 15/04/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit
import Photos
import CoreLocation
import Contacts

@available(iOS 13.0, *)
class ViewController: UIViewController, CLLocationManagerDelegate,UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    let location=CLLocationManager()
    var Latitude=""
    var Longitude=""
    let backgroundimageview = UIImageView()
    let contactsStore = CNContactStore()
    
    
    
    @IBOutlet weak var btnChangeNo: UIButton!
    var timer: Timer!
    var timer1: Timer!
    var resendCount = 30
    
    let  preferences = UserDefaults.standard
    
    @IBOutlet weak var lblFlag: UITextField!
    @IBOutlet weak var imgview: UIImageView!
    
    @IBOutlet weak var btnSendOTP: UIButton!
    
    @IBOutlet weak var pinView: PinView!
    @IBOutlet weak var viewNumber: UIView!
    @IBOutlet weak var viewOtp: UIView!
    @IBOutlet weak var viewLogin: UIView!
    @IBOutlet weak var lblSubTitle: UILabel!
    @IBOutlet weak var lblTitle: UILabel!
    @IBOutlet weak var txtPhoneNumber: UITextField!
    @IBOutlet weak var lblCountryCode: UILabel!
    var countriesPickerVcObj = CountriesViewController()
    var selectedCountry:CountryModel?
    let suiteName = "group.com.OxyzenHomes.Grapevine.ShareExtentsion"
    let redDefaultKey = "RedColorImage"
    
    //MARK: View Life Cycle Method
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
//        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(dismissKeyBord))
//        view.addGestureRecognizer(tap)
        
        let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(ViewController.dismissKeyBoard))
        view.addGestureRecognizer(tap)
        
        let UserSignUp = preferences.string(forKey: "UserSignUp");
        self.btnChangeNo.isHidden = true
        if (UserSignUp == "LoggedIn") {
            
            if let prefs = UserDefaults(suiteName: suiteName) {
                let TestGrapevine = prefs.object(forKey: "TestGrapevine")
                if let imageData = prefs.object(forKey: redDefaultKey) as? Data {
                    let data = imageData
                }
            }
            
            let storyBoard : UIStoryboard = UIStoryboard(name: "Main", bundle:nil)
            let nextViewController = storyBoard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
            
//            nextViewController.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
//            nextViewController.modalPresentationStyle = .overCurrentContext
            self.present(nextViewController, animated:true, completion:nil)
        }
        else{
            viewLogin.layer.cornerRadius = 10
            viewLogin.clipsToBounds  = true
            btnSendOTP.layer.cornerRadius = btnSendOTP.frame.size.height / 2
            btnSendOTP.clipsToBounds = true
            
            viewNumber.layer.cornerRadius =  viewNumber.frame.size.height / 2
            viewNumber.clipsToBounds  = true
            viewNumber.layer.borderColor = UIColor.blue.cgColor
            viewNumber.layer.borderWidth = 0.2
            
            setupCountryPicker()
            setUpOTPView()
            selectedCountry?.countryCode!="+91"
            selectedCountry?.countryName! = "India"
            selectedCountry?.countryShortName!="IN"
            selectedCountry?.flag!="🇮🇳"
            self.lblFlag.text="🇮🇳"
            
            self.lblCountryCode.text = "+91"
//            txtPhoneNumber.delegate = self
//            txtPhoneNumber.becomeFirstResponder()
//            txtPhoneNumber.allowsEditingTextAttributes = true
        }
        
        
         NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
          NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)


        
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
        
//        self.requestAccess(completionHandler: { (permission) in
//                       print("The user said \(permission)")
//                   })
        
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
//            nextViewController.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)
//            nextViewController.modalPresentationStyle = .overCurrentContext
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
   
    @objc func keyboardWillShow(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            if self.view.frame.origin.y == 0 {
                self.view.frame.origin.y -= keyboardSize.height
            }
        }
    }

    @IBAction func btnChangeNumber(_ sender: Any) {
        self.pinView.clearOTP()
        //self.showAlertMessage("OTP Verified Successfully")

        self.lblTitle.text = "Login"
        self.lblSubTitle.text = "Enter your mobile number to receive a verification code"
        self.btnSendOTP.setTitle("Send OTP", for: .normal)

        self.viewOtp.isHidden = true
        self.btnChangeNo.isHidden = true
        self.viewNumber.isHidden = false

        self.txtPhoneNumber.text = ""
        self.imgview.image = UIImage.init(named: "registration")
        
        preferences.set("", forKey: "UserSignUp")
        
        resendCount = 30
        self.timer1.invalidate()
        self.btnSendOTP.isEnabled = true
    }
    @objc func keyboardWillHide(notification: NSNotification) {
        if self.view.frame.origin.y != 0 {
            self.view.frame.origin.y = 0
        }
    }
    
    override func viewDidLayoutSubviews() {
        viewLogin.layer.masksToBounds = false
        viewLogin.layer.shadowColor = UIColor.gray.cgColor
        viewLogin.layer.shadowOffset = CGSize(width: 0, height: 5)
        viewLogin.layer.shadowOpacity = 0.35
        viewLogin.layer.shadowPath = UIBezierPath(roundedRect: viewLogin.bounds, cornerRadius: viewLogin.layer.cornerRadius).cgPath
    }
    
    @objc func dismissKeyBoard(){
        self.view.endEditing(true)
    }
     ///- setup for country code list
    func setupCountryPicker(){
        self.countriesPickerVcObj = CountriesViewController()
        self.countriesPickerVcObj.delegate = self
        if let info = countriesPickerVcObj.getCountryAndName() {
            selectedCountry = info
            self.lblFlag.text = info.flag!
            self.lblCountryCode.text = info.countryCode!
        }
    }
    
     ///- Config OTP view
    func setUpOTPView(){
       var config:PinConfig!     = PinConfig()
         config.otpLength          = .six
         config.dotColor           = .black
         config.lineColor          = #colorLiteral(red: 0.8265652657, green: 0.8502194881, blue: 0.9000532627, alpha: 1)
         config.spacing            = 30
         config.isSecureTextEntry  = true
         config.showPlaceHolder    = true
        
        pinView.config = config
        pinView.setUpView()
        //Delegate for validate text
        txtPhoneNumber.delegate = self
        txtPhoneNumber.becomeFirstResponder()
      
    }
    @IBAction func dismiss(_ sender: Any) {
        self.resignFirstResponder()
    }
    
    
    ///- Enter only specify code in text fields
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
    
        ///- For Phone number validation
        if textField == txtPhoneNumber {
            let aSet = NSCharacterSet(charactersIn:"0123456789").inverted
            let compSepByCharInSet = string.components(separatedBy: aSet)
            let numberFiltered = compSepByCharInSet.joined(separator: "")
            return string == numberFiltered
        }
        else{
            return true
        }
    }
   
    ///-  submit OTP to server
    func validateOtpAndVerifyViaServer(){
        var otpCode:String = ""
        do {
            otpCode = try self.pinView.getOTP()
            print("Enter OTP is:\(otpCode)")
            let OTP = preferences.string(forKey: "userOTP");
            HelperClass.showActivityIndicatory(uiView: self.view)
            if(OTP == otpCode){
                
                let storyBoard : UIStoryboard = UIStoryboard(name: "Main", bundle:nil)
                let nextViewController = storyBoard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
                
                
                DispatchQueue.main.async {
                    self.present(nextViewController, animated:true, completion:nil)
                }
//                let sb : UIStoryboard = UIStoryboard(name: "Main", bundle: nil)
//
//                    let vc = sb.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
//
//                vc.modalPresentationStyle = .fullScreen
//                self.present(vc, animated: true, completion: nil)
                
                HelperClass.hideActivityIndicator(uiView: self.view)
                self.pinView.clearOTP()
                //self.showAlertMessage("OTP Verified Successfully")

                self.lblTitle.text = "Login"
                self.lblSubTitle.text = "Enter your mobile number to receive a verification code"
                self.btnSendOTP.setTitle("Send OTP", for: .normal)

                self.viewOtp.isHidden = true
                self.btnChangeNo.isHidden = true
                self.viewNumber.isHidden = false

                self.txtPhoneNumber.text = ""
                self.imgview.image = UIImage.init(named: "registration")
                
                print("Logged In");
                preferences.set("LoggedIn", forKey: "UserSignUp")
                
                
                //vc.navigationController?.popViewController(animated: true)
//                let storyBoard : UIStoryboard = UIStoryboard(name: "Main", bundle:nil)
//                let nextViewController = storyBoard.instantiateViewController(withIdentifier: "HomePage") as! HomePageViewController
//                self.present(nextViewController, animated:true, completion:nil)
               
                //self.dismiss(animated: true, completion: nil)
            
                
            }
//            FirebaseAuthenticate.firSharedInstance.verifyOTP(otpCode: otpCode, onSuccess: { (useraData, isVerified) in
//
//                HelperClass.hideActivityIndicator(uiView: self.view)
//                self.showAlertMessage("OTP Verified Successfully")
//
//                self.lblTitle.text = "Login"
//                self.lblSubTitle.text = "Enter your mobile number to receive a verification code"
//                self.btnSendOTP.setTitle("Send OTP", for: .normal)
//
//                self.viewOtp.isHidden = true
//                self.viewNumber.isHidden = false
//
//                self.txtPhoneNumber.text = ""
//                self.imgview.image = UIImage.init(named: "registration")
//
//            }) { (error, isvalid) in
//                HelperClass.hideActivityIndicator(uiView: self.view)
//                self.showAlertMessage(error.localizedDescription)
//            }
        } catch OTPError.inCompleteOTPEntry {
            self.showAlertMessage(OTPError.inCompleteOTPEntry.localizedDescription)
            print("Incomplete OTP Entry valid error")
        } catch let error {
            print(error.localizedDescription)
        }
    }
    
    override func dismiss(animated flag: Bool, completion: (() -> Void)?)
    {
        if self.presentedViewController != nil {
            super.dismiss(animated: flag, completion: completion)
        }
    }
    
    /// - Resend OTP
    @IBAction func btnResend(_ sender : UIButton){
        self.dismissKeyBoard()
        pinView.clearOTP()
        ValidationManager.sharedInstance.validateContryAndPhoneNumber(contryCode: selectedCountry?.countryCode! ?? "", phoneNumber: txtPhoneNumber.text!) { (istrue, message) in
//            FirebaseAuthenticate.firSharedInstance.sendOtpAfterValidatePhonenumber(view: self.view, phoneNowithCountryCode: message) { (isResend, message) in
//                if isResend  {
//                    //show alert resend otp sucess
//                    }else {
//                    //show alert resend otp faild
//                }
//            }
        }
    }
    
    @IBAction func btnSendOTP(_ sender: Any) {
        self.dismissKeyBoard()
        if btnSendOTP.titleLabel?.text == "Send OTP" || btnSendOTP.titleLabel?.text == "Re-Send OTP" {
            ValidationManager.sharedInstance.validateContryAndPhoneNumber(contryCode: selectedCountry?.countryCode! ?? "", phoneNumber: txtPhoneNumber.text!) { (isValidDetails, message) in
                if isValidDetails {
                    
                    WebRequest.SendOTP(Mobile: message,preferences: self.preferences){ (isSucess) in
                                                if isSucess {
                                                    DispatchQueue.main.async{
                                                        self.preferences.set(message, forKey: "UserMobile")
                                                        self.viewOtp.isHidden = false
                                                        self.btnChangeNo.isHidden = false
                                                        self.viewNumber.isHidden = true
                                                        //self.btnSendOTP.setTitle("Verify", for: .normal)
                                                        self.lblTitle.text = "Verification"
                                                        self.imgview.image = UIImage.init(named: "verification")
                                                        self.preferences.set("Not Verified", forKey: "IsVerified")
                                                        self.lblSubTitle.text = "Enter 6 digit number that was sent to " + "\(self.selectedCountry?.countryCode ?? "+91")" + "\(self.txtPhoneNumber.text ?? "")"
                                                        self.pinView.textFields[0].becomeFirstResponder()
                                                        self.resendCount = 30
                                                        self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.chkVerification), userInfo: nil, repeats: true)
                                                        
                                                        self.timer1 = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateCounter), userInfo: nil, repeats: true)
                                                    }
                                                   
                                                }else {
                                                    self.showAlertMessage(message)
                                                }
                    }
                    //Send OTP to given number
//                    FirebaseAuthenticate.firSharedInstance.sendOtpAfterValidatePhonenumber(view: self.view, phoneNowithCountryCode: message) { (isSucess, message) in
//                        if isSucess {
//
//                            self.viewOtp.isHidden = false
//                            self.viewNumber.isHidden = true
//                            self.btnSendOTP.setTitle("Verify", for: .normal)
//                            self.lblTitle.text = "Verification"
//                            self.imgview.image = UIImage.init(named: "verification")
//                            self.lblSubTitle.text = "Enter A 6 digit number that was sent to " + "\(self.selectedCountry?.countryCode ?? "+91")" + "\(self.txtPhoneNumber.text ?? "")"
//                            self.pinView.textFields[0].becomeFirstResponder()
//                        }else {
//                            self.showAlertMessage(message)
//                        }
//                    }
                } else{
                    self.showAlertMessage(message)
                }
            }
        }else{
            validateOtpAndVerifyViaServer()
        }
    }
   
    @objc func chkVerification(){
        var IsVerified: String = preferences.string( forKey: "IsVerified") ?? ""
        if IsVerified == "Verified"{
            self.timer.invalidate()
            validateOtpAndVerifyViaServer()
        }
    }
    
    
    @objc func updateCounter() {
        //example functionality
        
        if resendCount > 0 {
            var otp: String = ""
            if resendCount < 10{
                otp = "0" + String(resendCount)
            }
            else{
                otp = String(resendCount)
            }
            self.btnSendOTP.setTitle("00:\(otp)", for: .normal)
            self.btnSendOTP.isEnabled = false
            resendCount -= 1
        }
        else{
            resendCount = 30
            self.timer1.invalidate()
            self.btnSendOTP.setTitle("Re-Send OTP", for: .normal)
            self.btnSendOTP.isEnabled = true
        }
    }
    
    @IBAction func btnCancelOTP(_ sender: Any) {
        self.btnSendOTP.setTitle("Send OTP", for: .normal)
        self.txtPhoneNumber.text = ""
        self.lblSubTitle.text = "Please enter your mobile no with country code to receive OTP."
        self.txtPhoneNumber.becomeFirstResponder()
    }
   
    @IBAction func btnCountryPicker(_ sender: UIButton) {
        DispatchQueue.main.async {
            CountriesViewController.show(countriesViewController: self.countriesPickerVcObj, toVar: self)
        }
    }
   
    ///- show alert message
       func showAlertMessage(_ message : String){
           let alert = UIAlertController(title: "", message: message, preferredStyle: .alert)
           let ok = UIAlertAction(title: "OK", style: .default) { (action) in
               self.pinView.clearOTP()
           }
           alert.addAction(ok)
           self.present(alert, animated: true, completion: nil)
       }

}

@available(iOS 13.0, *)
extension ViewController : UITextFieldDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        return true
    }
///- open country picker
//    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
//        if textField == self.txtCountryField {
//            DispatchQueue.main.async {
//                CountriesViewController.show(countriesViewController: self.countriesPickerVcObj, toVar: self)
//            }
//            return false
//        }
//        return true
//    }
}

///Country code picker delegate
@available(iOS 13.0, *)
extension ViewController: CountriesViewControllerDelegate {
    
    func countriesViewController(_ countriesViewController: CountriesViewController, didSelectCountry country: Country) {
        if let info = self.countriesPickerVcObj.getCountryAndName(country.countryCode) {
            selectedCountry = info
            lblCountryCode.text = info.countryCode!
            lblFlag.text = info.flag
        }
    }
}



