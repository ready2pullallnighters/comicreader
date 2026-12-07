//
//  dashboard_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI
import CoreData // used for you guessed it! calling coredata

struct dashboard_view: View {
    
    // ########## VARIABLES
    private let view_context =
    PersistenceController.shared.container.viewContext //Initalize DB
    
    @State private var comics: [Comic] = [] // initalizes list of comics, starts empty
    
    
    // ########## VISUAL (colors)
    private let rust_color = Color(red: 0.73, green: 0.40, blue: 0.26)   // same accent as title screen
    
    // placeholder cover colors from toodols figma, each comic gets one
    private let cover_colors = [
        Color(red: 0.43, green: 0.48, blue: 0.55),
        Color(red: 0.18, green: 0.23, blue: 0.35),
        Color(red: 0.49, green: 0.55, blue: 0.42),
        Color(red: 0.42, green: 0.36, blue: 0.58),
        Color(red: 0.18, green: 0.31, blue: 0.23),
        Color(red: 0.24, green: 0.35, blue: 0.48)
    ]
    
    
    // ########## FUNCTIONS
    
    // load comics
    private func load_comics(){ // builds query think of NSFetchRequest<Comic> like std::vector
        let request: NSFetchRequest<Comic> =  Comic.fetchRequest()//comic. is just to not expect a general request
        
        request.sortDescriptors = [NSSortDescriptor(keyPath:\Comic.date_added, ascending:false)] //this adds sorting to query, sort descriptors is a list, and sorts by biggest
        
        do{
            comics = try view_context.fetch(request)//sends query and stores it in comics list which is redrawed every load due to state
        } catch {
            print("Failed to fetch comics: \(error)") // prints error instead of crashing (edge case)
        }
    }
    
    // delete comics
    private func delete_comics(at offsets: IndexSet){ //this function calls on swipe , offset holds row number
        for index in offsets { // go through each row swiped
            let comic_to_delete = comics[index] // stores comic to delete
            view_context.delete(comic_to_delete)// mark it ready for deletion ( like draft)
        }
        do { // try to save
            try view_context.save() // make the delete permanent
            load_comics() // refresh the list
        } catch { // if saving fails
            print("Failed to delete comics: \(error)") // print why dont crash
        }
    }
    
    // cover color
    private func cover_color(for comic: Comic) -> Color {   // picks a cover color from the title
        let title_length = (comic.title ?? "").count   // number of letters in title
        return cover_colors[title_length % cover_colors.count]   // % wraps it so it never goes past the list (like c++ mod)
    }
    
    // progress text
    private func progress_text(for comic: Comic) -> String {   // gray text under the title
        if comic.last_page == 0 {   // never turned a page
            return "Not started"
        }
        return "Page \(comic.last_page + 1)"   // +1 so it starts at 1 like the reader
    }
    
    
    // ########## WHATS ON SCREEN
    var body: some View {
        
        // ##### VISUAL: list of comics
        List{ //makes table that can scroll ( better in long run since its work better with more volume)
            //the reason for foreach and not for is because for doesnt allow the screen to draw , while for each does.
            ForEach(comics) {current_comic in
                NavigationLink {
                    reader_view(comic: current_comic) // open reader with tapped comic
                } label: {   // second part is what the row looks like
                    HStack(spacing: 12) {   // cover on left, text on right
                        RoundedRectangle(cornerRadius: 4)   // little placeholder cover
                            .fill(cover_color(for: current_comic))
                            .frame(width: 46, height: 64)
                        VStack(alignment: .leading, spacing: 4) {   // title on top, progress under
                            Text(current_comic.title ?? "Untitled")
                                .font(.headline)   // semibold like figma
                            Text(progress_text(for: current_comic))
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                }
            }
            .onDelete(perform: delete_comics)// tells for each when row swiped delete comic
        }
        
        // ##### BUTTONS: top bar
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {   // top left
                EditButton() // lets you bulk delete items by going into edit mode
            }
            ToolbarItem(placement: .navigationBarTrailing) {   // top right
                HStack {
                    NavigationLink { settings_view() } label: { Image(systemName: "gearshape") }   // gear icon to settings
                    NavigationLink { edit_comic_view() } label: { Image(systemName: "plus") }   // + icon to add comic
                }
            }
        }
        
        // ##### SCREEN SETUP
        .tint(rust_color)   // makes buttons and icons rust instead of blue
        .navigationTitle("Library")// title in top bar Label
        .onAppear{ // reason for on appear is incase you add a comic
            load_comics()
        }
    }
}
