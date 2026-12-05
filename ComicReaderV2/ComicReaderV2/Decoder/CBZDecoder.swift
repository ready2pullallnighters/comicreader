//
//  CBZDecoder.swift
//  ComicReaderV2
//
//  Created by Ethan Chien on 12/4/26.
//

import Foundation
import UniformTypeIdentifiers
import CryptoKit
// import ZIPFoundation

// The comic reader will support two types of formats, a pdf and a path to a folder of pngs
// enum Book {
//     case pdf(URL)
//     case images([URL])
// }

// creates a hash from file contents
func hash_file_content(of file: URL) throws -> String {
    var handle = try FileHandle(forReadingFrom: file)
    // close the handle at the end, discard the result
    defer { try? handle.close() }
    let hasher = SHA256()
    while let chunk = try handle.read(upToCount: 1000), !chunk.isEmpty {
        hasher.update(data: chunk)
    }
    return hasher.finalize() .map { String(format: "%02x", $0) } .joined()
}

func pages(in folder: URL) throws -> [URL] {
    try FileManager.default
        .contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        .filter { ["jpg","jpeg","png","webp","gif"].contains($0.pathExtension.lowercased()) }
        .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
}

func extract_cbz(at url: URL, to destination_folder: URL) throws -> [URL] {
    // create a folder at id(url)
    let id = try hash_file_content(of: url)
    try FileManager.default.createDirectory(at: destination_folder.appendingPathComponent(id, isDirectory: true), withIntermediateDirectories: true)
    // todo, need zip package
    return []
}