# Post-Incident Review · INC-1002 Finance printing outage

[← Back to incident management](../README.md) · _Practice review — lab scenario_

| Field | |
|---|---|
| Priority | P2 |
| Service | Printing — FIN-MFP01 |
| Detected / resolved | 2026-11-20 10:05 / 10:40 (35 min; workaround at 10:18) |
| Users affected | 6 (Finance) |
| Related | PRB-0007 · similar incident INC-0988 on 2026-11-06 |

## Summary

A 312 MB scanned PDF failed to print and blocked the Finance print queue during month-end. Clearing the queue fixed it. This was the second time this month.

## Timeline

| Time | Event |
|---|---|
| 10:01 | First failed print (from print server log) |
| 10:05 | First ticket; two more by 10:07 — merged |
| 10:15 | Stuck job identified on print server |
| 10:18 | Workaround: print to FIN-MFP02 |
| 10:22 | Spooler restarted, queue cleared |
| 10:40 | Finance lead confirmed resolved |

## Root cause (5 Whys)

1. Why couldn't Finance print? → Queue blocked by one job in error.
2. Why was the job in error? → Printer ran out of memory rendering a 312 MB PDF.
3. Why was the PDF so large? → Invoices scanned at 600 dpi colour.
4. Why 600 dpi colour? → The scanner's default profile was changed during a firmware update.
5. Why wasn't it noticed? → No check of scanner settings after firmware updates.

## What went well

- Tickets merged quickly, one message to all users
- Workaround offered within 13 minutes

## What could be better

- No alert for stuck print jobs — users found it first
- Same issue two weeks earlier was closed without looking for a cause

## Actions

| # | Action | Owner | Due | Status |
|---|---|---|---|---|
| 1 | Reset scanner profile to 300 dpi greyscale PDF | Emma | 2026-11-21 | Done |
| 2 | Add "check scan profiles" to printer firmware update checklist | Print vendor contact | 2026-11-30 | Open |
| 3 | Scheduled task on print server: alert service desk if a job is in error for more than 5 min | Tier 2 | 2026-12-05 | Open |
| 4 | KB article for Tier 1: clearing a stuck print queue on the server | Emma | 2026-11-25 | Done |
