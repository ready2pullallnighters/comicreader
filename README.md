# TinyView v2: UI redesign

CPSC 411 final project. An offline comic, manga and PDF reader for iPhone.

v2 cuts the app down to five screens, each doing one job. The goal is code
that is short and easy to explain: one view controller per screen, plain
UIKit, no custom layout tricks.

## Screens

| 1. Title | 2. Dashboard | 3. Book Details | 4. Settings | 5. Reader |
| --- | --- | --- | --- | --- |
| ![Title](docs/design/1_title.svg) | ![Dashboard](docs/design/2_dashboard.svg) | ![Book Details](docs/design/3_details.svg) | ![Settings](docs/design/4_settings.svg) | ![Reader](docs/design/5_reader.svg) |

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
- When status or notes change, it tells the dashboard through a delegate so the row updates.

### 4. Settings (`settings_view_controller`)
- **Reading:** right-to-left (manga) switch, page layout (Single / Vertical), show page numbers switch.
- **Library:** sort books by Recent or Title.
- **Data:** reset reading progress, with a confirm alert.
- Values are saved in `UserDefaults`.

### 5. Reader (`reader_view_controller`)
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
    D -- gear --> S[Settings]
```

Everything is pushed on one `UINavigationController`, so the back button
always works and there are no modal sheets to manage.

## Cut from v1

| Removed | Why |
| --- | --- |
| Home screen with a Continue card and an Import button | The title screen plus the top row of the dashboard cover it |
| Library search, status filter, sort menu, Edit and + buttons | Too much for one screen. Sort moved to Settings |
| Edit Book form | Status and notes moved to Book Details. Title and author come from the file |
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
| UIViewController | 5 screens, built in code |
| Auto Layout | Every screen, pinned to the safe area |
| UIStackView | Title content, table cell, book details, settings rows, reader controls |
| UITableView | Dashboard (data source, delegate, custom cell, swipe to delete) |
| Navigation | One `UINavigationController` push chain |
| Controls | `UIButton`, `UILabel`, `UIImageView`, `UIProgressView`, `UISwitch`, `UISegmentedControl`, `UISlider`, `UITextView` |
| Passing data | Dashboard passes the selected book into Book Details through its initializer |
| Delegate protocol | Book Details reports status and notes changes back to the dashboard |
| Enums | `reading_status: String, CaseIterable` fills the status control |
| Keyboard handling | Book Details scrolls the notes box above the keyboard |
| Codable and files | Books, status and notes saved as JSON with `FileManager` |
| UserDefaults | Settings values |
