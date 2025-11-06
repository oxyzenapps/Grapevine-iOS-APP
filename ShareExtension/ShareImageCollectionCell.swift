//
//  ShareImageCollectionCell.swift
//  ShareExtension
//
//  Created by Udai Goyal on 18/05/22.
//  Copyright © 2022 InventiveITServices. All rights reserved.
//


import UIKit

class ShareImageCollectionCell: UITableViewCell {
//    @IBOutlet var titleLabel: UILabel!
//    @IBOutlet var subtitleLabel: UILabel!
//    @IBOutlet var thumbnailImageView: UIImageView!
    
    @IBOutlet var subtitleLabel: UILabel!
    @IBOutlet var titleLabel: UILabel!
    @IBOutlet var thumbnailImageView: UIImageView!
    //@IBOutlet weak var titleLabel: UILabel!
    //@IBOutlet weak var subtitleLable: UILabel!
    //@IBOutlet weak var thumbnailImageView: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    func configure(with preview: Preview) {
        titleLabel.text = preview.displayName
        subtitleLabel.text = preview.formattedFileName
        
        if let thumb = preview.thumbnail {
            thumbnailImageView.image = thumb
        }
    }

}

//class ShareImageCollectionCell: UICollectionViewCell {
//
//    @IBOutlet weak var imageView: UIImageView!
//
//    func configure(image: UIImage) {
//        self.imageView.image = image
//    }
//}
