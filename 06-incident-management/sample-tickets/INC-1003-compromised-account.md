# INC-1003 · Phishing link clicked — possible compromised account

[← Back to incident management](../README.md) · _Practice ticket — lab tenant, fictional user_

| Field | Value |
|---|---|
| Opened | 2026-11-24 14:12 · Phone |
| Affected | Daniel Walker, Sales · 1 user (risk to whole tenant) |
| Category | Security |
| Priority | **P1** — security incident with likely active compromise |
| Assigned | Emma — Service Desk → **Security** |

**Summary:** User entered his password on a fake "Microsoft 365 – shared document" page, then approved an MFA prompt he didn't expect. Colleagues report receiving odd emails from him.

## Work notes

| Time | Action | Result |
|---|---|---|
| 14:13 | Raised P1, notified Security lead and IT manager (Teams + call) | Security engaged 14:16 |
| 14:14 | Told user: don't delete the email, don't log off, leave laptop on but disconnect Wi-Fi | Evidence kept |
| 14:15 | **Blocked sign-in** in M365 admin | Done |
| 14:16 | **Reset password**, then `Revoke-MgUserSignInSession` | All sessions revoked |
| 14:18 | Entra sign-in logs: successful sign-in 13:58 from an unfamiliar country, using the approved MFA | Compromise confirmed |
| 14:20 | `Get-InboxRule` — found a rule named "." moving all mail with "invoice" to RSS Feeds folder and forwarding to an external address | Rule exported to ticket, then removed |
| 14:22 | Removed unknown MFA method registered at 14:01 | Done |
| 14:25 | Message trace: 214 emails sent from user's account 13:59–14:15 to internal and external contacts | List exported for Security |
| 14:30 | Handed over to Security with timeline, sign-in log export, rule export, message trace | Security owns from here |
| 15:10 | Security: reported phishing URL, purged phishing emails from all mailboxes, sent staff warning | — |
| 15:40 | With Security approval: re-enabled account, user re-registered MFA (number matching) on a verified phone | User working |

## Resolution

- **Root cause:** Credential phishing + MFA fatigue approval.
- **Containment:** Sign-in blocked within 3 minutes of call; sessions revoked; malicious inbox rule and MFA method removed.
- **Follow-up:** Security to review Conditional Access (block legacy auth, require number matching — done), user enrolled in phishing refresher training. PIR scheduled.

> **What I'd tell the user:** "You did the right thing calling straight away — that let us lock things down fast."
