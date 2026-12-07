import Foundation
import CoreData

func import_comic(at url: URL) throws -> (type: String, id: String, pages: [String]) {
    let id = try hash_file_content(of: url)
    switch url.pathExtension.lowercased() {
        case "cbz": return ("cbz", id, try extract_cbz(at: url).map { $0.lastPathComponent })
        case "pdf": return ("pdf", id, try extract_pdf(at: url).map { $0.lastPathComponent })
        default: throw CocoaError(.fileReadUnknown)
    }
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
    guard let fiels = try? FileManager.default.contentsOfDirectory(at: samples, includingPropertiesForKeys: nil)
    else { return }
    for file in files where ["cbz", "pdf"].contains(file.pathExtension.lowercased()) {
        do {
            let (type, id, pages) = import_comic(file)
            
            // skip if already imported
            let request: NSFetchRequest<Comic> = Comic.fetchRequest()
            request.predicate = NSPredicate(format: "folder_id == %@", id)
            if try context.count(for: request) > 0 { continue }

            // add the comic
            let comic = Comic(context: context)
            comic.title = file.deletingPathExtension().lastPathComponent
            comic.date_added = Date()
            comic.last_page = 0
            comic.book_type = type
            comic.folder_id = id
            comic.pages = pages
        } catch {
            print("failed", file)
        }
    }
    #endif
}