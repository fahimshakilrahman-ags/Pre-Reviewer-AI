# Supabase backend foundation

This folder contains the first database/storage migration for PeerReview AI.

## What this migration does

- Creates a manuscript metadata table with Row Level Security (RLS).
- Restricts each signed-in user to their own manuscript rows.
- Creates a **private** `manuscripts` Storage bucket.
- Limits individual files to 50 MiB and an explicit MIME allowlist.
- Restricts object operations to paths beginning with the authenticated user's UUID.

Object path format:

`<user-uuid>/<manuscript-uuid>/<filename>`

## Before applying

1. Create a Supabase project in your own account.
2. Open **SQL Editor** in that project.
3. Review and run `migrations/202612290001_secure_manuscript_storage.sql`.
4. In **Authentication > Providers**, enable the sign-in methods you intend to support. For a public research tool, start with email/password and configure email confirmation.
5. In **Authentication > URL Configuration**, add the exact deployed PeerReview AI URL to the allowed redirect URLs.
6. Test with two separate accounts. Account A must not list, download, overwrite, or delete Account B's files or rows.

## Important

- This is a foundation, not a complete production security review.
- Do not upload confidential or unpublished manuscripts until access tests, deletion tests, backups, privacy terms, and incident procedures are complete.
- The Supabase publishable key may be used in browser code only with RLS correctly enabled. Never expose a Supabase secret/service-role key or any AI provider key in HTML, JavaScript, GitHub, or a public issue.
- Free-tier storage is limited and free projects may pause; review current plan limits and backup availability before inviting users.
- A 50 MiB limit is a starting safeguard, not an unlimited upload promise.
- This migration does not yet implement malware scanning, retention automation, audit logging, AI processing, journal APIs, or verified deletion workflows.

## Next implementation steps

1. Add signup/login and session handling to the frontend.
2. Add authenticated upload/download/delete flows against the private bucket.
3. Add server-side API functions with authorization, validation, rate limits, quotas, and audit events.
4. Add malware scanning and safe document parsing before any AI provider receives manuscript text.
5. Add AI review as an asynchronous job with explicit user consent and provider data-retention checks.
6. Add journal intelligence using documented metadata sources and source/date provenance.
