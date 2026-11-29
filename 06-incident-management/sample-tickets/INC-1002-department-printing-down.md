# INC-1002 · Finance department can't print

[← Back to incident management](../README.md) · _Practice ticket — lab data, fictional users_

| Field | Value |
|---|---|
| Opened | 2026-11-20 10:05 · Portal (3 tickets merged) |
| Affected | Finance — 6 users, printer **FIN-MFP01** (10.10.10.50) |
| Category | Hardware / Printing |
| Priority | **P2** — Impact Medium (department) × Urgency High (month-end invoices due) |
| Assigned | Emma — Service Desk |

**Summary:** No one in Finance can print to FIN-MFP01. Jobs show "Printing" then "Error". Other printers OK.

## Work notes

| Time | Action | Result |
|---|---|---|
| 10:07 | Merged 2 duplicate tickets into this one; replied to all 3 callers with one update | Single ticket |
| 10:10 | Printer panel (via Finance lead on Teams video): no errors, has paper/toner | Printer itself OK |
| 10:12 | From WS01: `ping 10.10.10.50` replies; `Test-NetConnection 10.10.10.50 -Port 9100` **True** | Network path OK |
| 10:15 | On print server: queue FIN-MFP01 has 41 jobs; first job 312 MB PDF stuck in *Error – Printing* | **Stuck job blocking queue** |
| 10:18 | Workaround sent: print to FIN-MFP02 (next room) | Users unblocked |
| 10:22 | `Stop-Service Spooler` → removed stuck job files → `Start-Service Spooler` on print server | Queue cleared — remaining 40 jobs printed |
| 10:30 | Test page from 2 PCs | Printed |
| 10:35 | Updated all 6 users | Confirmed by Finance lead 10:40 |

## Resolution

- **Root cause:** A very large PDF (312 MB, scanned images) failed to render on the printer and blocked the queue.
- **Fix:** Cleared stuck job and restarted Spooler on print server.
- **User confirmed:** Yes, 10:40. Total impact 35 min, 18 min after workaround.
- **Follow-up:** Second similar outage this month → raised **PRB-0007** and held a short review: [PIR-INC-1002](PIR-INC-1002.md).
