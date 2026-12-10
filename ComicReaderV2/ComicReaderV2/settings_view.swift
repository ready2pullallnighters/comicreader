//
//  settings_view.swift
//  ComicReaderV2
//
//  Created by Bryan Orozco and Ethan Chien on 12/4/26.
//

import SwiftUI

struct settings_view: View {
    
    // ########## VARIABLES
    private let dark_reader_key = "dark_reader" // name of dark background setting
    
    private let large_text_key = "large_text"   // name of large text setting
    
    @State private var dark_reader = false      //sets default off but can switch on screen
    
    @State private var large_text = false       // same for large text
    
    
    // ########## VISUAL (colors)
    private let background_color = Color(red: 0.97, green: 0.97, blue: 0.96)  // off white, same as title screen
    private let rust_color = Color(red: 0.73, green: 0.40, blue: 0.26)   // accent color
    private let pill_off_color = Color(red: 0.93, green: 0.92, blue: 0.90)   // light gray when setting is off
    
    
    // ########## FUNCTIONS
    
    // load settings
    private func load_settings() {
        dark_reader = UserDefaults.standard.bool(forKey: dark_reader_key)  // . standard for shared settings store ( global sertting )
        large_text = UserDefaults.standard.bool(forKey: large_text_key)    // the = puts saved value onto screen
    }
    
    // save settings
    private func save_settings() {
        UserDefaults.standard.set(dark_reader, forKey: dark_reader_key) // basically assigning the setting to the global setting
        UserDefaults.standard.set(large_text, forKey: large_text_key)
    }
    
    // flip dark reader
    private func flip_dark_reader(){
        dark_reader.toggle()        // bool .toggle flips from true to false , 1 to 0 , etc. moe
        save_settings()
    }
    
    // flip large text
    private func flip_large_text() { // large text button tapped
        large_text.toggle()
        save_settings()
    }
    
    
    // ########## WHATS ON SCREEN
    var body: some View { // whats on screen
        VStack(alignment: .leading, spacing: 8) {   // stack top to bottom, lined up left
            
            // ##### VISUAL: section header
            Text("READING")   // small all caps label like figma
                .font(.footnote)
                .foregroundColor(.gray)
                .padding(.leading, 4)   // nudge in so it lines up with the card
            
            // ##### VISUAL: white card
            VStack(spacing: 0) {   // rows stacked with no gap, divider goes between
                
                // ##### BUTTONS: dark background row
                HStack {
                    Text("Dark background")   // label on left
                    Spacer()   // pushes button all the way right
                    Button(action: { flip_dark_reader() }) {  // first what it does
                        Text(dark_reader ? "On" : "Off")   // second what it looks like, ternary like c++
                            .font(.subheadline)
                            .foregroundColor(dark_reader ? .white : .gray)
                            .padding(.horizontal, 14)   // makes the pill wider
                            .padding(.vertical, 6)
                            .background(dark_reader ? rust_color : pill_off_color)   // rust when on, gray when off
                            .cornerRadius(14)   // round ends = pill shape
                    }
                }
                .padding()   // room inside the row
                
                Divider()   // thin line between rows
                
                // ##### BUTTONS: large text row
                HStack {
                    Text("Large page text")
                    Spacer()
                    Button(action: { flip_large_text() }) {
                        Text(large_text ? "On" : "Off")   // same thing for large text
                            .font(.subheadline)
                            .foregroundColor(large_text ? .white : .gray)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(large_text ? rust_color : pill_off_color)
                            .cornerRadius(14)
                    }
                }
                .padding()
            }
            .background(Color.white)   // white card
            .cornerRadius(14)   // rounded card corners like figma
            
            // ##### VISUAL: version line
            Text("TinyView 2.0")   // small text under the card
                .font(.footnote)
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity)   // full width so it centers
                .padding(.top, 12)
            
            Spacer() // pushes everything to top
        }
        
        // ##### SCREEN SETUP
        .padding()// adds spacing around edges (think css)
        .frame(maxWidth: .infinity, maxHeight: .infinity)   // fill whole screen so background covers everything
        .background(background_color)
        .navigationTitle("Settings")// title in top bar label
        .onAppear {   // load saved settings on screen open (ref to load comics() )
            load_settings()
        }
    }
}
