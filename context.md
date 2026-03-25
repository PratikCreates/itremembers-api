# ItRemembers Shared Context

## What This Project Is
ItRemembers is a lightweight mobile app for overloaded users, especially students and ADHD users, who miss important things, forget context, and lose track of commitments.

The product is a calm daily buddy, not a generic agent playground.

## Core User Problem
The user experiences:
- cognitive overload
- forgetfulness
- interrupted context
- missed deadlines
- scattered notes and commitments

The app should reduce those failures with a combination of:
- notes
- tasks/reminders/alarms
- integrations
- memory retrieval
- selective AI assistance

## Product Surface
The mobile app must stay lightweight.

## Current Progress Snapshot
- Flutter shell is running with Notes, Tasks, Ask, dark mode, and backend connectivity.
- Private notes, Smart notes, journal entries, and local reminders all persist in the app.
- Smart note and journal saves now attempt backend memory sync.
- Tasks Inbox now supports backend-seeded Gmail-style demo alerts and approvals.
- Android desugaring is enabled and debug APK builds are working again with `flutter_local_notifications`.
- backend repositories now fall back to in-memory dev storage when Mongo TLS fails, so local development can keep moving
- async note/reminder sheet flows now guard navigator pops correctly, fixing the repeated `_history.isNotEmpty` crash
- Google auth timeout cause identified: the app was waiting only 6s, while the first `/auth/google/start` response can take ~11s locally
- Google auth start timeout in the app has been raised to 20s
- Render deployment files now exist for the backend so OAuth can move to a stable public callback URL

### Main Views
- `Notes`
- `Tasks`

### Secondary Entry
- floating chat/action button

There should not be extra top-level tabs for memory, workflows, agents, or journaling.

## Notes View
### Private
- local-only
- no cloud AI
- no embeddings
- no server-side retrieval
- standard notes-app behavior

### Smart
- cloud-backed
- embedded on save
- no LLM on save
- part of global memory
- AI is on demand only

### Journal
- a subtype of Smart note
- not a separate product area
- should support:
  - daily prompt
  - mood/context capture
  - weekly reflection
  - related-memory linking

## Tasks View
### Structure
- `Inbox`
- `Today`
- `Done`

### Meaning
- `Inbox` contains:
  - alerts
  - suggested tasks
  - approvals
- `Today` contains accepted or scheduled action items
- `Done` contains completion history

### Native Time-Aware Objects
Use one model only:
- `ActionItem.kind = task | reminder | alarm`

Timer and stopwatch are allowed as lightweight utility tools later, but they are not core synced domain entities in the first build.

## Memory Philosophy
Memory is not a top-level tab. It is the substrate behind Smart Notes, Journal, Tasks, Integrations, and Chat.

### Memory Rules
- Smart content writes into memory
- Private notes do not
- no LLM on Smart save
- embeddings on save are allowed
- insights happen only when the user asks

### Unified Memory Model
Use one `MemoryItem` object with `source_type` variants instead of building separate silos.

Expected initial source types:
- `smart_note`
- `journal`
- `gmail`
- `chat_outcome`
- `accepted_action`

### Current Memory Progress
- backend memory item create/search endpoints now exist
- mobile Smart note and Journal save flows now attempt backend memory sync after local persistence
- if backend memory sync is unavailable, Smart content still saves locally and the app shows a fallback warning
- retrieval quality is still thin; current chat-backed recall is an early MVP path, not the final memory runtime
- backend memory search now uses scored field-aware matching instead of plain regex-only lookup
- memory search results now carry `score` and `snippet`
- chat answers can now use the Nebius fast model over only the top retrieved memory items instead of raw prompt stuffing
- concrete request/response examples now live in `docs/EXAMPLES.md`

### Memory Runtime Rules
- the model must not receive all user context directly in the prompt
- memory must be stored as first-class data objects
- retrieval must happen through tools, not giant prompt stuffing
- private notes must never enter cloud memory or cloud retrieval
- smart notes, inbox items, accepted actions, and promoted chat outcomes should become retrievable memory objects

