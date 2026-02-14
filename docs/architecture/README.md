# iOS App Architecture — Free Information & Cultural Development

## High-Level Architecture

```
┌─────────────────────────────────────────────┐
│                  iOS App                     │
│  ┌─────────┐ ┌──────────┐ ┌──────────────┐  │
│  │ SwiftUI │ │ Offline  │ │ Localization │  │
│  │  Views  │ │  Cache   │ │   Engine     │  │
│  └────┬────┘ └────┬─────┘ └──────┬───────┘  │
│       └───────────┼──────────────┘           │
│              ┌────┴─────┐                    │
│              │ Service  │                    │
│              │  Layer   │                    │
│              └────┬─────┘                    │
└───────────────────┼─────────────────────────┘
                    │ REST / GraphQL / WebSocket
┌───────────────────┼─────────────────────────┐
│           API Gateway (Kong / AWS)           │
└───────┬───────┬───────┬───────┬─────────────┘
        │       │       │       │
   ┌────┴──┐ ┌─┴────┐ ┌┴─────┐ ┌┴──────────┐
   │Content│ │User  │ │Search│ │Translation│
   │Service│ │Svc   │ │Svc   │ │Service    │
   └───┬───┘ └──┬───┘ └──┬───┘ └─────┬─────┘
       │        │        │           │
   ┌───┴────────┴────────┴───────────┴──────┐
   │         Data Layer                      │
   │  PostgreSQL · Redis · Elasticsearch     │
   │  S3 (media) · CDN (CloudFront)          │
   └─────────────────────────────────────────┘
```

## Documentation Index

| Document | Description |
|----------|-------------|
| [Backend Services](backend-services.md) | Microservice architecture and responsibilities |
| [iOS App Architecture](ios-app-architecture.md) | MVVM + Clean Architecture for the iOS client |
| [Data Flow](data-flow.md) | Request/response flows and caching strategy |
| [Tech Stack](tech-stack.md) | Technology choices and rationale |
