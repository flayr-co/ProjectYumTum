//
//  AdminPanelView.swift
//  ProjectYumTum
//
//  Created by Jake Meissner on 6/10/26.
//

import SwiftUI
import PhotosUI

struct AdminPanelView: View {
    @Environment(RestaurantDataStore.self) private var dataStore
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var restaurantName = ""
    @State private var restaurantDescription = ""
    @State private var isVerified = false
    
    @State private var menuItems: [MenuItem] = []
    @State private var showingAddMenuItem = false
    
    var themePink: Color {
        colorScheme == .dark ? Color(red: 0.95, green: 0.5, blue: 0.6) : Color(red: 0.85, green: 0.3, blue: 0.4)
    }
    
    var themeTan: Color {
        colorScheme == .dark ? Color(red: 0.12, green: 0.10, blue: 0.08) : Color(red: 0.97, green: 0.93, blue: 0.89)
    }
    
    var rowBackground: Color {
        colorScheme == .dark ? Color(red: 0.18, green: 0.16, blue: 0.14) : .white
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Restaurant Details") {
                    TextField("Restaurant Name", text: $restaurantName)
                    TextField("Description", text: $restaurantDescription, axis: .vertical)
                        .lineLimit(3...6)
                    Toggle("Verified Status", isOn: $isVerified)
                        .tint(themePink)
                }
                .listRowBackground(rowBackground)
                
                Section("Menu Items") {
                    ForEach(menuItems) { item in
                        HStack(spacing: 12) {
                            if let data = item.imageData, let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 50, height: 50)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            } else {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(themeTan)
                                    .frame(width: 50, height: 50)
                                    .overlay {
                                        Image(systemName: "photo")
                                            .foregroundStyle(themePink.opacity(0.6))
                                    }
                            }
                            
                            VStack(alignment: .leading) {
                                Text(item.name)
                                    .font(.headline)
                                Text(String(format: "$%.2f", item.price))
                                    .font(.subheadline)
                                    .foregroundStyle(themePink)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        menuItems.remove(atOffsets: indexSet)
                    }
                    
                    Button(action: { showingAddMenuItem = true }) {
                        Label("Add Menu Item", systemImage: "plus.circle.fill")
                            .foregroundStyle(themePink)
                    }
                }
                .listRowBackground(rowBackground)
                
                Section {
                    Button(action: saveRestaurant) {
                        Text("Save Restaurant")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .foregroundStyle(colorScheme == .dark ? .black : .white)
                            .padding()
                            .background(themePink)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(restaurantName.isEmpty)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
            }
            .scrollContentBackground(.hidden)
            .background(themeTan.ignoresSafeArea())
            .navigationTitle("Admin Setup")
            .sheet(isPresented: $showingAddMenuItem) {
                AddMenuItemSheet(menuItems: $menuItems)
            }
        }
    }
    
    private func saveRestaurant() {
        Task {
            await dataStore.addRestaurant(
                name: restaurantName,
                description: restaurantDescription,
                isVerified: isVerified,
                menuItems: menuItems
            )
            
            // Reset form state after submission
            restaurantName = ""
            restaurantDescription = ""
            isVerified = false
            menuItems = []
        }
    }
}

// MARK: - Subview for Adding Items
struct AddMenuItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Binding var menuItems: [MenuItem]
    
    var themePink: Color {
        colorScheme == .dark ? Color(red: 0.95, green: 0.5, blue: 0.6) : Color(red: 0.85, green: 0.3, blue: 0.4)
    }
    
    var themeTan: Color {
        colorScheme == .dark ? Color(red: 0.12, green: 0.10, blue: 0.08) : Color(red: 0.97, green: 0.93, blue: 0.89)
    }
    
    var rowBackground: Color {
        colorScheme == .dark ? Color(red: 0.18, green: 0.16, blue: 0.14) : .white
    }
    
    @State private var itemName = ""
    @State private var itemDescription = ""
    @State private var itemPrice: Double?
    
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedImageData: Data?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Item Details") {
                    TextField("Name", text: $itemName)
                    TextField("Description", text: $itemDescription, axis: .vertical)
                        .lineLimit(2...4)
                    TextField("Price", value: $itemPrice, format: .currency(code: "USD"))
                        .keyboardType(.decimalPad)
                }
                .listRowBackground(rowBackground)
                
                Section("Item Image") {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                        if let selectedImageData, let uiImage = UIImage(data: selectedImageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(height: 180)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        } else {
                            ContentUnavailableView("No Image", systemImage: "photo.badge.plus", description: Text("Tap to select a photo"))
                                .frame(height: 180)
                                .background(colorScheme == .dark ? Color(red: 0.18, green: 0.16, blue: 0.14) : .secondary.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                    .tint(themePink)
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }
            .scrollContentBackground(.hidden)
            .background(themeTan.ignoresSafeArea())
            .navigationTitle("New Menu Item")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(themePink)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { addItem() }
                        .disabled(itemName.isEmpty || itemPrice == nil)
                        .foregroundStyle(themePink)
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        selectedImageData = data
                    }
                }
            }
        }
    }
    
    private func addItem() {
        let newItem = MenuItem(
            name: itemName,
            description: itemDescription,
            price: itemPrice ?? 0.0,
            imageData: selectedImageData
        )
        menuItems.append(newItem)
        dismiss()
    }
}
