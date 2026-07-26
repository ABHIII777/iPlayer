//
//  iPlayerApp.swift
//  iPlayer
//
//  Created by Abhi Patel on 26/07/26.
//

import SwiftUI
import CoreData

@main
struct iPlayerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
