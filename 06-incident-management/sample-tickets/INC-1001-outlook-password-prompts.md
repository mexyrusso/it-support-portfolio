# INC-1001 · Outlook keeps asking for password

[← Back to incident management](../README.md) · _Practice ticket — lab data, fictional user_

| Field | Value |
|---|---|
| Opened | 2026-11-16 08:47 · Phone |
| Caller / affected | Ava Chen, Finance · 1 user |
| Device | WS01 (Windows 11, Microsoft 365 Apps) |
| Category | Email / Authentication |
| Priority | **P3** — Impact Low (1 user) × Urgency High → P3 · workaround: Outlook on the web |
| Assigned | Emma — Service Desk Tier 1 |

**Summary:** Outlook desktop prompts for password every few minutes since Monday morning; webmail works.

## Work notes

| Time | Action | Result |
|---|---|---|
| 08:49 | Verified identity by callback to number on file | Verified |
| 08:52 | Checked account in M365 admin: enabled, not blocked, licensed. Entra sign-in logs: successful sign-ins from web, Outlook attempts failing with *interaction required* | Account OK — issue local to device |
| 08:55 | Asked what changed: user reset her password Friday (expiry) | Likely cached old credentials |
| 08:58 | Quick Assist session. Closed Outlook. Credential Manager → removed 3 `MicrosoftOffice16_Data:...` entries | Done |
| 09:01 | Settings → Accounts → Access work or school — account shows *needs attention*; signed in again with MFA | Connected |
| 09:04 | Started Outlook, signed in once | Mailbox loaded, no further prompts |
| 09:30 | Follow-up check with user | No prompts in 30 min |

## Resolution

- **Root cause:** Cached credentials from before the password change.
- **Fix:** Removed stale Office credentials; re-authenticated the work account.
- **User confirmed:** Yes, 09:30.
- **KB:** Linked existing KB-0017 "Fix Outlook repeatedly asking for a password"; added the *Access work or school* step.
- **Follow-up:** None. Noted that password-expiry tickets spike on Mondays — suggested a reminder email on Friday (sent to team lead).
