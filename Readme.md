# RepoExplorer

RepoExplorer is a SwiftUI application that allows users to search GitHub repositories, view repository details, and access recent search history.

## Note - Important Setup Note

Due to GitHub Push Protection rules, the Authorization header containing a Personal Access Token has been commented out in NetworkService.swift (Line 32) before pushing the project to GitHub.

Before running the project, please open NetworkService.swift and uncomment the Authorization line, then replace the placeholder value with your own GitHub Personal Access Token.

This is recommended because:

* Without Authorization, GitHub treats requests as unauthenticated.
* Unauthenticated users are limited to approximately 10 search requests per minute.
* With Authorization, the limit increases to approximately 30 search requests per minute.
* Using a token helps ensure repository searches work smoothly without rate-limit interruptions during testing.

## How to Run

1. Download or clone the project.
2. Open `RepoExplorer.xcodeproj` in Xcode 15.3 or later.
3. Select an iOS 17+ simulator or device.
4. Press `⌘ + R` to run the app.

### Optional GitHub Token

The application works without a GitHub token.

Without Authorization:

* GitHub treats the user as unauthenticated.
* Search API limit is 10 requests per minute.

With Authorization:

* Search API limit increases to 30 requests per minute.

If needed, add your Personal Access Token in `NetworkService.swift`.

---

## Features

### Search Repositories

* Search GitHub repositories using any keyword.
* Results are fetched using GitHub Search API.
* Search starts when the user taps Search or presses Return.

### Repository List

* Displays repository name, description, stars, forks, and language.
* Repository owner avatar is loaded asynchronously.
* Images are cached in memory.

### Pagination

* Results are loaded page by page.
* When the user reaches the bottom of the list, the next page is automatically loaded.

### Repository Details

* Shows repository information such as:

  * Stars
  * Forks
  * Open Issues
  * Topics
  * License
  * Last Updated Time
* Includes an "Open on GitHub" button that opens the repository in Safari.

### Search History

* Recent searches are stored using UserDefaults.
* Previous searches can be selected again.
* Individual history items can be deleted.
* Clear All option removes all saved history.

### Error Handling

* No Internet Connection
* GitHub Rate Limit Errors
* API Decoding Errors
* Unexpected Errors

---

## Architecture

The project follows the MVVM architecture.

### Models

* Repository
* SearchResponse
* AppError

### Services

* NetworkService
* SearchHistoryService
* ImageLoader

### ViewModel

* SearchViewModel

### Views

* ContentView
* SearchView
* RepositoryListView
* RepositoryDetailView
* HistoryListView

The ViewModel contains all business logic while Views are responsible only for UI rendering.

---

## Swift Concurrency

The project uses Swift Concurrency features:

* async/await for API calls
* MainActor for UI updates
* Actor-based image caching
* Task cancellation for ongoing searches
* Sendable support for concurrency safety

No Combine, GCD, or third-party networking libraries are used.

---

## Assumptions

1. Pagination is implemented with 20 repositories per page.
2. Repository details are taken from the Search API response.
3. Search history is limited to 20 items.
4. Results are sorted by stars in descending order.
5. Minimum deployment target is iOS 17.
6. Images are cached only in memory.
7. User authentication is not required.

---

## Improvements with More Time

* GitHub OAuth login
* Disk image caching
* Language and sorting filters
* Bookmark/Favourite repositories
* Pull to Refresh
* Better iPad support
* More automated tests

---

## Testing

The project includes unit tests using XCTest.

Covered areas:

* Search functionality
* Search history
* Error handling
* Pagination
* Repository helper methods

Additional tests that could be added:

* Network layer integration tests
* UI tests
* Snapshot tests
* Performance testing

---

## AI Usage

AI assistance was used during development as permitted in the assignment instructions.
All generated code was reviewed, understood, tested, and modified where required.
