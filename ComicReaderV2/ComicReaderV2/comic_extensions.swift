//
//  comic_extensions.swift
//  ComicReaderV2
//
//  Created by Ethan Chien on 12/4/26.
//



import Foundation
import PDFKit

enum ReadingStatus: String, CaseIterable {
    case reading, on_hold, finished
}

enum ComicFormat: String {
    case cbz, pdf
}

// extends the Comic type
extension Comic {
    var status_value: ReadingStatus {
        get { ReadingStatus(rawValue: status ?? "") ?? .reading }
        set { status = newValue.rawValue }
    }

    var progress: Double {
        guard page_count > 0 else { return 0 } // if page count is 0, progress wouldn't make sense

        // last_page starts counting from 0
        // a fully read book will have last_page = page_count - 1, and we want that to show 100%
        return Double(last_page + 1) / Double(page_count)  
    }
}
