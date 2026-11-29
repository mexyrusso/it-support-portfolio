# Priority & SLA Matrix

[← Back to incident management](../README.md)

## Step 1 — Impact × Urgency

|  | **Urgency: High** (work stopped, no workaround) | **Urgency: Medium** (work slowed, workaround exists) | **Urgency: Low** (inconvenience) |
|---|---|---|---|
| **Impact: High** (whole site / critical service / many users) | **P1 Critical** | **P2 High** | **P3 Medium** |
| **Impact: Medium** (team or department) | **P2 High** | **P3 Medium** | **P4 Low** |
| **Impact: Low** (one user) | **P3 Medium** | **P4 Low** | **P4 Low** |

**Always P1:** confirmed security incident with active compromise, full email/network outage, safety-related systems down.
**Bump up one level:** VIP or time-critical business event (payroll day, a client demo) — note why in the ticket.

## Step 2 — Targets

| Priority | Example | First response | Update user every | Resolve target |
|---|---|---|---|---|
| **P1 Critical** | Email down for everyone; ransomware | 15 min | 30 min | 4 hours |
| **P2 High** | A department can't print or use a key app | 30 min | 2 hours | 8 business hours |
| **P3 Medium** | One user's Outlook crashes, workaround via web | 4 business hours | Daily | 3 business days |
| **P4 Low** | New mouse; how-to question | 1 business day | On change | 5 business days |

## Step 3 — Escalation

| Trigger | Action |
|---|---|
| Can't resolve within Tier 1 scope or 30 min of work (P3/P4) | Functional escalation to Tier 2 with full notes |
| 75% of resolve target used | Notify team lead |
| Any P1 | Notify on-call lead/IT manager immediately |
| Security suspected (phishing clicked, unknown admin, malware) | Escalate to Security right away — don't wipe evidence |
| User unhappy with progress | Team lead informed; agree next update time |

## Service requests (not incidents)

| Request | Target |
|---|---|
| Password reset / unlock | 30 min (after identity check) |
| New user account | 2 business days with approved request |
| Software install (approved list) | 2 business days |
| Access to shared mailbox / folder | 1 business day after owner approval |
| New hardware | 5–10 business days |
