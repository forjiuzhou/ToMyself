# ToMyself

ToMyself is a private writing app built around letters, replies, and durable
threads. The product UI is Flutter; messages are stored locally in SQLite and
the remote mail boundary is ready for a future Gmail implementation.

## Current Vertical Slice

- Write a new letter. Sending it creates a thread.
- Open a thread and reply to its latest or any older message.
- Preserve the exact parent message relationship for every reply.
- Persist threads and messages in SQLite.
- Search subjects and bodies through FTS5 with a reliable substring fallback.
- Run the same product code on iOS, Android, and Web.

Gmail authentication and synchronization are intentionally not connected yet.
`MailGateway` is the boundary for that work; local writing does not depend on
remote credentials.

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

- iOS requires a complete Xcode installation and CocoaPods.
- Android requires Android Studio or an Android SDK configured for Flutter.
- Gmail will require a Google Cloud OAuth client and verified Gmail scopes when
  the app moves beyond personal/TestFlight use.
