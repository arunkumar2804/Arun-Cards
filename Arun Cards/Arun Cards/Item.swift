//
//  Item.swift
//  Arun Cards
//
//  Created by Arun Kumar on 19/05/26.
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
