//
//  ImageCollectionCell.swift
//  Grapevine
//
//  Created by Udai Goyal on 18/05/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//

import UIKit

struct CellModel {
    var image: UIImage
}

class ImageCollectionCell: UICollectionViewCell {
    
    @IBOutlet weak var imgView: UIImageView!
    
    var item: CellModel? {
        didSet {
            self.configure(item)
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    func configure(_ item: CellModel?) {
        if let model = item {
            self.imgView.image = model.image
        }
    }
    
}
