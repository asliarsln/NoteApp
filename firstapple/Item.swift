//
//  Item.swift
//  firstapple
//
//  Created by Aslı Arslan on 19/4/26.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
