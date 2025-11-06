//
//  OutlineItem.swift
//  test
//
//  Created by Dzmitry Antonenka on 24/04/21.
//

import Foundation

class OutlineItem: Hashable {
    let title: String
    var subitems: [OutlineItem]
    var fileType: String
    var fileId: String
    var FileSize: Int

    init(title: String,
         subitems: [OutlineItem] = [],fileType: String,fileId: String,FileSize: Int) {
        self.title = title
        self.subitems = subitems
        self.fileId = fileId
        self.fileType = fileType
        self.FileSize = FileSize
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(identifier)
    }
    static func == (lhs: OutlineItem, rhs: OutlineItem) -> Bool {
        return lhs.identifier == rhs.identifier
    }
    private let identifier = UUID()
}

extension OutlineItem: CustomStringConvertible {
    var description: String {
        return "\(title)"
    }
}