### Required Memory Tools
Initial tool layer should include:
- `search_memory(query, filters)`
- `get_memory_item(id)`
- `list_inbox_items(environment_id)`
- `list_today_actions(environment_id)`
- `create_task(...)`
- `create_reminder(...)`
- `create_alarm(...)`
- `save_smart_note(...)`
- `start_google_connect(...)`

### Prompt And Template Policy
- use prompt templates per skill instead of one giant universal agent prompt
- every skill must define:
  - allowed tools
  - retrieval strategy
  - output shape
  - confirmation rules
- initial templates should cover:
  - `What did I miss today?`
  - `Create tasks from this note`
  - `What was I doing before I got distracted?`
  - `Turn this into a reminder`
  - `Summarize my inbox`

## Agent And Skill Philosophy
Do not build an open-ended autonomous agent platform in v1.

Build:
- a tool registry
- built-in skills
- typed plans
- autonomy policies
- memory-grounded chat

### Built-In Skills
Initial skills should be:
- `@InboxTriage`
- `@DeadlineGuard`
- `@NoteInsights`
- `@ContextRecall`

### Runtime Rules
- short plans only
- typed tool calls
- deterministic adapters where possible
- reads can run silently
- low-risk writes should suggest first
- external actions require explicit trust or confirmation

## Integrations
### Gmail
- real integration in first MVP
- used to detect and surface important incoming information
- should create `InboxItem`s and memory entries where appropriate
- Google OAuth scope:
  - `https://www.googleapis.com/auth/gmail.readonly`
- use backend-managed OAuth with refresh token storage
- each Gmail connection is bound to one `environment_id`
- current backend progress:
  - demo inbox list/create/seed endpoints now exist
  - Gmail-shaped alert and approval example items now exist
  - real Gmail polling/webhook ingestion is still pending
- current app progress:
  - Tasks `Inbox` can now load backend inbox items
  - app can seed demo Gmail-style inbox items from the backend

### Telegram
- bot-based only in MVP
- notifications plus quick capture
- no full Telegram account monitoring
- Telegram bot handle for MVP:
  - `@itremembers_bot`
- store the Bot API token only in local or deployed secrets, never in repo docs

### Google Calendar
- optional sync target
- app remains source of truth
- calendar features are plugins/adapters, not the center of the app
- Google OAuth scopes:
  - `https://www.googleapis.com/auth/calendar.events`
  - `https://www.googleapis.com/auth/calendar.calendarlist.readonly`
- each Calendar connection is bound to one `environment_id`

## Authentication And Google Setup
### App Auth
- use Google identity for app sign-in
- minimum identity scopes:
  - `openid`
  - `https://www.googleapis.com/auth/userinfo.email`
  - `https://www.googleapis.com/auth/userinfo.profile`

### Integration Auth
- Gmail and Calendar are connected separately from base app login
- use a backend OAuth flow with a Web OAuth client
- do not use JavaScript origins for the backend OAuth flow
- authorized redirect URIs should include localhost backend callback URIs for development
- app should stay in Google `External` + `Testing` mode during MVP
- only invited test users should be allowed during early development
- current known Google test users include the founder Gmail and:
  - `pratik.ashah2022@vitstudent.ac.in`
- current known local-dev issue:
  - `http://localhost:8000/auth/google/callback` is not a valid practical callback target for the emulator or phone browser
  - mobile OAuth testing needs a backend callback URL reachable from the device browser, typically a public HTTPS tunnel or deployed backend
- current preferred fix:
  - deploy the backend on Render
  - use the Render HTTPS callback URL in both `.env` and Google OAuth settings

### Required OAuth Runtime Behavior
- exchange Google auth code on the backend
- store refresh tokens encrypted
- bind each OAuth connection to exactly one `environment_id`
- do not mix data across environments

### Required Environment Variables
Do not store raw secrets in documentation. Store only variable names and usage.

