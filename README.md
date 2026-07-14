# ToMyself

ToMyself is a private writing app built around letters, replies, and durable
threads. The product UI is Flutter; messages are written to local SQLite first
and an outbox can archive them to the writer's own Gmail account.

## Current Vertical Slice

- Write a new letter. Sending it creates a thread.
- Open a thread and reply to its latest or any older message.
- Preserve the exact parent message relationship for every reply.
- Read each thread as a flat timeline without duplicated quoted messages.
- Follow one ancestry path in a focused view and continue writing with its
  context visible.
- Save separate local drafts for different reply targets.
- Archive every saved message as a readable, recoverable Markdown file in the
  iOS Files app or a user-selected iCloud Drive folder.
- Persist threads and messages in SQLite.
- Search subjects and bodies through FTS5 with a reliable substring fallback.
- Queue local messages, retry uncertain sends, and reconcile by RFC Message-ID.
- Generate Gmail-compatible MIME replies with stable ToMyself headers.
- Connect Google Sign-In and send through Gmail API once OAuth is configured.
- Run the same product code on iOS, Android, and Web.

The Gmail push adapter is implemented. Gmail pull/restore is tracked in
[`docs/gmail-sync-plan.md`](docs/gmail-sync-plan.md). Local writing never
depends on remote credentials or a live network connection.

## Structure

```text
lib/
  core/          Theme and shared UI foundations
  domain/        Message, thread, and repository contracts
  data/local/    Drift SQLite schema and repository implementation
  data/remote/   Mail transport boundary
  presentation/  Home, compose, thread, and search screens
```

The original message rows are append-only in product behavior. A reply creates
a new row and records `parentMessageId`; it never edits the earlier message.

## Files Archive on iOS

The local SQLite database remains the active working copy. ToMyself also writes
each saved message to an immutable Markdown document under `Letters/`. The
visible body stays readable in Files, while a compact metadata header preserves
the thread, message, and parent IDs needed for a future restore flow.

Without any setup, iOS exposes the fallback at
`On My iPhone/ToMyself/Letters`. On the Cloud screen, choose an iCloud Drive
folder once to move future automatic archives there. The app stores the Files
permission as a security-scoped bookmark and coordinates later writes through
iOS file coordination APIs.

This folder-picker flow works with a Personal Team. An app-owned iCloud
Documents container requires Apple Developer Program capabilities and is not
used by the current build. Importing the Markdown archive into an empty local
database is not implemented yet.

## Gmail Setup for iOS

1. Create a Google Cloud project and enable **Gmail API**.
2. Configure the OAuth consent screen and add the Gmail account as a test user.
3. Create an **iOS OAuth client** with bundle ID
   `app.tomyself.tomyself`.
4. Download its `GoogleService-Info.plist`, then copy `CLIENT_ID` and
   `REVERSED_CLIENT_ID` into a local config:

```bash
cp ios/Flutter/GoogleSignIn.xcconfig.example \
  ios/Flutter/GoogleSignIn.xcconfig
```

```xcconfig
GOOGLE_IOS_CLIENT_ID = 123456789-example.apps.googleusercontent.com
GOOGLE_IOS_REVERSED_CLIENT_ID = com.googleusercontent.apps.123456789-example
```

`ios/Flutter/GoogleSignIn.xcconfig`, `GoogleService-Info.plist`, and Android's
`google-services.json` are ignored by Git. Rebuild the app after changing the
OAuth configuration.

## Development

This workspace currently uses Flutter `3.44.6` from `.tooling/flutter`, which is
ignored by Git. With a system Flutter installation, replace
`.tooling/flutter/bin/flutter` with `flutter` in the commands below.

```bash
.tooling/flutter/bin/flutter pub get
.tooling/flutter/bin/flutter analyze
.tooling/flutter/bin/flutter test
.tooling/flutter/bin/flutter run
```

Regenerate Drift code after changing the database tables:

```bash
.tooling/flutter/bin/dart run build_runner build
```

The checked-in `web/sqlite3.wasm` and `web/drift_worker.js` files are required
for browser previews. Native iOS and Android builds use device SQLite.

## Platform Setup

- iOS requires a complete Xcode installation. Flutter plugins use Swift
  Package Manager in this project.
- Android requires Android Studio or an Android SDK configured for Flutter.
- Gmail uses the restricted `gmail.modify` scope. Personal test users can run
  before public OAuth verification; broader distribution will require Google's
  verification process.
