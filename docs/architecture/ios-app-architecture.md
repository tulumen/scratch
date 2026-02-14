# iOS App Architecture (MVVM + Clean Architecture)

## Layer Overview

```
Presentation Layer
├── Views (SwiftUI)
│   ├── HomeView (feed, trending, curated)
│   ├── ExploreView (search, categories, map)
│   ├── ReaderView (articles, books, media player)
│   ├── ContributeView (submit/edit content)
│   ├── ProfileView (bookmarks, history, settings)
│   └── CommunityView (discussions, events)
│
Domain Layer
├── UseCases
│   ├── FetchArticlesUseCase
│   ├── SearchContentUseCase
│   ├── SubmitContributionUseCase
│   ├── SyncOfflineContentUseCase
│   └── TranslateContentUseCase
│
Data Layer
├── Repositories
│   ├── ContentRepository (API + CoreData cache)
│   ├── UserRepository
│   └── SyncRepository
├── Network (URLSession / Alamofire)
├── Local Storage (CoreData + FileManager for PDFs/media)
└── Cache (NSCache + disk cache for images)
```

## Key iOS Features

| Feature | Implementation |
|---------|---------------|
| Offline Reading | CoreData + downloaded content bundles |
| Accessibility | VoiceOver, Dynamic Type, high contrast |
| Multi-language | In-app language switcher, RTL support |
| Reader Mode | Custom typography, night mode, font sizing |
| Audio Playback | TTS for articles + podcast-style cultural content |
| Content Sharing | Deep links, share sheets, AirDrop |
| Push Notifications | New content in followed topics, translation requests |
| Contributions | In-app markdown editor with image upload |
