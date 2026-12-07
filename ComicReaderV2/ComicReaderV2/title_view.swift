//
//  title_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI

struct title_view: View {  //tells swift to draw
    var body: some View {
        VStack(spacing: 20) { //stacks things with 20p gaps top bottom
            // spacers fill space equally
            Spacer() // pushes the title down
            Text("TinyView")//prints text
                .font(.largeTitle)
            Spacer() // separates navigation from title
            NavigationLink("Start reading") {
                // makes a button that moves to new scren
               dashboard_view()
            }
        }
    }
}
