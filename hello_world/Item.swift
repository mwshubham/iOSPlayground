//
//  Item.swift
//  hello_world
//
//  Created by Shubham A on 12/12/26.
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
