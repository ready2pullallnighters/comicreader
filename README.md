# TinyView v2: UI redesign

CPSC 411 final project. An offline comic, manga and PDF reader for iPhone.

v2 cuts the app down to six screens, each doing one job. The goal is code
that is short and easy to explain: one view controller per screen, plain
UIKit, no custom layout tricks.

## Screens

| 1. Title | 2. Dashboard | 3. Book Details |
| --- | --- | --- |
| ![Title](docs/design/1_title.svg) | ![Dashboard](docs/design/2_dashboard.svg) | ![Book Details](docs/design/3_details.svg) |

| 4. Edit Book | 5. Settings | 6. Reader |
| --- | --- | --- |
| ![Edit Book](docs/design/4_edit_book.svg) | ![Settings](docs/design/5_settings.svg) | ![Reader](docs/design/6_reader.svg) |

### 1. Title (`title_view_controller`)
- App name, a one-line tagline and an image.
- One button: **Open library**, which pushes the dashboard.

### 2. Dashboard (`library_view_controller`)
- A `UITableView` of every book.
- Each row shows the cover, title, author and a progress bar (`UIProgressView`) with the percent.
- Tap a row to open Book Details. Swipe left to delete.
- The most recently opened book is first, so "continue reading" is the top row.
- Gear button in the navigation bar opens Settings.

### 3. Book Details (`book_details_view_controller`)
- Large cover, title, author, page count and progress.
- Status: Reading, On hold or Finished (`UISegmentedControl`).
- Notes (`UITextView`), saved as you type.
- **Start reading** or **Resume reading** button pushes the reader.
- **Edit** in the navigation bar opens the Edit Book sheet.
- When anything changes, it tells the dashboard through a delegate so the row updates.

### 4. Edit Book (`edit_book_view_controller`, sheet)
- Presented modally from Book Details, inside its own navigation controller with **Cancel** and **Save**.
- Title, author and series text fields. Return moves to the next field.
- **Save** is turned off while the title is empty.
- **Change cover** opens the photo picker (`PHPickerViewController`).
- On Save it hands the edited book back to Book Details with a closure, then dismisses.

### 5. Settings (`settings_view_controller`)
- **Reading:** right-to-left (manga) switch, page layout (Single / Vertical), show page numbers switch.
- **Library:** sort books by Recent or Title.
- **Data:** reset reading progress, with a confirm alert.
- Values are saved in `UserDefaults`.

### 6. Reader (`reader_view_controller`)
- The current page fills the screen.
- "Page 48 of 160" and a slider to jump to any page.
- Tap the page to hide or show the bars.
- Swipe to turn pages. The direction follows the right-to-left setting.

## Navigation

```mermaid
flowchart LR
    T[Title] -- Open library --> D[Dashboard]
    D -- tap a book --> B[Book Details]
    B -- Resume reading --> R[Reader]
    B -. Edit, sheet .-> E[Edit Book]
    D -- gear --> S[Settings]
```

Everything is pushed on one `UINavigationController`, so the back button
always works. Edit Book is the one exception: it is a sheet, because it is a
task you either save or cancel, not a place you browse to.

## Cut from v1

| Removed | Why |
| --- | --- |
| Home screen with a Continue card and an Import button | The title screen plus the top row of the dashboard cover it |
| Library search, status filter, sort menu, Edit and + buttons | Too much for one screen. Sort moved to Settings |
| Collection, status, manga switch and description from the Edit Book form | Status and notes live on Book Details, the manga switch is in Settings. The form keeps only title, author, series and cover |
| Reader Single / Spread / Vertical control and Edit button | Layout moved to Settings, and Spread was dropped |
| A comment on every line | Comments only where the code isn't obvious |

## Style

Same colors as v1: one accent color and nothing else loud.

| Token | Hex | Used for |
| --- | --- | --- |
| background | `#F8F7F4` | light screens |
| surface | `#FFFFFF` | table and settings groups |
| border | `#DCD9D0` | group borders, separators |
| ink | `#292A28` | main text |
| muted | `#777872` | secondary text |
| accent | `#B96543` | buttons, links, progress, switches |
| reader | `#191B1D` | reader background |

System font everywhere. 16 pt side margins, 14 pt corner radius on groups.

## UIKit requirements covered

| Requirement | Where |
| --- | --- |
| UIViewController | 6 screens, built in code |
| Auto Layout | Every screen, pinned to the safe area |
| UIStackView | Title content, table cell, book details, settings rows, reader controls |
| UITableView | Dashboard (data source, delegate, custom cell, swipe to delete) |
| Navigation | One `UINavigationController` push chain, plus a modal sheet for Edit Book |
| Controls | `UIButton`, `UILabel`, `UIImageView`, `UIProgressView`, `UISwitch`, `UISegmentedControl`, `UISlider`, `UITextView`, `UITextField`, `UIBarButtonItem` |
| Passing data | Dashboard passes the selected book into Book Details through its initializer |
| Delegate protocol | Book Details reports changes back to the dashboard |
| Closures | Edit Book returns the edited book to Book Details through an `on_save` closure |
| UITextFieldDelegate | Return key moves between fields, Save turns off for an empty title |
| Photo picker | `PHPickerViewController` for the cover |
| Enums | `reading_status: String, CaseIterable` fills the status control |
| Keyboard handling | Book Details scrolls the notes box above the keyboard |
| Codable and files | Books, status and notes saved as JSON with `FileManager` |
| UserDefaults | Settings values |
