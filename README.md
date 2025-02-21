# InfiniteScrolling

SwiftUI showcase that demonstrates an infinite scrolling list backed by `randomuser.me`. The project focuses on clarity, resilient networking, and modern async state management.

## Features

- Infinite scrolling feed with configurable pagination policy and guarded prefetching.
- User-centric loading states: skeleton rows, pull-to-refresh, empty and error surfaces.
- Cached avatar images with retry logic, NSCache-backed storage, and graceful fallbacks.
- Strongly typed networking layer with domain-specific error mapping.
- Unit tests that lock down pagination, retry flows, and flag rendering.

## Architecture

| Layer | Responsibility |
| --- | --- |
| `UserService` | Builds typed requests, normalizes errors into `UserServiceError`, and decodes payloads. |
| `UserViewModel` | Holds a single `UserListState` enum, so the view renders from a state machine rather than booleans. Also owns pagination and cancellation policy. |
| `Views` | Stateless SwiftUI components (list, row, error/empty/skeleton views) that react to the published state. |
| `Support` | Helpers such as the image cache/loader and pagination config. |

## Development Notes

- State machine driven UI avoids inconsistent combinations like loading + error at the same time.
- Pagination is tuned through `PaginationConfig`, so changing the UX (threshold, page size) is a single-line change.
- Networking errors never leak raw `URLError`s to the UI; instead, the view model maps them to friendly copy.
- CachedAsyncImage keeps scrolling smooth by merging duplicate fetches and animating image transitions.

## Testing

Run the test suite from Xcode (`⌘U`) or Swift Package Manager:

```bash
xcodebuild test \
  -scheme InfiniteScrolling \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

The `InfiniteScrollingTests` target covers:

- Successful initial load and pagination append flow
- Guards that prevent further requests after an empty page
- Friendly error propagation and retry recovery
- Flag rendering edge cases

## Future Enhancements

- Add search/filtering to demonstrate state composition.
- Snapshot tests via ViewInspector for each major state.
- Offline caching layer that persists the last successful page.

