//
//  title_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI

struct title_view: View {  //tells swift to draw
    
    // colors from figma, rgb out of 1 instead of 255
    private let background_color = Color(red: 0.97, green: 0.97, blue: 0.96)  
    private let rust_color = Color(red: 0.73, green: 0.40, blue: 0.26)
    private let title_color = Color(red: 0.16, green: 0.16, blue: 0.16)
    
    var body: some View {
        VStack(spacing: 20) { //stacks things with 20p gaps top bottom
            Spacer() // pushes everything down
            
            ZStack {   // like vstack but piles things on top of each other (think layers in photoshop)
                RoundedRectangle(cornerRadius: 8)   // back cover
                    .fill(Color(red: 0.82, green: 0.75, blue: 0.62))  // tan
                    .frame(width: 90, height: 130)
                    .rotationEffect(.degrees(-12))  // tilt left
                RoundedRectangle(cornerRadius: 8)   // middle cover
                    .fill(Color(red: 0.45, green: 0.55, blue: 0.55))  // gray teal
                    .frame(width: 90, height: 130)
                    .rotationEffect(.degrees(8))   // tilt right
                RoundedRectangle(cornerRadius: 8)   // front cover
                    .fill(rust_color)
                    .frame(width: 90, height: 130)
            }
            
            Text("TinyView")//prints text
                .font(.system(size: 40, weight: .bold))  // big bold title
                .foregroundColor(title_color)
            
            Text("Comics, manga and PDFs. Offline.")  // tagline under title
                .foregroundColor(.gray)
            
            Spacer() // separates navigation from title
            
            NavigationLink("Open library") {
                // makes a button that moves to new scren
               dashboard_view()
            }
            .font(.headline)   // bolder text on button
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)   // stretch button full width
            .padding()   // makes button taller
            .background(rust_color)
            .cornerRadius(12)   // rounded corners
        }
        .padding()// adds spacing around edges (think css)
        .frame(maxWidth: .infinity, maxHeight: .infinity)  // fill whole screen so background covers everything
        .background(background_color)
    }
}
