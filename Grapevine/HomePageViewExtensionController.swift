//
//  HomePageViewExtensionController.swift
//  Grapevine
//
//  Created by Udai Goyal on 14/04/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit

@available(iOS 13.0, *)
extension HomePageViewController {

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        guard
            let appID = Bundle.main.object(forInfoDictionaryKey: "FacebookAppID") as? String,
            appID != "com.OxyzenHomes.Grapevine"
        else {
            return presentAlert(
                title: "Invalid App Identifier",
                message: "Please enter your Facebook application identifier in your Info.plist. This can be found on the developer portal at developers.facebook.com"
            )
        }

//        guard
//            let urlTypes = Bundle.main.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: [String]]],
//            let scheme = urlTypes.first?["CFBundleURLSchemes"]?.first,
//            scheme != "fb1667707500189033"
//        else {
//            return presentAlert(
//                title: "Invalid URL Scheme",
//                message: "Please update the url scheme in your Info.plist with your Facebook application identifier to allow for the login flow to reopen this app"
//            )
//        }
    }

    func presentAlert(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        let dismissAction = UIAlertAction(title: "Dismiss", style: .default)
        alertController.addAction(dismissAction)

        present(alertController, animated: true)
    }

    func presentAlert(for error: Error) {
        let nsError = error as NSError

        guard let sdkMessage = nsError.userInfo["com.facebook.sdk:FBSDKErrorDeveloperMessageKey"] as? String
        else {
            preconditionFailure("Errors from the SDK should have a developer facing message")
        }

        presentAlert(title: "Sharing Error", message: sdkMessage)
    }

}
