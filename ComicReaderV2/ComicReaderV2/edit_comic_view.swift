//
//  edit_comic_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI
import CoreData // passes comic class and context
import UniformTypeIdentifiers

struct edit_comic_view: View {
    
    private let view_context = PersistenceController.shared.container.viewContext  // connection to DB
    
    @State private var title_text = "" // holds whats typed
    
    @State private var saved_message = "" //this will flip to saved after a save

    @State private var show_picker = false
    // @State private var picked_url: URL? = nil

    
// ##### FUNCTION SAVE COMIC
    private func save_comic() {
        let new_comic = Comic(context: view_context) // like creating an object before writing to a file
        new_comic.title = title_text
        
        new_comic.date_added = Date()
        
        new_comic.last_page = 0
        
        new_comic.book_type = "images"
        
        new_comic.folder_id = "" //fills in the columns for the entity Comic, toodols renamed file_name to folder_id
        
        do {
            try view_context.save() // this actually writes it to database
            saved_message = "Saved"
        } catch { // if it can't throw error but DONT crash
            print("Failed to save comic: \(error)")
        }
    }
    
    
// #### WHATS ON SCREEN
    var body: some View {
        VStack(alignment: .leading, spacing:20) { // aligns text to left side with 20p space
            
            Text("Title")
                .font(.headline)// bold label
            
            TextField("Enter title", text: $title_text)//typing box that is linked to title text ($)
                .textFieldStyle(RoundedBorderTextFieldStyle())// rounded box to make it look nice
            
            Button(action: { save_comic() }) { Text("Save") } // button , first what does, second looks like
                .disabled(title_text.isEmpty || saved_message == "Saved") //greys out box if empty or saved
            
            // picker button
            Button(action: {
                show_picker = true
            }) {
                Text("Add Comic")
            }

            Text(saved_message) // empty until saved
            .foregroundColor(.secondary) // gray text, for less important, like a status message
            
            Spacer() // pushes everything to top
        }
        .padding()// adds spacing around edges (think css)
        .navigationTitle("Add Comic")// adds at top 
        
        // file importer shown when show picker enabled, allowing cbz and pdf add by ethan Chien
        .fileImporter(isPresented: $show_picker, allowedContentTypes: [UTType(filenameExtension: "cbz")!, .pdf], allowsMultipleSelection: false)  {
            result in
            switch result {
                case .success(let urls):
                    guard let url = urls.first else {
                        // option to put error message here if needs one.    
                        return
                    }
                    switch url.pathExtension.lowercased() {
                        case "cbz":
                            // todo: extract_cbz
                            break
                        case "pdf":
                            // todo: pdf
                            break
                        default:
                            preconditionFailure("picker allowed \(url.pathExtension)")
                    }
                case .failure(let error):
                    print(error.localizedDescription)
            }
        }
        }
    }

