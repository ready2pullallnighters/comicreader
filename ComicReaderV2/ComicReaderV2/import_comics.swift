//
//  import_comics.swift
//  ComicReaderV2
//
//  Created by Ethan Chien on 12/4/26.
//

import Foundation
import CoreData
import PDFKit

func import_comic(at url: URL) throws -> (type: String, id: String, pages: [String], page_count: Int) {
    let id = try hash_file_content(of: url)
    switch url.pathExtension.lowercased() {
        case "cbz":
            let files =  try extract_cbz(at: url)
            return ("cbz", id, files.map { $0.lastPathComponent }, files.count)
        case "pdf":
            let files = try extract_pdf(at: url)
            let page_count = PDFDocument(url: files[0])?.pageCount ?? 0
            return ("pdf", id, files.map { $0.lastPathComponent }, page_count)
        default: throw CocoaError(.fileReadUnknown)
    }
}

// "Title -- Author -- Year.pdf" becomes "Title"
func title_from_file(_ url: URL) -> String {
    let name = url.deletingPathExtension().lastPathComponent
    let first_part = name.components(separatedBy: " -- ").first ?? name
    return first_part.trimmingCharacters(in: .whitespaces)
}

func proj_root() -> URL {
    return URL(fileURLWithPath: #filePath)   // .../comicreader/ComicReaderV2/ComicReaderV2/ComicImport.swift
    .deletingLastPathComponent()             // .../ComicReaderV2/ComicReaderV2
    .deletingLastPathComponent()             // .../ComicReaderV2
    .deletingLastPathComponent()             // .../comicreader
}

func load_samples(context: NSManagedObjectContext) {
    #if DEBUG
    let samples = proj_root().appendingPathComponent("samples")
    guard let files = try? FileManager.default.contentsOfDirectory(at: samples, includingPropertiesForKeys: nil)
    else { return }
    for file in files where ["cbz", "pdf"].contains(file.pathExtension.lowercased()) {
        do {
            let (type, id, pages, page_count) = try import_comic(at: file)
            
            // skip if already imported
            let request: NSFetchRequest<Comic> = Comic.fetchRequest()
            request.predicate = NSPredicate(format: "folder_id == %@", id)
            if try context.count(for: request) > 0 { continue }

            // add the comic
            let comic = Comic(context: context)
            comic.title = title_from_file(file)
            comic.date_added = Date()
            comic.last_page = 0
            comic.book_type = type
            comic.folder_id = id
            comic.pages = pages
            comic.page_count = Int16(page_count)
        } catch {
            print("failed", file)
        }
    }
    try? context.save()
    #endif
}
