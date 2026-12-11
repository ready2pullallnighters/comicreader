//
//  reader_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI
import CoreData
import PDFKit

struct reader_view: View { //reader screen
    
    private let view_context = PersistenceController.shared.container.viewContext // db connection
    
    var comic:Comic // reference to comic thats passed in from dashboard
    
    @State private var current_page: Int16 = 0 // page on screen thats why state is mentioned
    
    @State private var page_image: UIImage? = nil // either picture or nothing

    @State private var pdf_document: PDFDocument? = nil // opened once, only for pdf comics
    
    @State private var dark_reader = false // from settings black background if true
    
    @State private var large_text = false
    
    @State private var status: ReadingStatus = .reading // reading, on hold or finished
    
    private let dark_background = Color.black
    
    private let light_background = Color.white
    
    // ###### FUNCTIONS
    
    
    private func load_page() {            //ref to loadStudent
        current_page = comic.last_page  //copy saved pages onto screen
    }
    
    private func load_settings() {                                         // same keys as settings_view, false if never
        dark_reader = UserDefaults.standard.bool(forKey: "dark_reader")
        large_text = UserDefaults.standard.bool(forKey: "large_text")
    }
    
    private func load_image() {      // finds the file for this page and loads picture
        page_image = nil        //clear old page
        guard let folder = try? comics_folder() else { return} // where all comics are , give up if cant get it
        guard let id = comic.folder_id else {return}
        guard let pages = comic.pages else {return}

        if comic.book_type == "pdf" {   // a pdf is one file, so draw the page from it
            if pdf_document == nil {
                guard let file_name = pages.first else { return }
                pdf_document = PDFDocument(url: folder.appendingPathComponent(id).appendingPathComponent(file_name))
            }
            guard let page = pdf_document?.page(at: Int(current_page)) else { return }
            let size = page.bounds(for: .mediaBox).size
            page_image = page.thumbnail(of: CGSize(width: size.width * 2, height: size.height * 2), for: .mediaBox) // x2 so it stays sharp
            return
        }

        guard Int(current_page) < pages.count else {return}  // edge case incase out of bounds
        
        let file_name = pages[Int(current_page)] // turn into int since swift list index has to be int
        let page_path = folder.appendingPathComponent(id).appendingPathComponent(file_name) // adds path togheter to read the pictuer
        page_image = UIImage(contentsOfFile: page_path.path)
    }
    
    
    private func is_last_page() -> Bool {
        return current_page >= comic.page_count - 1 // this has -1 because page_count counts from 1
    }
    
    
    private func save_page() {   // copies page back into the comic then saves to disk ( ref to add comic )
        comic.last_page = current_page
        do {
            try view_context.save()
        } catch {
            print("failed to save page: \(error)" )
        }
    }
    
    
    private func save_status(_ new_status: ReadingStatus) { // copies status into the comic then saves
        status = new_status
        comic.status_value = new_status
        do {
            try view_context.save()
        } catch {
            print("failed to save status: \(error)")
        }
    }
    
    
    private func previous_page() {  // back one page
        if current_page > 0 {      // edge case incase someone tries to go back past 0
            current_page -= 1
            save_page()
            load_image()
        }
    }
    
    
    private func next_page() {     // forward one page
            if !is_last_page() {       // edge case so we cant go past the end
                current_page += 1
                save_page()
                load_image()
            }
        }
    
    
    var body: some View { // shows whats on screen
        VStack(spacing:20) {      // stack top to bottom
                    Text(comic.title ?? "Untitled")    // says either the title or defaults to untitled
                        .font(large_text ? .title : .headline)  // bigger if large text is on
            
                    Text("Page \(current_page + 1)")  // shows page, +1 so it starts at 1 not zero
                        .font(large_text ? .title2 : .body)  // same idea for page number
            
            Picker("Status", selection: Binding(get: { status }, set: { save_status($0) })) { // saves on every pick
                ForEach(ReadingStatus.allCases, id: \.self) { option in
                    Text(option.rawValue.replacingOccurrences(of: "_", with: " ").capitalized).tag(option)
                }
            }
            .pickerStyle(.segmented) // one row of buttons
            
            if let image = page_image { // only if picture loaded
                Image(uiImage: image)   // show page
                    .resizable()
                
                    .scaledToFit()     //keep shape and fit space no stretch
                
            } else {
                Spacer()
                Text("Can't show this page")
                
                Spacer()
                

            }
            //###### BUTTONS
                    HStack {
                        Button(action: { previous_page()  }) {
                            Text("Prev")
                        }
                        .disabled(current_page == 0) // if page is 0 dont even turn the button on
                        Spacer()
                        Button(action: {next_page()  })  {
                            Text("Next")
                        }
                    }
                }
        
        //### Screen setup
                .padding()   // adds spacing around edges (think css)
                .frame(maxWidth: .infinity, maxHeight: .infinity)  // stretch to fill whole screen so the color covers everything
        
                .background(dark_reader ? Color.black : Color.white)  // dark mode from settings
        
                .foregroundColor(dark_reader ? .white : .black)  // flip text color so you can still read it
        
                .navigationTitle("Reader")
                .onAppear() {   // load saved page + settings on screen open (ref to load comics() )
                    load_page()
                    status = comic.status_value
                    load_settings()
                    load_image()
            }

            
        }
    }

