# News. — Only what matters

An editorial news reader built with **Flutter**, implementing all 34 screens of the
Figma design (*News Design System* + *Screens* pages) and powered by real-time
data from **[NewsAPI.org](https://newsapi.org)**.

## Features

| Area | Screens |
|---|---|
| Onboarding | Splash (animated wordmark), 2-page onboarding with parallax photos |
| Auth | Login, Sign up (validation, terms checkbox, password match), Forgot password, Check email |
| Personalisation | Choose interests, My interests, Region (country for headlines), Appearance (text size + reduce transparency), Notifications |
| News | Home (category chips, auto-playing Breaking News carousel, infinite Latest feed), Discover (category grid, trending topics, sources), Category feed (Latest / Popular), Top headlines, Sources (filterable), Source page |
| Search | Recent searches (swipe to delete), live suggestions, results with sort menu, Filters sheet (date, sources, sort), No results |
| Reading | Article (parallax hero, share, text size, bookmark), in-app Web view (progress bar, back/forward, open in browser), Article unavailable with related stories |
| Library | Bookmarks (swipe to remove + undo), empty state, Reading history grouped by day, Profile with live stats, Edit profile |
| Errors | No internet connection, Something went wrong (with error code), Show last loaded stories (offline cache) |

**UI/UX:** glass (blur) surfaces from the *Effects* spec, Hero image transitions,
slide/fade page transitions, staggered list entrance, shimmer skeleton loaders,
animated chips/tabs/nav bar, pull-to-refresh.

**Responsive:** content is width-capped and centred on large screens; article
lists become 2–3 column grids at ≥720 px / ≥1100 px; the floating bottom bar turns
into a navigation rail at ≥900 px; carousels show more cards on wide screens.

## Running

```bash
flutter pub get
flutter run                 # Android / iOS / Chrome / Windows
flutter test                # unit tests for the API layer and helpers
```

The NewsAPI key is set in `lib/core/config/api_config.dart`. Override it without
editing code:

```bash
flutter run --dart-define=NEWS_API_KEY=your_key
```

> NewsAPI's free *Developer* plan only accepts browser requests from `localhost`,
> so `flutter run -d chrome` works locally, but a deployed web build needs a paid
> plan or a proxy. Mobile/desktop builds are not affected.

## API integration

`lib/data/services/news_api_service.dart` wraps three endpoints:

| Endpoint | Used for |
|---|---|
| `GET /v2/top-headlines` (`country`, `category`, `sources`, `page`) | Home, Category feed (Latest), Top headlines, related stories |
| `GET /v2/everything` (`q`, `sources`, `sortBy`, `from`, `page`) | Search + filters, Category feed (Popular), Source page |
| `GET /v2/top-headlines/sources` | Discover, Sources list |

**Error handling**

* Every failure becomes a typed `NewsException` (`noConnection`, `timeout`,
  `rateLimited` 429, `unauthorized` 401, `badRequest` 400, `server`).
* The UI maps these to the *No internet connection* / *Something went wrong*
  designs with **Retry**, **View saved stories** and the error code.
* Each successful response is cached in `SharedPreferences`; when a request
  fails the user can tap **Show last loaded stories** to read the cached copy
  (a banner marks cached content).
* `[Removed]` stories are filtered out; missing/broken images fall back to the
  bundled editorial photos; dead article links lead to *Article unavailable*.
* Pagination errors show an inline retry instead of replacing the feed.
* Form input is validated (email format, password length, matching passwords,
  terms, bio length, minimum search length).

## Project structure

```
lib/
  core/        theme (colors, type, spacing), config, asset paths, formatters
  data/        models (Article, NewsSource, categories) + NewsApiService
  state/       AppState (session, bookmarks, history, settings) + FeedController
  widgets/     reusable UI: buttons, fields, chips, glass, cards, feed, states
  screens/     one folder per flow (auth, home, discover, search, article, ...)
  routes.dart  named routes + custom transitions
assets/
  images/      18 photos exported from the Figma file
  icons/       39 stroke icons (24 px grid, 1.75 px stroke) as SVG
test/          API service + helper unit tests
```

State is managed with `provider` (`ChangeNotifier`). Authentication is simulated
locally because the brief has no backend; all news content is live.

## Packages

`http`, `provider`, `shared_preferences`, `google_fonts` (Source Serif 4 + Inter),
`flutter_svg`, `url_launcher`, `webview_flutter`, `share_plus`.
