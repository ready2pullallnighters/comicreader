//
//  ComicReaderV2App.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI
import CoreData

@main
struct ComicReaderV2App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
