# 06 · IT Incident Management & Technical Documentation

[← Back to portfolio home](../README.md)

## Goal

Show how I handle a ticket from first contact to closure, and how I write things down so the next person doesn't have to start from zero. The process follows common ITIL practice (incident, request, problem, change) — adapted to a small or mid-size service desk.

## Contents

| Section | What's in it |
|---|---|
| [Incident lifecycle](docs/incident-lifecycle.md) | Steps from logging to closure, with what "good" looks like at each step |
| [Priority & SLA matrix](docs/priority-matrix.md) | Impact × urgency → P1–P4, response and resolution targets, escalation rules |
| [Communication guide](docs/communication-guide.md) | How to talk to users, write ticket updates and send outage notices |
| **Templates** | [Incident ticket](templates/incident-ticket-template.md) · [KB article](templates/kb-article-template.md) · [Post-incident review](templates/post-incident-review-template.md) · [Outage notice](templates/outage-notice-template.md) |
| **Sample tickets** | [P3 Outlook password prompts](sample-tickets/INC-1001-outlook-password-prompts.md) · [P2 Department can't print](sample-tickets/INC-1002-department-printing-down.md) · [P1 Phishing / compromised account](sample-tickets/INC-1003-compromised-account.md) |
| **Sample KB article** | [KB-0042: Fix "signed in with a temporary profile"](sample-tickets/KB-0042-temporary-profile.md) |
| **Sample post-incident review** | [PIR for INC-1002](sample-tickets/PIR-INC-1002.md) |

## How I work a ticket

1. **Log it properly** — who, what, when, impact, exact error. One issue per ticket.
2. **Set the priority** using the [matrix](docs/priority-matrix.md), not on how loud the caller is.
3. **Search first** — known errors and KB articles before starting from scratch.
4. **Troubleshoot and update the ticket as I go** — another technician should be able to pick it up mid-way.
5. **Escalate with everything attached** — steps tried, results, logs, screenshots. No "please look at this."
6. **Confirm with the user** before closing. Resolution notes say what fixed it in plain words.
7. **Write or update a KB article** if it's likely to happen again.

## Good vs. weak ticket notes

| Weak | Good |
|---|---|
| "Fixed printer." | "Print queue on WS14 had a stuck 300-page job. Stopped Spooler, cleared `spool\PRINTERS`, restarted. Test page printed. User confirmed at 10:42." |
| "User can't log in, reset pw." | "Account locked (Event 4740, source: user's old phone). Verified identity via callback. Unlocked; user removed old password from phone mail app. No lockouts in 30 min." |
| "Escalated to network." | "Escalated to Network team: 12 users on 3rd floor have no network since 09:10. All get 169.254 addresses. Other floors fine. Suspect switch/DHCP relay on 3F. Outputs attached." |

## Screenshots

Sample tickets are written in Markdown so they render here. They can also be built in a ticketing tool (e.g. a free-tier ServiceNow developer instance, Jira Service Management or osTicket) and screenshots added to this folder.