- `GOOGLE_OAUTH_CLIENT_ID`
- `GOOGLE_OAUTH_CLIENT_SECRET`
- `GOOGLE_OAUTH_REDIRECT_URI`
- `APP_JWT_SECRET`
- `TOKEN_ENCRYPTION_KEY`
- `MONGODB_URI`
- `NEBIUS_API_KEY`
- `GEMINI_FREE_TIER_API_KEY`
- `GEMINI_PAID_API_KEY`
- `GEMINI_ACTIVE_TIER`
- `TELEGRAM_BOT_TOKEN`
- `FIREBASE_PROJECT_ID`
- `FIREBASE_SERVICE_ACCOUNT_JSON`

### Current Local Dev Setup Decisions
- Google Web OAuth client is configured for backend-managed auth flow
- local development redirect URI:
  - `http://localhost:8000/auth/google/callback`
- MongoDB Atlas is the active cloud database for MVP development
- working local Atlas URI shape is the plain SRV form without extra query params
- current MongoDB database name:
  - `itremembers`
- Atlas access model for development:
  - database user with read/write access
  - local IP allowlist for developer machine access
- Atlas driver/runtime target:
  - Python `pymongo` with Stable API v1
- Firebase project selected for MVP:
  - `gen-lang-client-0430989710`
- FlutterFire CLI has registered the Android app
- generated Firebase config file:
  - `app/lib/firebase_options.dart`
- Firebase Android app id:
  - `1:1011666916908:android:333babf7c4eda242306389`

### Current Verified Credentials
- Android SDK licenses have been accepted locally.
- Telegram bot token has been live-checked successfully.
- Gemini free-tier API key has been live-checked successfully.
- Gemini paid-tier API key has been live-checked successfully.
- Nebius API key has been live-checked successfully.
- Nebius `meta-llama/Meta-Llama-3.1-8B-Instruct-fast` has been smoke-tested successfully through the OpenAI-compatible API with about 2.1s latency for short prompts.
- Google/Firebase project number and Android app registration are aligned.
- MongoDB Atlas connectivity has been live-checked successfully.
- repeatable validator command:
  - `python scripts/validate_foundation.py`

### Current Known Foundation Issues
- Google OAuth client id/secret exist, but full backend callback verification is still pending.
- Secrets in `.env` should be treated as exposed because they were pasted in chat; rotation is recommended later but does not block current development.

### Gemini Key Policy
- prefer free-tier Gemini key first
- only fall back to paid Gemini key in runtime logic after quota or rate-limit failure
- keep embedding model configurable through env
- current intended embedding model:
  - `gemini-embedding-2-preview`

### Secret Handling Rule
- secrets pasted into chat should be treated as exposed
- rotate exposed provider secrets after setup
- never copy live secrets into repo docs or committed files

## Technical Direction
- Mobile: Flutter, Android first
- Local persistence: Drift
- Notifications: `flutter_local_notifications`
- Background jobs: `workmanager`
- Alarms: `alarm`
- Backend: Python FastAPI
- Runtime and jobs: Modal
- Cloud DB: MongoDB Atlas
- Inference: Nebius
- Embeddings: Gemini Embedding API
- Backend local runtime: FastAPI inside `backend/.venv`
- fast/default LLM for MVP orchestration:
  - `meta-llama/Meta-Llama-3.1-8B-Instruct-fast` via Nebius OpenAI-compatible API

## Android Delivery Notes
- Android 13+ notification permission flow is required for user-visible notifications
- exact alarm/reminder behavior must follow Android alarm rules and may require extra exact-alarm handling depending on the final implementation
- lock-screen visibility is supported through Android notifications, but final presentation is still device and OS controlled

## Delivery Constraints
- build for a fast AI-assisted solo or small-team workflow
- code must be modular enough for multiple agents to work in parallel
- prioritize real daily usability over breadth
- the first milestone must prove: **I stop missing things**

## Execution Guardrails
- Build Android first only until one stable mobile flow works end to end.
- Do not start integration feature coding before backend config loading, Mongo connectivity, and token encryption are working.
- Every cloud-scoped record must include `user_id` and `environment_id`.
- `Private` notes must remain device-local only.
- Keep one demo flow working at all times.
- Prefer vertical slices over wide partial scaffolding.
- Record blockers in this file before working around them.
- Credentials are only considered correct after a live check or end-to-end flow test.
- Keep `.env.example` updated whenever required environment variables change.

