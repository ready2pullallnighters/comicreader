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
- `.onDelete` and an `EditButton` delete books. **+** opens the Add Book form.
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
- File row: **Choose file** imports a CBZ or PDF with `.fileImporter`, then copies it into the app's Documents folder with `FileManager`.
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
| `FileManager` | The imported CBZ and PDF files, in the app's Documents folder |
| `UserDefaults` | Settings |

### Core Data model (`TinyView.xcdatamodeld`)

```mermaid
erDiagram
    Book ||--o{ Bookmark : has
    Book {
        String title
        String author
        String series
        String fileName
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
- `extension Book` adds computed properties: `progress`, `statusValue: ReadingStatus`, `bookmarkList`.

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

## Working on this without a Mac

SwiftUI, Core Data and the simulator only run on a Mac, so the project is split in two.

**`TinyViewCore/`** is a Swift package with the app's logic and no UI: reading
status, progress labels, sort settings, page turning (including manga
direction) and CBZ page order. It builds and tests on Linux. The app imports it.

```
TinyViewCore/
  Sources/TinyViewCore/   ReadingStatus, ReadingProgress, LibrarySort, PageTurner, ComicPages
  Tests/TinyViewCoreTests/
```

Set up on Arch Linux:

```bash
yay -S swift-bin
```

Run the tests:

```bash
cd TinyViewCore && swift test
```

For editor support in VS Code, install the **Swift** extension (`swiftlang.swift-vscode`).

**GitHub builds the app for you.** Every push runs `.github/workflows/build.yml`:

| Job | What it does |
| --- | --- |
| TinyViewCore tests (Linux) | `swift test` in a Swift 6.1 container |
| Build app and screenshot (macOS) | Runs the package tests, builds the Xcode project for the iPhone simulator, launches it and saves a screenshot |

So you can edit SwiftUI code on Linux, push to a branch, and check the
**Actions** tab for compile errors. The screenshot is under **Artifacts** at
the bottom of the run's page.

To add the package to the Xcode project (on a Mac, once): **File → Add Package
Dependencies → Add Local…**, pick the `TinyViewCore` folder, then
`import TinyViewCore` where it is needed.

## Course checklist

Everything here is already in the design above. Tick each box when it is
built and working, and use the list as the outline for the presentation.

### Swift language (lecture 2)
- [ ] `enum ReadingStatus: String, CaseIterable` stored as `Book.status`
- [ ] Optionals from Core Data handled with `??`, `if let` and `guard let`
- [ ] `extension Book` with computed properties: `progress`, `statusValue`, `bookmarkList`
- [ ] Closures: `.onDelete`, button actions, sorting bookmarks
- [ ] Structs for views, a class for `ReaderModel`
- [ ] Shared logic in the `TinyViewCore` package, covered by XCTest unit tests

### Layout (lectures 6 and 11)
- [ ] `VStack` + `Spacer` on the Title screen to push the button down
- [ ] `HStack` + leading-aligned `VStack` in the library row
- [ ] Modifiers for appearance (`.font`, `.foregroundColor`), layout (`.padding`, `.frame`) and behavior (`.disabled`)
- [ ] `GeometryReader` in our own `ProgressBar` view

### Lists (lectures 7 and 11)
- [ ] Library `List` + `ForEach` over Core Data books
- [ ] `.onDelete` with an `EditButton` in the toolbar
- [ ] `ForEach(ReadingStatus.allCases)` for the status picker

### Navigation (lecture 8)
- [ ] Flat: `TabView` with Library and Settings
- [ ] Hierarchical: `NavigationStack` + `NavigationLink`, Library → Book Details → Reader
- [ ] Modal: Add / Edit Book as a `.sheet` with Cancel and Save
- [ ] Toolbar items: Edit, +, Edit (details), bookmark (reader)

### Core Data (lecture 9)
- [ ] `TinyView.xcdatamodeld` with `Book` and `Bookmark` entities
- [ ] One-to-many relationship `Book.bookmarks`, delete rule Cascade
- [ ] `PersistenceController.shared` like the lecture demo
- [ ] Create: add a book, add a bookmark
- [ ] Read: `NSFetchRequest` with `NSSortDescriptor` (Recent or Title from Settings)
- [ ] Update: edit form, status, notes, current page, last opened
- [ ] Delete: swipe to delete a book, remove a bookmark

### Other storage (lecture 9)
- [ ] `UserDefaults` for every setting
- [ ] `FileManager` copies the imported CBZ or PDF into Documents

### SwiftUI state (lecture 11)
- [ ] `@State` + `$binding` for form `TextField`s, toggles, pickers and the slider
- [ ] Add and Edit share one form (`book == nil` means Add), filled in `onAppear`
- [ ] `@ObservedObject var book: Book` on Book Details so it refreshes after an edit
- [ ] `ReaderModel: ObservableObject` with `@Published var currentPage`

### Swift DSL (lecture 10)
- [ ] `SettingsSection` container that takes `@ViewBuilder` content

### Stretch, only if everything above is done
- [ ] HTTP + JSON (labs 1–3): back up and restore the library to the lab's Swift server
- [ ] Generative AI (lectures 12–13): Recap button on Book Details that summarizes your notes
