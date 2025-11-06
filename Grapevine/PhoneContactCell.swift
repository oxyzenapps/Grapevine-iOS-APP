//
//  PhoneContactCell.swift
//  Grapevine
//
//  Created by Udai Goyal on 06/03/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit

protocol ListTableViewCellDelegate: class{
    func checkBoxToggle(sender: PhoneContactCell)
}

class PhoneContactCell: UITableViewCell {

    weak var delegate:ListTableViewCellDelegate?
    @IBOutlet weak var checkBoxButton: UIButton!

    @IBOutlet weak var nameLabel: UILabel!
    
    @IBAction func checkToggle(_ sender: Any) {
        delegate?.checkBoxToggle(sender: self)
    }
}

struct Todo{
    var title:String
    var isMarked:Bool
}
