//
//  GroceryItem.swift
//  Ceres0.1
//
//  Created by Faith Agboola on 9/18/25.
//
import Foundation

struct GroceryItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var quantity: String
    var category: String
    var isCompleted: Bool = false
    var estimatedPrice: Double?
}

//data struct for gocery items
//CONSIDER: making it just ingredite?
