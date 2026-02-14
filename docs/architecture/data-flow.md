# Data Flow

## Reading an Article

```
User taps article
       │
       ▼
ViewModel checks CoreData cache
       │
  ┌────┴─────┐
  │ Cached?  │
  ├── Yes ───→ Display from local DB
  │
  └── No ────→ Fetch from Content Service API
                    │
                    ▼
              API Gateway → Content Service → PostgreSQL
                    │
                    ▼
              Return article JSON + media URLs (CDN)
                    │
                    ▼
              Cache locally → Display to user
```

## Offline Sync Strategy

1. On app launch (or manual refresh), the client requests a delta manifest from the Offline & Sync Service.
2. The manifest lists content IDs and version hashes that have changed since the client's last sync timestamp.
3. The client downloads only changed content bundles, prioritized by user preferences and available bandwidth.
4. Downloaded bundles are stored in CoreData (structured data) and FileManager (media assets).
5. Conflict resolution uses server-wins for published content and client-wins for local bookmarks/notes.
