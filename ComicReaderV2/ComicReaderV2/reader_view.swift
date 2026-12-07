//
//  SwiftUIView.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI
import CoreData

struct reader_view: View { //reader screen
    
    private let view_context = PersistenceController.shared.container.viewContext // db connection
    
    var comic:Comic // reference to comic thats passed in from dashboard
    
    @State private var current_page: Int16 = 0 // page on screen thats why state is mentioned
    
    
    // ###### FUNCTIONS
    
    
    private func load_page() {            //ref to loadStudent
        current_page = comic.last_page  //copy saved pages onto screen
    }
    
    
    private func save_page() {   // copies page back into the comic then saves to disk ( ref to add comic )
        comic.last_page = current_page
        do {
            try view_context.save()
        } catch {
            print("Failed to save page: \(error)" )
        }
    }
    
    
    private func previous_page() {  // back one page
        if current_page > 0 {      // edge case incase someone tries to go back past 0
            current_page -= 1
            save_page()
        }
    }
    
    
    private func next_page() {  // forward one page
        current_page += 1
        save_page()
    }
    
    
    var body: some View { // shows whats on screen
        VStack(spacing:20) {      // stack top to bottom
            Text(comic.title ?? "Untitled")    // says either the title or defaults to untitled
                .font(.headline)
            Text("Page \(current_page + 1)")  // shows page, +1 so it starts at 1 not zero
            HStack {
                Button(action: { previous_page()  }) {
                    Text("Prev")
                }
                .disabled(current_page == 0)  // if page is 0 dont even turn the button on
                Spacer()
                Button(action: {next_page()  })  {
                    Text("Next")
                    
                }
            }
            .padding()
            .navigationTitle("Reader")
            .onAppear() {   // load save page on screen open (ref to load comics() )
                load_page()
            }

            
        }
    }
}
