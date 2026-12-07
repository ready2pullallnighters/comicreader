//
//  settings_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco on 12/4/26.
//

import SwiftUI

struct settings_view: View {
    
    private let dark_reader_key = "dark_reader" // name of dark background setting
    
    private let large_text_key = "large_text"
    
    @State private var dark_reader = false      //sets default off but can switch on screen
    
    @State private var large_text = false
    
// #### FUNCTIONS
    
    private func load_settings() {
        UserDefaults.standard.set(dark_reader, forKey: dark_reader_key)  // . standard for shared settings store ( global sertting )
        UserDefaults.standard.set(large_text, forKey: large_text_key)
    }
    
    
    private func save_settings() {
        UserDefaults.standard.set(dark_reader, forKey: dark_reader_key) // basically assigning the setting to the global setting
        UserDefaults.standard.set(large_text, forKey: large_text_key)
    }
    
    private func flip_dark_reader(){
        dark_reader.toggle()        // bool .toggle flips from true to false , 1 to 0 , etc. moe
        save_settings()
    }
    
    private func flip_large_text() { // large text button tapped
           large_text.toggle()
           save_settings()
       }
    
        var body: some View { // whats on screen
            VStack(alignment: .leading, spacing: 20) {   // stack top to bottom, lined up left
                Text("Reader")   // section label
                    .font(.headline)
                Text("Dark background: \(dark_reader ? "On" : "Off")")  // ternary like c++, On if true Off if false
                Button(action: { flip_dark_reader() }) {  // first what it does
                    Text("Switch dark background")   // second what it looks like
                }
                Text("Large page text: \(large_text ? "On" : "Off")")  // same thing for large text
                Button(action: { flip_large_text() }) {
                    Text("Switch large text")
                }
                Spacer() // pushes everything to top
            }
            .padding()// adds spacing around edges (think css)
            .navigationTitle("Settings")// title in top bar label
            .onAppear {   // load saved settings on screen open (ref to load comics() )
                load_settings()
            }
        }
    }

