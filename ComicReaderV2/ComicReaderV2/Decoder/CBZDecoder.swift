//
//  CBZDecoder.swift
//  ComicReaderV2
//
//  Created by Ethan Chien on 12/4/26.
//

import Foundation
import UniformTypeIdentifiers
import CryptoKit
import ZIPFoundation

// returns the comics folder, which is "comics" under root. placed here because it is convenient
func comics_folder() throws -> URL {
    let support = try FileManager.default.url(
        for: .applicationSupportDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true
    )
    let folder = support.appendingPathComponent("comics", isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder
}

// creates a hash from file contents
func hash_file_content(of file: URL) throws -> String {
    let handle = try FileHandle(forReadingFrom: file)
    // close the handle at the end, discard the result
    defer { try? handle.close() }
    var hasher = SHA256()
    // i don't know why claude keeps suggesting to put 1 << 20 it's like some magic number to it
    while let chunk = try handle.read(upToCount: 1 << 20), !chunk.isEmpty {
        hasher.update(data: chunk)
    }
    return hasher.finalize() .map { String(format: "%02x", $0) } .joined()
}

func get_pages(in folder: URL) throws -> [URL] {
    try FileManager.default
        // only need file names, don't need properties
        .contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        .filter { ["jpg","jpeg","png"].contains($0.pathExtension.lowercased()) }
        .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
}


// destination folder is not actually the full folder]
// if destination_folder is not provided, it defaults to comics_folder()
func extract_pdf(at url: URL, to destination_folder: URL? = nil) throws -> [URL] {
    let destination_folder = try destination_folder ?? comics_folder()
    let id = try hash_file_content(of: url)
    let fm = FileManager.default
    let true_dst_folder = destination_folder.appendingPathComponent(id, isDirectory: true)
    try fm.createDirectory(at: true_dst_folder, withIntermediateDirectories: true)

    // now we have dst/<hash>, and we want to move file at url to dst/<hash>/<hash>.pdf
    let name = id + ".pdf"
    let output_path = true_dst_folder.appendingPathComponent(name)   // dst/<hash>/<hash>.pdf
    if !fm.fileExists(atPath: output_path.path) {
        try fm.copyItem(at: url, to: output_path)
    }
    return [output_path]   // list with the one pdf path
}

// If url comes from fileImport, need url.startAccessingSecurityScopedResource() and url.stopAccessingSecurityScopedResource() outside of this function
// if destination_folder is not provided, it defaults to comics_folder()
func extract_cbz(at url: URL, to destination_folder: URL? = nil) throws -> [URL] {
    let destination_folder = try destination_folder ?? comics_folder()
    
    let id = try hash_file_content(of: url)
    let fm = FileManager.default
    let true_dst_folder = destination_folder.appendingPathComponent(id, isDirectory: true)
    try fm.createDirectory(at: true_dst_folder, withIntermediateDirectories: true)
    // open the file at the url, then unzip it
    // most of the unzipped stuff we might not need, put inside a temp folder
    let temp_folder = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    defer { try? fm.removeItem(at: temp_folder) } // make sure to delete temp_folder eventually
    try FileManager.default.unzipItem(at: url, to: temp_folder)
    let useful_stuff = try get_pages(in: temp_folder)
    var output: [URL] = []
    for file in useful_stuff {
        // we don't care about the name of the file anymore, since we can hold a list, this also makes errors far less prone
        let name = try hash_file_content(of: file) + "." + file.pathExtension
        let output_path = true_dst_folder.appendingPathComponent(name)
        if !fm.fileExists(atPath: output_path.path) { // need to convert url to string, to quote claude: "It's a historical quirk. FileManager comes from Objective-C and was path-based at first."
            try fm.moveItem(at: file, to: output_path)
        }
        output.append(output_path)
    }
    return output
}
