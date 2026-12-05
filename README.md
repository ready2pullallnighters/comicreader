# TinyView v2: UI redesign

CPSC 411 final project. An offline comic, manga and PDF reader for iPhone.

v2 cuts the app down to four screens, each doing one job. The goal is code
that is short and easy to explain: one view controller per screen, plain
UIKit, no custom layout tricks.

## Screens

| 1. Title | 2. Dashboard | 3. Settings | 4. Reader |
| --- | --- | --- | --- |
| ![Title](docs/design/1_title.svg) | ![Dashboard](docs/design/2_dashboard.svg) | ![Settings](docs/design/3_settings.svg) | ![Reader](docs/design/4_reader.svg) |

### 1. Title (`title_view_controller`)
- App name, a one-line tagline and an image.
- One button: **Open library**, which pushes the dashboard.

### 2. Dashboard (`library_view_controller`)
- A `UITableView` of every book.
- Each row shows the cover, title, author and a progress bar (`UIProgressView`) with the percent.
- Tap a row to open the reader. Swipe left to delete.
- The most recently opened book is first, so "continue reading" is the top row.
- Gear button in the navigation bar opens Settings.

### 3. Settings (`settings_view_controller`)
- **Reading:** right-to-left (manga) switch, page layout (Single / Vertical), show page numbers switch.
- **Library:** sort books by Recent or Title.
- **Data:** reset reading progress, with a confirm alert.
- Values are saved in `UserDefaults`.

### 4. Reader (`reader_view_controller`)
- The current page fills the screen.
- "Page 48 of 160" and a slider to jump to any page.
- Tap the page to hide or show the bars.
- Swipe to turn pages. The direction follows the right-to-left setting.

## Navigation

```mermaid
flowchart LR
    T[Title] -- Open library --> D[Dashboard]
    D -- tap a book --> R[Reader]
    D -- gear --> S[Settings]
```

Everything is pushed on one `UINavigationController`, so the back button
always works and there are no modal sheets to manage.

## Cut from v1

| Removed | Why |
| --- | --- |
| Home screen with a Continue card and an Import button | The title screen plus the top row of the dashboard cover it |
| Library search, status filter, sort menu, Edit and + buttons | Too much for one screen. Sort moved to Settings |
| Edit Book form | Nothing in the app needs it yet |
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
| UIViewController | 4 screens, built in code |
| Auto Layout | Every screen, pinned to the safe area |
| UIStackView | Title content, table cell, settings rows, reader controls |
| UITableView | Dashboard (data source, delegate, custom cell, swipe to delete) |
| Navigation | One `UINavigationController` push chain |
| Controls | `UIButton`, `UILabel`, `UIImageView`, `UIProgressView`, `UISwitch`, `UISegmentedControl`, `UISlider` |

**Open question:** v1 used `UITextField` and `UITextView` in the Edit Book
form. If the rubric needs text input, the smallest fix is a reader name
field in Settings.
