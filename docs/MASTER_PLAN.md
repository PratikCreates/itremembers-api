# ItRemembers Master Plan

## Purpose
This file is the execution plan for the first build of ItRemembers. It is written to support AI-assisted, multi-agent development. If implementation details drift from this plan, update this file and `context.md` together.

## Product Goal
Build a lightweight mobile app that helps overloaded users stop missing important things.

The first version should feel like a calm daily buddy, not a bloated productivity suite and not a vague "AI agent app."

## Core Product Shape
- Two main views only:
  - `Notes`
  - `Tasks`
- Floating chat/action entry for memory questions, quick capture, and `@skill` invocation
- Android-first mobile MVP

### Notes
- `Private`
  - local-only
  - full normal notes behavior
  - excluded from cloud AI, embeddings, and memory retrieval
- `Smart`
  - cloud-backed
  - embedded on save
  - no LLM on save
  - AI only on explicit user action
- `Journal`
  - implemented as a `Smart` note subtype
  - daily prompt, mood/context, weekly reflection, related-memory linking

### Tasks
- `Inbox`
  - alerts
  - suggested tasks
  - approvals
- `Today`
- `Done`

## First Build Outcome
The first build must prove one thing clearly:

**The user stops missing important things.**

## Current Verified Foundation Status
- Flutter SDK is installed and runnable locally.
- Android SDK licenses have been accepted locally.
- Flutter app scaffold exists in `app/`.
- Flutter MVP shell now exists with `Notes`, `Tasks`, and `Ask`.
- Flutter shell supports both dark and light mode.
- Private notes now persist locally and support pinning.
- Android notification permission flow is wired.
- Local reminder scheduling is wired through the notification plugin.
- Tasks data now persists locally instead of being hardcoded in the UI.
- Smart notes and journal entries now persist locally instead of being hardcoded in the UI.
- Backend memory item create/search endpoints now exist.
- Mobile Smart note and Journal creation now attempt backend memory sync after local save.
- Flutter app structure has been repaired after the memory-sync integration and is green again on analyze/test.
- Backend memory retrieval now uses scored matching plus snippets, and chat can synthesize answers from top retrieved items through the Nebius fast model.
- Backend Inbox list/create/demo-seed endpoints now exist for Gmail-shaped alert and approval flows.
- Shared API examples now exist in `docs/EXAMPLES.md`.
- Flutter Tasks `Inbox` can now fetch backend inbox items and seed demo Gmail-style alerts.
- Firebase Android registration is complete.
- Generated Firebase config exists in `app/lib/firebase_options.dart`.
- Flutter static analysis is green after adding `firebase_core`.
- Flutter widget test passes for the MVP shell.
- Android debug APK builds are passing after enabling core library desugaring for `flutter_local_notifications`.
- Backend repository operations now have an in-memory dev fallback when MongoDB TLS fails locally.
- Flutter bottom-sheet save flows were hardened to avoid navigator assertion crashes during async completion.
- Google auth start timeout in the Flutter app was increased after confirming the local backend can take longer than 6 seconds on first response.
- Render deployment blueprint and deploy notes now exist for moving Google OAuth to a stable public callback URL.
- Telegram bot token has been live-checked successfully.
- Gemini free-tier key has been live-checked successfully.
- Gemini paid-tier key has been live-checked successfully.
- Nebius API key has been live-checked successfully.
- Google/Firebase project ids and Android package name are aligned.
- MongoDB Atlas connectivity has been verified successfully from the current local environment.
- Backend FastAPI scaffold exists in `backend/`.
- Backend venv-backed tests pass for health and Google OAuth start.
- Backend `POST /chat/ask` exists and is wired to the mobile shell.
- Nebius `meta-llama/Meta-Llama-3.1-8B-Instruct-fast` has been smoke-tested successfully as a fast MVP model.
- Foundation validator command:
  - `python scripts/validate_foundation.py`

## Current Known Blockers
- Google OAuth credentials exist, but the end-to-end backend callback flow is not implemented yet, so full OAuth verification is still pending.

## Current Run Commands
- Backend setup:
  - `cd backend`
  - `python -m venv .venv`
  - `.\.venv\Scripts\python -m pip install -r requirements.txt pytest`
- Backend run:
  - `cd backend`
  - `.\.venv\Scripts\python -m uvicorn app.main:app --reload --port 8000`
- Backend test:
  - `cd backend`
  - `.\.venv\Scripts\python -m pytest -q`
- Flutter app run:
  - `cd app`
  - `flutter run`
