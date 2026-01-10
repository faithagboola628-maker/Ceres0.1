//
//  InventoryItem.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//

import SwiftUI

struct InventoryItem: Identifiable, Codable {
    let id = UUID()
    var name: String
    var quantity: String
    var expirationDate: Date?
    var purchasePrice: Double?
    var category: String
}
//data stuct for an inventory item
//CONSIDER: making it a ingretident
