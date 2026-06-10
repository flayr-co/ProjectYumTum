//
//  ContentView.swift
//  ProjectYumTum
//
//  Created by Jake Meissner on 6/9/26.
//

import SwiftUI
import Observation

// MARK: - Main View
struct ContentView: View {
    @State private var dataStore = RestaurantDataStore()
    @Environment(\.colorScheme) private var colorScheme
    
    var themePink: Color {
        colorScheme == .dark ? Color(red: 0.95, green: 0.5, blue: 0.6) : Color(red: 0.85, green: 0.3, blue: 0.4)
    }
    
    var body: some View {
        TabView {
            DiscoverView(dataStore: dataStore)
                .tabItem {
                    Label("Discover", systemImage: "map")
                }
            
            AdminPanelView()
                .tabItem {
                    Label("Admin", systemImage: "gearshape.2.fill")
                }
            
            OwnerDashboardView()
                .tabItem {
                    Label("Manage", systemImage: "storefront")
                }
        }
        .environment(dataStore)
        .tint(themePink)
        .task {
            await dataStore.fetchRestaurants()
        }
    }
}

// MARK: - Helpers / Subviews
struct DiscoverView: View {
    var dataStore: RestaurantDataStore
    @Environment(\.colorScheme) private var colorScheme
    
    var themeTan: Color {
        colorScheme == .dark ? Color(red: 0.12, green: 0.10, blue: 0.08) : Color(red: 0.97, green: 0.93, blue: 0.89)
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(dataStore.restaurants) { restaurant in
                    NavigationLink(value: restaurant) {
                        RestaurantRowView(restaurant: restaurant)
                    }
                    .listRowBackground(colorScheme == .dark ? Color(red: 0.18, green: 0.16, blue: 0.14) : .white)
                }
            }
            .scrollContentBackground(.hidden)
            .background(themeTan.ignoresSafeArea())
            .navigationTitle("Hidden Gems")
            .navigationDestination(for: Restaurant.self) { restaurant in
                RestaurantDetailView(restaurant: restaurant)
            }
        }
    }
}

struct RestaurantRowView: View {
    let restaurant: Restaurant
    @Environment(\.colorScheme) private var colorScheme
    
    var themePink: Color {
        colorScheme == .dark ? Color(red: 0.95, green: 0.5, blue: 0.6) : Color(red: 0.85, green: 0.3, blue: 0.4)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(restaurant.name)
                    .font(.headline)
                if restaurant.isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(themePink)
                }
            }
            Text(String(format: "%.1f ⭐️", restaurant.rating))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct RestaurantDetailView: View {
    let restaurant: Restaurant
    @Environment(\.colorScheme) private var colorScheme
    
    var themePink: Color {
        colorScheme == .dark ? Color(red: 0.95, green: 0.5, blue: 0.6) : Color(red: 0.85, green: 0.3, blue: 0.4)
    }
    
    var themeTan: Color {
        colorScheme == .dark ? Color(red: 0.12, green: 0.10, blue: 0.08) : Color(red: 0.97, green: 0.93, blue: 0.89)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(restaurant.description)
                    .font(.body)
                
                if !restaurant.menuItems.isEmpty {
                    Divider()
                        .overlay(themePink.opacity(0.3))
                    
                    Text("Menu")
                        .font(.title2.bold())
                    
                    ForEach(restaurant.menuItems) { item in
                        HStack(alignment: .top, spacing: 12) {
                            if let data = item.imageData, let uiImage = UIImage(data: data) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 60, height: 60)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.name)
                                        .font(.headline)
                                    Spacer()
                                    Text(String(format: "$%.2f", item.price))
                                        .foregroundStyle(themePink)
                                        .fontWeight(.semibold)
                                }
                                
                                if !item.description.isEmpty {
                                    Text(item.description)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                Divider()
                    .overlay(themePink.opacity(0.3))
                
                Text("Reviews")
                    .font(.title2.bold())
                
                Text("No reviews yet. Be the first!")
                    .foregroundStyle(.secondary)
            }
            .padding()
        }
        .background(themeTan.ignoresSafeArea())
        .navigationTitle(restaurant.name)
#if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
#endif
    }
}

struct OwnerDashboardView: View {
    @Environment(\.colorScheme) private var colorScheme
    
    var themePink: Color {
        colorScheme == .dark ? Color(red: 0.95, green: 0.5, blue: 0.6) : Color(red: 0.85, green: 0.3, blue: 0.4)
    }
    
    var themeTan: Color {
        colorScheme == .dark ? Color(red: 0.12, green: 0.10, blue: 0.08) : Color(red: 0.97, green: 0.93, blue: 0.89)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                themeTan.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Image(systemName: "building.2.crop.circle")
                        .resizable()
                        .frame(width: 100, height: 100)
                        .foregroundStyle(themePink.opacity(0.7))
                    
                    Text("Claim or Manage Your Restaurant")
                        .font(.title2.bold())
                    
                    Button("Verify Restaurant") {
                        // Execute verification and backend routing logic here
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(themePink)
                    .foregroundStyle(colorScheme == .dark ? .black : .white)
                }
                .padding()
            }
            .navigationTitle("Owner Portal")
        }
    }
}

#Preview {
    ContentView()
}
