//
//  RestaurantModels.swift
//  ProjectYumTum
//
//  Created by Jake Meissner on 6/10/26.
//

import Foundation
import Observation
import FirebaseFirestore

@Observable
class RestaurantDataStore {
    var restaurants: [Restaurant] = []
    private let db = Firestore.firestore()
    
    @MainActor
    func fetchRestaurants() async {
        do {
            let snapshot = try await db.collection("restaurants").getDocuments()
            var fetchedRestaurants: [Restaurant] = []
            
            for document in snapshot.documents {
                if var restaurant = try? document.data(as: Restaurant.self) {
                    // Fetch the menuItems subcollection for each restaurant
                    let menuSnapshot = try await db.collection("restaurants").document(document.documentID).collection("menuItems").getDocuments()
                    let menuItems = menuSnapshot.documents.compactMap { try? $0.data(as: MenuItem.self) }
                    
                    restaurant.menuItems = menuItems
                    fetchedRestaurants.append(restaurant)
                }
            }
            
            self.restaurants = fetchedRestaurants
        } catch {
            print("Error fetching restaurants: \(error)")
        }
    }
    
    @MainActor
    func addRestaurant(name: String, description: String, isVerified: Bool, menuItems: [MenuItem]) async {
        do {
            let newRestaurant = Restaurant(name: name, description: description, isVerified: isVerified, rating: 0.0)
            let docRef = try db.collection("restaurants").addDocument(from: newRestaurant)
            
            // Add each menu item to the restaurant's subcollection
            for item in menuItems {
                let _ = try docRef.collection("menuItems").addDocument(from: item)
                // Note: Image upload to Firebase Storage will be implemented here later
            }
            
            // Refresh the UI with the new database state
            await fetchRestaurants()
        } catch {
            print("Error saving restaurant to Firestore: \(error)")
        }
    }
}

struct Restaurant: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var name: String
    var description: String
    var isVerified: Bool
    var rating: Double
    var menuItems: [MenuItem] = [] // Excluded from root document encoding
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, isVerified, rating
    }
    
    init(id: String? = nil, name: String, description: String, isVerified: Bool, rating: Double, menuItems: [MenuItem] = []) {
        self.id = id
        self.name = name
        self.description = description
        self.isVerified = isVerified
        self.rating = rating
        self.menuItems = menuItems
    }
}

struct MenuItem: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var name: String
    var description: String
    var price: Double
    var imageURL: String? // For Firebase Storage integration later
    
    var imageData: Data? // Transient UI property, excluded from database
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, price, imageURL
    }
    
    init(id: String? = nil, name: String, description: String, price: Double, imageURL: String? = nil, imageData: Data? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.imageURL = imageURL
        self.imageData = imageData
    }
}

struct Review: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var restaurantId: String
    var authorName: String
    var text: String
    var rating: Int
}
