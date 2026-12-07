# TinyView v2: UI redesign

CPSC 411 final project. An offline comic, manga and PDF reader for iPhone,
built with **SwiftUI** and **Core Data**.

v2 cuts the app down to six simple screens. Each one is there to do a real
job and to show a specific part of the course, and the code should follow
the same patterns as the lecture demos (`SummaryView`, `StudentFormView`).

## Screens

| 1. Title | 2. Library | 3. Book Details |
| --- | --- | --- |
| ![Title](docs/design/1_title.svg) | ![Library](docs/design/2_dashboard.svg) | ![Book Details](docs/design/3_details.svg) |

| 4. Add / Edit Book | 5. Settings | 6. Reader |
| --- | --- | --- |
| ![Add / Edit Book](docs/design/4_book_form.svg) | ![Settings](docs/design/5_settings.svg) | ![Reader](docs/design/6_reader.svg) |

### 1. Title (`TitleView`)
- App name, tagline and cover art in a `VStack`, with `Spacer`s pushing the button to the bottom.
- **Open library** switches the app to the tab view.

### 2. Library (`LibraryView`, tab 1)
- A `List` with `ForEach` over books fetched from Core Data.
- Each row is an `HStack`: cover, then a leading-aligned `VStack` with title, author and a progress bar.
- The progress bar is our own `ProgressBar` view built with `GeometryReader` (width × percent read).
- `.onDelete` and an `EditButton` delete books, and each deleted book's `Books/<id>/` folder is removed too. **+** opens the Add Book form.
- Tap a row to open Book Details (`NavigationLink`).
- Sorted by the Settings choice, Recent or Title, using the fetch request's `NSSortDescriptor`.

### 3. Book Details (`BookDetailView`)
- Cover, title, author, page count and progress.
- Status picker (`ForEach(ReadingStatus.allCases)`, segmented style).
- Notes in a multi-line `TextField`, saved to Core Data.
- Bookmarks for this book: a Core Data one-to-many relationship. Tap one to open the reader on that page.
- **Edit** opens the form as a sheet. **Resume reading** pushes the reader.
- The view uses `@ObservedObject var book: Book`, so it updates by itself after an edit.

