//
//  ShareContactViewCell.swift
//  Grapevine
//
//  Created by Udai Goyal on 11/03/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit

protocol ListShareContactViewCellDelegate: class{
    func checkBoxToggle(sender: PhoneContactCell)
}

class ShareContactViewCell: UITableViewCell {

        weak var delegate:ListShareContactViewCellDelegate?
        
    @IBOutlet weak var contactName: UILabel!
}

    struct ShareContactTodo{
        var title:String
        var isMarked:Bool
    }
