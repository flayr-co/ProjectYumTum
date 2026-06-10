//
//  ProjectYumTumApp.swift
//  ProjectYumTum
//
//  Created by Jake Meissner on 6/9/26.
//

import SwiftUI
import FirebaseCore

@main
struct ProjectYumTumApp: App {
    
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