- Flutter test:
  - `cd app`
  - `flutter test`

## No-Hurdle Execution Rules
- Do not start Gmail or Calendar feature work until Mongo connectivity and token encryption are working in the backend.
- Do not start Android feature work beyond scaffold/setup until `flutter doctor` is clean enough to run the sample app locally.
- Treat credentials as valid only after a live connectivity check, not just because a key exists in `.env`.
- Keep one green vertical slice working at all times.
- When a blocker is discovered, document it in `context.md` and this plan before working around it.
- Prefer fixing setup debt before adding new product scope.

## Scope For The First 2-Week MVP
### Must Ship
- App shell with `Notes` and `Tasks`
- Private notes
- Smart notes
- Smart journal entries
- Smart note embedding and indexing on save
- Unified task/reminder/alarm model
- Gmail integration for important email triage
- Telegram bot for notifications and quick capture
- Google Calendar optional sync target for selected reminders/tasks/alarms
- Floating chat entry
- On-demand Smart note insights

### Can Be Thin
- Chat/recall quality
- Journal prompts and reflection polish
- Calendar sync UX
- Telegram capture UX

### Explicitly Deferred
- Public OAuth rollout
- Uploads/docs/images
- Attachment parsing
- Excel matching
- Arbitrary plugin marketplace
- Full Telegram account sync
- Device automation
- Autonomous open-ended agents
- Full phone activity tracking

## Milestones
### Stage A: Foundation
#### A1: Repo Layout
- create stable top-level structure for `app`, `backend`, `docs`, and shared scripts
- verify docs and source folders do not collide

#### A2: Flutter App Scaffold
- create Flutter app in `app/`
- lock package/org namespace to `com.itremembers`
- verify stock app runs

#### A3: Firebase Android Registration
- register Android app with Firebase
- generate `app/lib/firebase_options.dart`
- confirm project id and Android app id are recorded

#### A4: Backend Scaffold
- create `backend/` FastAPI skeleton
- add env/config loader
- add app entrypoint and health route

#### A5: Mongo Connection
- connect backend to Atlas
- add a ping/health database check
- confirm app can read env and talk to Mongo

#### A6: Security Base
- add JWT helper
- add token encryption helper
- confirm secrets are loaded from env only

### Stage B: Shared Domain
#### B1: Environment Model
- add `Environment` model and repository layer
- define active-environment conventions

#### B2: Integration Connection Model
- add `IntegrationConnection` model
- bind every connection to `user_id` and `environment_id`

#### B3: Note Model
- add `Note` model with `mode` and `type`
- support `private` and `smart`
- support `note` and `journal`

#### B4: Action Model
- add unified `ActionItem` model
- support `task`, `reminder`, and `alarm`

#### B5: Inbox Model
- add `InboxItem` model
- support `alert`, `suggested_action`, and `approval`

#### B6: Memory Model
- add `MemoryItem` model
- define `source_type` variants and embedding field

### Stage C: Backend APIs
#### C1: Auth Session API
- create app login/session endpoints
- define user bootstrap flow

#### C2: Environment API
- create environment CRUD endpoints
- add active-environment switching behavior

#### C3: Notes API
- create private/smart note CRUD endpoints
- enforce environment scoping

#### C4: Tasks API
- create action item CRUD endpoints
- add Inbox to Today promotion flow

#### C5: Memory Query API
- add memory search endpoint shape
- keep implementation thin until embeddings land
- status:
  - endpoint landed
  - scored search plus snippets landed
  - embeddings and vector retrieval are still pending

### Stage D: Mobile App Shell
#### D1: Mobile Navigation Shell
- build `Notes` and `Tasks` top-level navigation
- add placeholder floating chat button

#### D2: Environment Switcher UI
- add top-level environment switcher
- wire active environment state

#### D3: Notes Screen Skeleton
- add `Private | Smart` segmented notes view
- list/create/edit note basics

#### D4: Tasks Screen Skeleton
- add `Inbox | Today | Done`
- list/create/update action item basics

#### D5: Firebase Runtime Setup
- initialize Firebase in app startup
- verify Android app boots with Firebase config

### Stage E: Notes Functionality
#### E1: Private Notes Persistence
- persist local-only private notes
- verify they never hit cloud APIs

#### E1a: Pinned Private Notes
- support pin/unpin in private notes
- pinned notes sort to the top
- verify pinned state stays local only
- status:
  - landed in the Flutter app using local persistence

