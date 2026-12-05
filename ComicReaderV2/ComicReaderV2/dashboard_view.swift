//
//  dashboard_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI

struct dashboard_view: View {
    var body: some View {// whats on screen
        VStack(spacing: 20){ //stacks things top to bottom
            NavigationLink("Open Reader"){
                reader_view()//calls screen after button pressed
            }
            NavigationLink("Add Comic"){
                edit_comic_view()
            }
            NavigationLink("Settings"){
                settings_view()
            }
            
            
        }
        .navigationTitle("Dashboard")// title in top bar Labelß
        
    }
}
