# Gmail Storage and Sync Plan

## Goal

ToMyself writes locally first and uses the signed-in Gmail mailbox as the
durable remote archive. A local save must never wait for the network. The app
only says a message is safe in Gmail after Gmail has accepted it or a later
reconciliation finds the same RFC Message-ID.

The MVP supports one Gmail account per local database and has no backend.

## Mail Protocol

Every ToMyself message is a UTF-8 `text/plain` RFC 2822 message sent from the
signed-in Gmail address to itself.

Stable headers:

```text
Message-ID: <LOCAL_MESSAGE_UUID@app.tomyself>
X-ToMyself-Version: 1
X-ToMyself-Thread-ID: LOCAL_THREAD_UUID
X-ToMyself-Message-ID: LOCAL_MESSAGE_UUID
X-ToMyself-Parent-ID: LOCAL_PARENT_UUID   # replies only
```

Replies additionally include:

```text
In-Reply-To: <PARENT_MESSAGE_UUID@app.tomyself>
References: <ROOT@app.tomyself> ... <PARENT@app.tomyself>
```

The subject is identical for every message in one thread. A reply request also
includes Gmail's remote `threadId`. Gmail requires the remote thread ID,
`In-Reply-To` and `References`, and a matching subject before it will place a
message into the existing Gmail thread.

The local UUIDs are the cross-device identity. Gmail message and thread IDs are
transport identifiers and may only be used after Gmail returns them.

## Local State

SQLite remains the working copy and outbox.

Message states:

- `localOnly`: saved locally while Gmail is disconnected.
- `pending`: queued and eligible for delivery.
- `sending`: one delivery attempt is in progress.
- `synced`: Gmail accepted the message or reconciliation found it.
- `failed`: a non-retryable error needs an explicit retry.

Each message stores its RFC Message-ID, Gmail message ID, attempt count, next
retry time, last attempt time, and a short user-safe error. Each thread stores
its Gmail thread ID. Account sync metadata stores the Gmail address, ToMyself
label ID, history cursor, and last successful sync times.

## Push and Idempotency

1. Save the letter and its outbox state in one SQLite transaction.
2. Return control to the writer immediately.
3. Send parent messages before replies.
4. Before retrying an uncertain request, query Gmail with
   `rfc822msgid:<LOCAL_MESSAGE_UUID@app.tomyself>`.
5. If found, record the returned Gmail IDs instead of sending again.
6. Otherwise send the MIME message and persist the receipt.
7. Apply the `ToMyself` Gmail label. If its result is uncertain, keep the local
   message pending until reconciliation finds the message and confirms the
   label without sending a duplicate.

Automatic retry delays are 5 seconds, 30 seconds, 2 minutes, 10 minutes, then
1 hour. Authentication errors wait for user action. Permanent request errors
move to `failed`. A manual retry clears the delay.

Sync runs on app start, app resume, successful Gmail connection, local writes,
and a manual retry. iOS background execution is opportunistic, so the durable
local outbox is the guarantee when the app is not running.

## Pull and Restore

Initial or recovery sync:

1. Find or create the Gmail label named `ToMyself`.
2. List every message with that label.
3. Fetch and parse each complete MIME message.
4. Keep only messages with a supported `X-ToMyself-Version`.
5. Upsert by `X-ToMyself-Message-ID` and rebuild local threads and parent links.
6. Store the newest Gmail `historyId` only after the full import commits.

Incremental sync uses `users.history.list` after the stored `historyId`. Gmail
history cursors can expire; an HTTP 404 discards the cursor and starts a full
sync. Imports are idempotent and never overwrite different local content with
the same UUID; a mismatch is quarantined for diagnostics.

## Authorization

The personal MVP uses Google Sign-In on-device and requests
`https://www.googleapis.com/auth/gmail.modify`. This single restricted scope is
needed to send, read for restore and reconciliation, and maintain the app's
label. ToMyself does not delete, archive, or edit unrelated mail.

Before sign-in can run, the Google Cloud project must enable Gmail API and have
an iOS OAuth client for bundle ID `app.tomyself.tomyself`. The downloaded
`GoogleService-Info.plist` is local credentials and must never be committed.

## Delivery Milestones

### 1. Protocol and Outbox Foundation

- Database migration and stable RFC Message-IDs.
- Transport-neutral Gmail message contract.
- Ordered outbox, reconciliation, retry, and unit tests with a fake gateway.
- Subtle per-message safety status in the thread UI.

### 2. Gmail Connect and Send

- Google Sign-In and explicit Gmail authorization.
- MIME generation and Gmail API adapter.
- New thread and reply delivery on a real account.
- Create/apply the `ToMyself` label.

### 3. Reliability

- Startup/resume/manual sync triggers.
- Retry scheduling, authentication recovery, and duplicate-send tests.
- Clear pending, failed, syncing, and safe-in-Gmail feedback.

### 4. Pull and Device Recovery

- Full labelled import and MIME parsing.
- Incremental history synchronization with 404 fallback.
- Empty-device restore and account-change safeguards.

### 5. Release Verification

- Airplane-mode, process-kill, timeout-after-send, and expired-token tests.
- Reinstall/restore test on iPhone.
- TestFlight build and a two-week personal-use trial.
