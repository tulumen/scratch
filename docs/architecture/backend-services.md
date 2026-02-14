# Backend Microservices

## 1. Content Service

- CRUD for articles, books, documents, media
- Versioning & editorial workflow (draft → review → published)
- Creative Commons licensing metadata
- Categories: History, Science, Art, Language, Local Culture
- Markdown/rich text support with embedded media

## 2. User Service

- Authentication (Apple Sign-In, email, anonymous browsing)
- Contributor profiles & reputation system
- Reading history & bookmarks
- Preferences (language, topics, accessibility)

## 3. Search & Discovery Service

- Elasticsearch for full-text search across all content
- AI-powered recommendations based on interests
- Trending & curated collections
- Tag-based and category-based filtering

## 4. Translation & Localization Service

- Community-driven translation workflow
- AI-assisted translation (Claude API / DeepL) with human review
- RTL language support
- Volunteer translator matching

## 5. Community Service

- Discussion threads per article
- Contribution submissions (anyone can submit content)
- Moderation queue with community voting
- Event announcements (cultural events, workshops)

## 6. Offline & Sync Service

- Content packaging for offline reading
- Delta sync — only download changes
- Priority queue for low-bandwidth regions
