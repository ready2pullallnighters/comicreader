func import_comic(at url: URL) throws -> (type: String, id: String, pages: [String]) {
    let id = hash_file_content(of: url)
    switch url.pathExtension.lowercased() {
        case "cbz": return ("cbz", id, try extract_cbz(at: url).map { $0.lastPathComponent })
        case "pdf": return ("pdf", id, try extract_pdf(at: url).map { $0.lastPathComponent })
        default: throw CocoaError(.fileReadUnknown)
    }
}

func load_samples(context: NSManagedObjectContext) {
    #IF DEBUG
    
    #ENDIF
}