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
            
            Text("TinyView")//prints text
                .font(.largeTitle)
            
            NavigationLink("Start reading") {
                // makes a button that moves to new scren
               dashboard_view()
            }
        }
    }
}
