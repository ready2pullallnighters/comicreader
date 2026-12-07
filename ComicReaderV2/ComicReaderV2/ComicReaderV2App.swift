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
        WindowGroup { // this is landing page
            NavigationStack { //gives us back and forth ability
                title_view() //assignment of first screen
            }
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .task { load_samples(context: persistenceController.container.viewContext ) }
        }
    }
}
