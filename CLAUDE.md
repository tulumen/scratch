# CLAUDE.md

## Project Overview

This is **Free Information & Cultural Development**, an iOS application platform designed to provide free access to cultural, historical, scientific, and educational content. The project emphasizes offline accessibility, multi-language support (including RTL), and community-driven content contributions.

**Current status:** Early design phase — architectural documentation is complete, no source code implementation yet.

## Repository Structure

```
/
├── CLAUDE.md                          # This file
└── docs/
    └── architecture/
        ├── README.md                  # High-level architecture diagram and doc index
        ├── backend-services.md        # Microservice definitions (6 services)
        ├── data-flow.md               # Request/response flows and offline sync strategy
        ├── ios-app-architecture.md    # MVVM + Clean Architecture for iOS client
        └── tech-stack.md              # Technology choices and rationale
```

## Tech Stack

| Layer | Technology |
|-------|------------|
| iOS Client | Swift, SwiftUI, Combine, CoreData |
| Backend | Node.js or Go microservices |
| Database | PostgreSQL, Redis, Elasticsearch |
| Storage | AWS S3 + CloudFront CDN |
| Auth | Firebase Auth or Auth0 |
| AI/Translation | Claude API, DeepL API |
| CI/CD | Fastlane (iOS), GitHub Actions |
| Monitoring | Sentry (crash reporting), Mixpanel (analytics) |

## Architecture

### iOS App — MVVM + Clean Architecture

Three layers:

- **Presentation Layer** — SwiftUI views: Home, Explore, Reader, Contribute, Profile, Community
- **Domain Layer** — UseCases: FetchArticles, SearchContent, SubmitContribution, SyncOfflineContent, TranslateContent
- **Data Layer** — Repositories (ContentRepository, UserRepository, SyncRepository), Network (URLSession/Alamofire), Local Storage (CoreData + FileManager), Cache (NSCache + disk)

### Backend — Microservices

Six services behind an API Gateway (Kong / AWS):

1. **Content Service** — CRUD for articles/books/documents/media, versioning, editorial workflow (draft → review → published), Creative Commons licensing
2. **User Service** — Authentication (Apple Sign-In, email, anonymous), contributor profiles, reputation, reading history, bookmarks, preferences
3. **Search & Discovery** — Elasticsearch full-text search, AI recommendations, trending/curated collections, tag/category filtering
4. **Translation & Localization** — Community-driven translations, AI-assisted (Claude/DeepL) with human review, RTL support, volunteer matching
5. **Community Service** — Discussion threads, contribution submissions, moderation queue with community voting, event announcements
6. **Offline & Sync Service** — Content packaging, delta sync (only download changes), priority queue for low-bandwidth regions

### Data Flow

- **Read path:** ViewModel checks CoreData cache first; on cache miss, fetches from Content Service via API Gateway, caches locally, then displays
- **Offline sync:** On launch, client requests a delta manifest, downloads only changed content bundles prioritized by user preferences and bandwidth, stores in CoreData/FileManager
- **Conflict resolution:** Server-wins for published content, client-wins for local bookmarks/notes

## Content Categories

History, Science, Art, Language, Local Culture

Content formats: Articles, Books, Documents, Media (audio/video)

## Key iOS Features

- Offline reading via CoreData + downloaded content bundles
- Accessibility: VoiceOver, Dynamic Type, high contrast
- Multi-language with in-app switcher and RTL support
- Reader mode with custom typography, night mode, font sizing
- Audio playback (TTS for articles, podcast-style cultural content)
- Content sharing via deep links, share sheets, AirDrop
- Push notifications for followed topics and translation requests
- In-app markdown editor with image upload for contributions

## Development Conventions (for future implementation)

### When Adding Source Code

- **iOS:** Follow Apple's Swift API Design Guidelines. Use MVVM + Clean Architecture as described in `docs/architecture/ios-app-architecture.md`
- **Backend:** Microservices should be independently deployable. Each service owns its own data store
- **API:** REST or GraphQL through an API Gateway. WebSocket for real-time features
- **Documentation:** Keep `docs/architecture/` in sync with implementation changes

### Branching and Git

- Feature branches use the `claude/` prefix for AI-assisted development
- Commit messages should be descriptive and explain the "why"

### When Modifying Architecture Docs

- All architecture documentation lives in `docs/architecture/`
- The `README.md` in that directory serves as the index — update it if adding new docs
- Use ASCII diagrams for architecture visuals (no external image dependencies)
- Keep tables for structured comparisons (tech choices, feature matrices)