## First MVP Scope
### In Scope
- app shell
- Notes view
- Tasks view
- Private notes
- Smart notes
- Smart journal
- Gmail integration
- Telegram bot integration
- Calendar sync as optional target
- on-demand Smart insights
- memory-backed recall chat

### Current MVP Slice Landed
- Flutter shell with `Notes`, `Tasks`, and floating `Ask` action
- dark mode and light mode toggle in the shell
- backend health endpoint
- backend DB health endpoint
- backend `POST /chat/ask` endpoint
- Google OAuth start route
- Google OAuth callback route skeleton with token exchange and encrypted token storage
- Mongo-backed `oauth_states` and `integration_connections` persistence
- app `Ask` flow calls the backend and renders answer/citations/actions
- app `Connect Google` card calls backend auth start and opens the returned auth URL
- private notes are now locally persisted through `shared_preferences`
- private notes support pin/unpin and pinned sort order
- Android notification permission flow is now wired in the app
- local reminder scheduling is now wired through `flutter_local_notifications`
- app includes a test reminder action from the private-notes flow
- Tasks view now uses persisted local action items instead of hardcoded buckets
- reminders created in the Tasks flow are persisted and scheduled locally
- Smart notes and journal entries now use persisted local storage instead of hardcoded demo cards
- Smart Notes view now supports creating new smart notes and journal entries

### Immediate Next Slice
- alarm scheduling UX beyond the current reminder path
- in-app notification surfaces
- Google OAuth callback completion UX inside the app
- first real Gmail-to-Inbox data path
- memory item persistence and retrieval layer behind Smart notes

### Not In Scope Yet
- public OAuth launch
- uploads/docs/images
- attachment parsing
- Excel matching
- full Telegram account sync
- marketplace/plugin ecosystem
- device automation
- complex autonomous agents

## Core Domain Objects
### ActionItem
- `kind = task | reminder | alarm`
- the unified operational object

### InboxItem
- `kind = alert | suggested_action | approval`
- the unified triage object

### Note
- `mode = private | smart`
- `type = note | journal`

### MemoryItem
- unified Smart memory object

### Skill
- built-in typed capability

### AutonomyPolicy
- global + per-skill trust settings

## Development Process
This repo should use spec-driven and test-driven development.

### Required Workflow
1. update or create the relevant spec
2. define acceptance scenarios
3. write failing tests first for domain logic
4. implement minimum code
5. add integration tests
6. verify the demo flow manually

### Documentation Rules
- `docs/MASTER_PLAN.md` is the main execution plan
- future milestone specs go in `docs/specs/`
- contracts go in `docs/contracts/`
- demo scripts go in `docs/demos/`
- setup validation script lives at `scripts/validate_foundation.py`
- backend runtime lives in `backend/.venv`
- `context.md` must be updated whenever a product, architecture, auth, environment, or integration decision changes
- agents should treat `context.md` as the shared current-state brief before implementation
- when a feature lands, update the current MVP slice and immediate next slice sections

### Milestone Granularity Rule
- work should be broken into extremely small milestones
- each milestone should fit one focused implementation pass
- each agent should claim one small milestone at a time
- avoid broad tasks like "build auth" or "build notes"
- prefer narrow tasks like "Google OAuth callback endpoint" or "Private notes local persistence"

## Multi-Agent Rules
- Every agent must read this file before implementation.
- Do not invent new scope during coding.
- Keep modules separable and interfaces stable.
- Prefer clear ownership boundaries.
- Prefer boring, deterministic solutions over fragile agent abstractions.
- If a new implementation decision materially changes product behavior, update docs before or with code.
- If a blocker is discovered, record it here before or with the workaround.

## Product Standard
The app should feel:
- lightweight
- calm
- useful daily
- privacy-aware
- trustworthy

It should not feel:
- noisy
- bloated
- overly autonomous
- like a clone of five separate productivity apps glued together
