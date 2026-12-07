//
//  dashboard_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI
import CoreData // used for you guessed it! calling coredata

struct dashboard_view: View {
    //setup variable before the screen
    private let view_context =
    PersistenceController.shared.container.viewContext //Initalize DB
    
    @State private var comics: [Comic] = [] // initalizes list of comics, starts empty
    
    
    // ########## FUNCTION LOAD COMICS
    private func load_comics(){ // builds query think of NSFetchRequest<Comic> like std::vector
        let request: NSFetchRequest<Comic> =  Comic.fetchRequest()//comic. is just to not expect a general request
        
        request.sortDescriptors = [NSSortDescriptor(keyPath:\Comic.date_added, ascending:false)] //this adds sorting to query, sort descriptors is a list, and sorts by biggest
        
        do{
            comics = try view_context.fetch(request)//sends query and stores it in comics list which is redrawed every load due to state
        } catch {
            print("Failed to fetch comics: \(error)") // prints error instead of crashing (edge case)
        }
    }
   
    
    
    // ############ FUNCTION DELETE COMICS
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
    
    // #########  WHATS ON SCREEN	
    var body: some View {// whats on screen
        List{ //makes table that can scroll ( better in long run since its work better with more volume)
            NavigationLink("Add Comic"){
                edit_comic_view()
            }
            NavigationLink("Settings"){
                settings_view()
            }
            //this list comprehension builds rows based off how many comics there are . the reason for foreach and not for is because for doesnt allow the screen to draw , while for each does.
            ForEach(comics) {current_comic in NavigationLink(current_comic.title ?? "Untitled")
                {
                    reader_view(comic: current_comic) // open reader with tapped comic
                }
            }
            .onDelete(perform: delete_comics)// tells for each when row swiped delete comic
        }
        .toolbar { EditButton() } // lets you bulk delete items by going into edit mode
        .onAppear{ // reason for on appear is incase you add a comic
            load_comics()
        }
        .navigationTitle("Dashboard")// title in top bar Label
    }
}