#### E2: Smart Notes Persistence
- persist smart notes to backend
- write corresponding memory-ready records
- status:
  - temporary local persistence landed in Flutter
  - backend memory endpoints landed
  - mobile save flow now attempts backend memory sync
  - full retrieval ranking and embedding-backed search are still pending

#### E3: Journal Type
- add journal note subtype UI and storage
- support mood/context fields
- status:
  - journal creation and local storage landed in Flutter

#### E4: Smart Chunking
- normalize and chunk Smart note text
- store chunk records or chunk metadata

#### E5: Embedding Worker
- call Gemini embedding model for Smart chunks
- store embeddings on `MemoryItem`

#### E6: Smart Search
- query Smart notes by environment
- verify private notes never appear

### Stage F: Tasks Functionality
#### F1: Action Item CRUD
- create/edit/complete/delete tasks
- verify status transitions
- status:
  - local action item persistence and bucket transitions landed in the Flutter app

#### F2: Reminder Scheduling
- support `remind_at`
- wire local notifications
- status:
  - initial local reminder scheduling landed

#### F3: Alarm Scheduling
- support `alarm_at`
- wire alarm package behavior

#### F3a: Notification Permission Flow
- request Android notification permission at the right time
- show blocked-state guidance when permission is denied
- verify reminders and alarms degrade gracefully without permission
- status:
  - initial permission request flow landed

#### F4: Inbox Conversion
- accept Inbox suggestion into ActionItem
- move item into Today

### Stage G: Google Integrations
#### G1: Google OAuth Start
- add `/auth/google/start`
- request selected Gmail/Calendar scopes only

#### G2: Google OAuth Callback
- exchange auth code on backend
- encrypt and store refresh token

#### G3: Gmail Connection Binding
- attach Gmail connection to one environment
- verify no cross-environment leakage

#### G4: Gmail Sync Primitive
- fetch initial Gmail data or incremental history
- store raw message refs only as needed

#### G5: Gmail Triage
- classify important messages
- create `InboxItem` for relevant emails

#### G6: Calendar Sync Primitive
- create selected calendar events from `ActionItem`
- keep app as source of truth

### Stage H: Telegram Integration
#### H1: Telegram Bot Webhook/Polling
- receive Telegram bot messages
- verify bot token works

#### H2: Telegram Quick Capture
- convert Telegram messages into note or inbox candidates
- bind to one environment

#### H3: Telegram Notifications
- send task/alert notifications to Telegram

### Stage I: Smart Actions
#### I1: Note Insights Endpoint
- retrieve note + related memory
- call LLM on demand only

#### I2: Suggested Tasks
- return suggested tasks/reminders from Smart note insights
- require user confirmation before creation

#### I3: Related Memory Retrieval
- show semantically related Smart items in the same environment

#### I4: InboxTriage Skill
- expose Gmail triage as a bounded built-in skill

#### I5: DeadlineGuard Skill
- extract deadlines from relevant inputs
- generate suggested reminders/tasks

### Stage J: Chat And Recall
#### J1: Chat UI Shell
- add basic chat screen/sheet from floating action button

#### J2: ContextRecall Backend
- query memory scoped to active environment
- return cited results only

#### J3: Chat Actions
- allow chat to create note/task/reminder through typed backend actions

### Stage K: Hardening
#### K1: Core Tests
- add domain tests for models and transitions
- add API tests for auth, notes, tasks, environments

#### K2: Integration Tests
- add tests for Google auth flow, Gmail routing, Telegram capture, Calendar sync

#### K3: Demo Script Lock
- prepare one reliable demo script for the current MVP slice
- verify end-to-end manually

## Architecture Defaults
- Mobile: Flutter, Android first
- Local mobile persistence: Drift
- Notifications: `flutter_local_notifications`
- Background jobs on mobile: `workmanager`
- Alarm behavior: `alarm`
- Backend: Python FastAPI
- Runtime/jobs: Modal
- Cloud DB: MongoDB Atlas
- LLM inference: Nebius
- Embeddings: Gemini Embedding API

## Memory And Tooling Rules
- memory must be stored as structured objects, not as growing prompt history
- the model should retrieve context through tools
- metadata filters should run before vector search
- templates should constrain tool usage and output format
- private notes must remain local-only and excluded from cloud memory

Initial memory tools:
- `search_memory`
- `get_memory_item`
- `list_inbox_items`
- `list_today_actions`
- `create_task`
- `create_reminder`
- `create_alarm`
- `save_smart_note`
- `start_google_connect`

## Integration Rules
### Gmail
- real integration in MVP
- start with incremental sync
- triage important emails into `InboxItem`
- extract structured facts only where needed