### 4. Add / Edit Book (`BookFormView`, sheet)
- The same form for adding (`book == nil`) and editing, like `StudentFormView`.
- File row: **Choose file** picks a CBZ or PDF with `.fileImporter`, then runs the import steps (see [Importing a book](#importing-a-book)).
- Picking a file that is already in the library doesn't add a second copy. The form shows the existing book instead.
- Title, author and series `TextField`s bound to `@State`, filled in `onAppear` when editing.
- **Save** is `.disabled` until there is a file and a title. **Cancel** and **Save** dismiss the sheet.

### 5. Settings (`SettingsView`, tab 2)
- Reading: right-to-left (manga) `Toggle`, page layout `Picker` (Single / Vertical), show page numbers `Toggle`.
- Library: sort by `Picker` (Recent / Title).
- Data: reset reading progress, with a confirmation alert.
- Saved in `UserDefaults`.
- Sections use our own `SettingsSection { ... }` container built with `@ViewBuilder`.

### 6. Reader (`ReaderView`)
- The current page, "Page 48 of 160" and a `Slider` to jump to a page.
- Bookmark button in the toolbar adds or removes a `Bookmark` for this page.
- Tap the page to hide or show the bars. Swipe direction follows the right-to-left setting.
- Page state lives in a `ReaderModel: ObservableObject` with `@Published var currentPage`.
- Saves `currentPage` and `lastOpened` back to the book when you leave.

## Navigation

```mermaid
flowchart LR
    T[Title] -- Open library --> Tabs
    subgraph Tabs[TabView]
        L[Library]
        S[Settings]
    end
    L -- tap a book --> B[Book Details]
    B -- Resume reading --> R[Reader]
    B -. Edit, sheet .-> F[Add / Edit Book]
    L -. +, sheet .-> F
```

This uses all three kinds of navigation from the Screen Navigation lecture:

| Kind | Where |
| --- | --- |
| Flat (tabs) | `TabView` with Library and Settings |
| Hierarchical (drill-down, back button) | `NavigationStack`: Library → Book Details → Reader |
| Modal | Add / Edit Book `.sheet` with Cancel and Save |

The tab bar is hidden on Book Details and the Reader (`.toolbar(.hidden, for: .tabBar)`)
so the reader can use the whole screen.

## Data

Three kinds of storage, matching the Data Persistence lecture:

| Storage | Holds |
| --- | --- |
| Core Data | Books and bookmarks |
| `FileManager` | Each book's file, extracted pages and cover, in `Documents/Books/<id>/` |
| `UserDefaults` | Settings |

### Core Data model (`ComicReaderV2.xcdatamodeld`)

```mermaid
erDiagram
    Book ||--o{ Bookmark : has
    Book {
        UUID id
        String format
        String contentHash
        String title
        String author
        String series
        String originalFileName
        Int16 pageCount
        Int16 currentPage
        String status
        String notes
        Date lastOpened
    }
    Bookmark {
        Int16 page
        Date createdAt
    }
```

- Delete rule **Cascade** on `Book.bookmarks`, so deleting a book deletes its bookmarks.
- `PersistenceController.shared` holds the container, the same as the lecture demo.
- `extension Book` adds computed properties: `progress`, `statusValue: ReadingStatus`, `formatValue: BookFormat`, `bookmarkList`, `folderURL`.
- `id` is set once when the book is created and never changes. It names the book's folder on disk.
- `format` is `"pdf"` or `"cbz"` (`enum BookFormat: String`).
- `contentHash` is the SHA-256 of the imported file, used to catch duplicate imports.
- `originalFileName` is only for display. The app never uses it to find the file.

### Files on disk

```
Documents/Books/<id>/
├── original.pdf         PDF: the file itself, nothing else
├── original.cbz         CBZ: the file as imported
├── pages/0001.jpg ...   CBZ: pages extracted at import, numbered in reading order
└── cover.jpg            both: small thumbnail of the first page, for the library
```

Core Data stores only `id`, never a full path. The app's sandbox path can change between
installs, so the folder URL is rebuilt from the Documents directory each time.

### Importing a book

1. Hash the picked file (SHA-256 with `CryptoKit`, read in chunks so big PDFs don't fill memory).
2. If a `Book` with that `contentHash` already exists, stop and use that book.
3. Create the `Book` with a new `id` and its `format`, from the file extension.
4. Copy the file into `Books/<id>/`.
5. CBZ only: the CBZ decoder unzips the images into `pages/`, sorted by name with natural
   sort (`page10` comes after `page9`).
6. Save `pageCount` and `cover.jpg`. For a PDF, both come from `PDFDocument` (PDFKit).

### Reading a book

The reader doesn't care about the format. When it opens a book it builds a `BookContent`:

- `.pdf(PDFDocument)`: page N is rendered with `PDFPage.thumbnail(of:for:)`
- `.images(folder: URL, pageCount: Int)`: page N is `pages/000N.jpg`

`BookContent` gives `ReaderModel` a page count and an image for each page. Only its `switch`
statements know which format a book is.

Page numbers are **0-based** everywhere (`currentPage`, `Bookmark.page`), the same as PDFKit.
The UI adds 1 when it shows them.

### Test files

Put test CBZ and PDF files in `samples/` (gitignored). In Debug builds on the simulator, the
app imports everything in the folder named by the `SAMPLES_DIR` scheme environment variable
at launch. Duplicate detection makes this safe to run every time.

## Cut from v1

| Removed | Why |
| --- | --- |
| UIKit view controllers | Rebuilt in SwiftUI |
| Home screen with a Continue card | The title screen plus the top row of the library (sorted by Recent) cover it |
| Library search and status filter | Too much for one screen. Sort moved to Settings |
| Collection field, description, cover photo picker | Notes replace the description, covers come from the file's first page |
| Reader Single / Spread / Vertical control | Layout moved to Settings, and Spread was dropped |
| A comment on every line | Comments only where the code isn't obvious |

## Style

Same colors as v1: one accent color and nothing else loud.

| Token | Hex | Used for |
| --- | --- | --- |
| background | `#F8F7F4` | light screens |
| surface | `#FFFFFF` | list and settings groups |
| border | `#DCD9D0` | group borders, separators |
| ink | `#292A28` | main text |
| muted | `#777872` | secondary text |
| accent | `#B96543` | buttons, links, progress, toggles, selected tab |
| reader | `#191B1D` | reader background |

System font everywhere. 16 pt side margins, 14 pt corner radius on groups.

## Course checklist

Tick each box when it is built and working, and use the list as the
outline for the presentation.

This list follows the code as built, which differs from the design above:
the entity is `Comic` (not `Book`), the screens are `title_view`,
`dashboard_view`, `edit_comic_view`, `settings_view` and `reader_view`, and
there is no separate Book Details screen. Its status picker and notes live in
`edit_comic_view`, and its bookmarks live in `reader_view`.

Files are stored differently too. Each comic's folder is
`Application Support/comics/<hash>/`, named by the SHA-256 of its file, and
that hash is stored in `Comic.folder_id`. A CBZ's pages are renamed to their
own hash, so their reading order is kept in `Comic.pages` (a `[String]` list
of file names). A PDF is stored as `<hash>.pdf`, and `pages` holds just that
one name. `Comic.book_type` is a plain `"cbz"` or `"pdf"` string for now.

Still to add to the `Comic` entity: `status`, `notes`, `page_count`, and a
`Bookmark` entity. The leftover template entity `Item` can be removed.

### Swift language (lecture 2)
- [ ] `enum ReadingStatus: String, CaseIterable` stored as `Comic.status`
- [ ] `enum ComicFormat: String` (`cbz`, `pdf`) stored as `Comic.book_type`
- [ ] `enum ComicContent` with associated values (`.pdf`, `.images`) used by the reader
- [x] Optionals from Core Data handled with `??`, `if let` and `guard let`
- [ ] `extension Comic` with computed properties: `progress`, `status_value`, `bookmark_list`
- [ ] Closures: `.onDelete`, button actions, sorting bookmarks
- [ ] Structs for views, a class for `ReaderModel`

### Layout (lectures 6 and 11)
- [x] `VStack` + `Spacer` in `title_view` to push the button down
- [x] `HStack` + leading-aligned `VStack` in the `dashboard_view` row
- [x] Modifiers for appearance (`.font`, `.foregroundColor`), layout (`.padding`, `.frame`) and behavior (`.disabled`)
- [ ] `GeometryReader` in our own `progress_bar` view

### Lists (lectures 7 and 11)
- [x] `dashboard_view` `List` + `ForEach` over Core Data comics
- [x] `.onDelete` with an `EditButton` in the toolbar
- [ ] `ForEach(ReadingStatus.allCases)` for the status picker in `edit_comic_view`

### Navigation (lecture 8)
- [ ] Flat: `TabView` with `dashboard_view` and `settings_view`
- [x] Hierarchical: `NavigationStack` + `NavigationLink`, `title_view` → `dashboard_view` → `reader_view`
- [ ] Modal: `edit_comic_view` as a `.sheet` with Cancel and Save
- [ ] Toolbar items: Edit and + (dashboard), Edit and bookmark (reader)

### Core Data (lecture 9)
- [ ] `ComicReaderV2.xcdatamodeld` with `Comic` and `Bookmark` entities
- [ ] One-to-many relationship `Comic.bookmarks`, delete rule Cascade
- [x] `PersistenceController.shared` like the lecture demo
- [ ] Create: add a comic, add a bookmark
- [ ] Read: `NSFetchRequest` with `NSSortDescriptor` (`date_added` or `title`, from Settings)
- [ ] Update: edit form, status, notes, `last_page`
- [ ] Delete: swipe to delete a comic, remove a bookmark

### Other storage (lecture 9)
- [ ] `UserDefaults` for every setting
- [x] `FileManager` puts the imported CBZ or PDF in the comic's `<hash>/` folder
- [ ] Deleting a comic removes its folder
- [ ] Importing the same file twice is caught by the hash in `Comic.folder_id`
- [x] CBZ decoder (`extract_cbz` in `Decoder/CBZDecoder.swift`) unzips pages, kept in reading order
- [ ] PDF page count and cover from PDFKit

### SwiftUI state (lecture 11)
- [ ] `@State` + `$binding` for form `TextField`s, toggles, pickers and the slider
- [ ] Add and Edit share `edit_comic_view` (`comic == nil` means Add), filled in `onAppear`
- [ ] `@ObservedObject var comic: Comic` in `reader_view` so it refreshes after an edit
- [ ] `ReaderModel: ObservableObject` with `@Published var current_page`

### Swift DSL (lecture 10)
- [ ] `settings_section` container that takes `@ViewBuilder` content

### Stretch, only if everything above is done
- [ ] HTTP + JSON (labs 1–3): back up and restore the library to the lab's Swift server
- [ ] Generative AI (lectures 12–13): Recap button in `edit_comic_view` that summarizes your notes