### Telegram
- bot-based only in MVP
- notifications + quick capture
- no full personal Telegram account sync

### Google Calendar
- optional sync target
- app remains source of truth
- no full planner/calendar-clone behavior

## Core Data Model
### ActionItem
Single time-aware operational object.

Fields:
- `id`
- `user_id`
- `kind = task | reminder | alarm`
- `title`
- `details`
- `status`
- `due_at`
- `remind_at`
- `alarm_at`
- `priority`
- `source_ref`
- `calendar_sync`

### InboxItem
Single triage object.

Fields:
- `id`
- `user_id`
- `kind = alert | suggested_action | approval`
- `title`
- `summary`
- `payload`
- `source_ref`
- `decision`
- `expires_at`

### Note
Single note object with privacy and subtype.

Fields:
- `id`
- `user_id`
- `mode = private | smart`
- `type = note | journal`
- `title`
- `content`
- `tags`
- `mood`
- `created_at`
- `updated_at`

### MemoryItem
Unified memory object for Smart content and integration outputs.

Fields:
- `id`
- `user_id`
- `source_type = smart_note | journal | gmail | chat_outcome | accepted_action`
- `source_ref`
- `title`
- `normalized_text`
- `metadata`
- `chunk_refs`
- `created_at`

### Skill
Built-in bounded ability backed by typed plans and tool calls.

Initial skills:
- `@InboxTriage`
- `@DeadlineGuard`
- `@NoteInsights`
- `@ContextRecall`

### AutonomyPolicy
Trust and action control.

Rules:
- global default plus per-skill override
- reads can auto-run
- low-risk writes should usually suggest first
- external side effects require confirmation unless explicitly trusted

## Spec-Driven Development Process
Every milestone gets a PRD-style spec in `docs/specs/`.

Each spec must contain:
- goal
- non-goals
- target user and pain point
- UX flow
- states and edge cases
- data model changes
- API/contracts/events
- privacy/security notes
- acceptance scenarios
- demo script

Planned files:
- `docs/specs/M0-project-backbone.md`
- `docs/specs/M1-notes-core.md`
- `docs/specs/M2-tasks-core.md`
- `docs/specs/M3-integrations-slice.md`
- `docs/specs/M4-smart-actions.md`
- `docs/specs/M5-recall-chat.md`

Micro-milestone rule:
- every implementation session should target one micro-milestone only
- each micro-milestone should be completable with one focused spec, one test batch, and one demo check
- if a task spans multiple micro-milestones, split it before coding

## Test-Driven Development Process
Use domain-first strict TDD.

Order of work:
1. write/update the milestone spec
2. derive acceptance scenarios
3. write failing domain tests
4. write failing contract/integration tests
5. implement minimum code to pass
6. add light UI verification
7. run the milestone demo script

Testing priority:
- backend/domain logic
- integration adapters
- API contracts
- retrieval/memory behavior
- mobile widget/integration tests

Environment verification rule:
- run `python scripts/validate_foundation.py` before starting new integration work or blaming application code for setup failures

## Definition Of Done
A milestone is done only when all are true:
- the spec exists and is current
- acceptance scenarios are written
- automated tests pass
- one manual demo flow is verified
- schema/API ambiguity is resolved

## Demo Flows
### M1
- create a Private note
- create a Smart journal entry
- verify the Smart entry becomes searchable

### M2
- accept an Inbox suggestion into a reminder/alarm/task
- move an item through Inbox -> Today -> Done

### M3
- Gmail message becomes an Inbox item
- Telegram notification is sent
- selected item syncs to Calendar

### M4
- `Find insights` returns:
  - summary
  - related memory
  - suggested actions

### M5
- chat answers from Smart memory with citations
- chat creates a typed action item

## Multi-Agent Working Rules
- Read `context.md` and this file before making changes.
- Do not broaden scope during implementation without updating the docs.
- Prefer modular code with clear ownership boundaries.
- Keep public interfaces typed and stable.
- Build vertical slices, not disconnected abstractions.
- Do not add "agentic" complexity if a deterministic adapter or rule works.
- Optimize for reliability, not flashy autonomy.
- If a blocker appears, record it before inventing a workaround.
- Prefer one agent per micro-milestone and one micro-milestone per patch set.

## Guiding Principle
The app should feel small, calm, and useful every day.

It should win by combining:
- notes
- tasks/reminders/alarms
- memory
- integrations
- AI only where it clearly reduces missed information or lost context
