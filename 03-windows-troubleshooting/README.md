# 03 · Windows Troubleshooting

[← Back to portfolio home](../README.md)

## Goal

A set of runbooks for the Windows 10/11 problems that fill a help desk queue. Each one follows the same pattern so any technician can use it: **symptoms → quick checks → fix → escalate if → document**.

## My approach to any Windows ticket

1. **Get the facts** — what changed, when it started, one user or many, error message (exact text or screenshot)
2. **Reproduce it** — see the problem myself, remotely if needed
3. **Start simple** — restart, cables, updates, signed in as the right user
4. **Check the logs** — Event Viewer, Reliability Monitor
5. **Fix one thing at a time** and test after each change
6. **Document** — what I found, what fixed it, how to stop it happening again

## Runbooks

| Runbook | Typical ticket |
|---|---|
| [Slow computer](runbooks/slow-computer.md) | "My PC is really slow since this morning" |
| [Boot and startup problems](runbooks/boot-startup.md) | Boot loop, black screen, Automatic Repair, BSOD |
| [Windows Update failures](runbooks/windows-update.md) | Update stuck or failing with an error code |
| [Printer problems](runbooks/printer.md) | "It says printed but nothing came out" |
| [User profile issues](runbooks/user-profile.md) | Temporary profile, missing desktop, can't sign in |
| [Application crashes](runbooks/app-crash.md) | Outlook/Teams/Excel closes or won't open |

## Toolkit

| Tool | Use it for | How to open |
|---|---|---|
| Event Viewer | Errors and warnings with timestamps | `eventvwr.msc` |
| Reliability Monitor | Timeline of crashes and installs — great for "what changed?" | `perfmon /rel` |
| Task Manager / Resource Monitor | CPU, memory, disk, network by process | `Ctrl+Shift+Esc` / `resmon` |
| System File Checker | Repair Windows system files | `sfc /scannow` |
| DISM | Repair the Windows image SFC uses | `DISM /Online /Cleanup-Image /RestoreHealth` |
| Check Disk | File system errors | `chkdsk C: /scan` |
| msinfo32 | Full hardware and driver summary | `msinfo32` |
| Device Manager | Driver problems (yellow warnings) | `devmgmt.msc` |
| Quick Assist / Remote Desktop | Remote support with the user | `quickassist` / `mstsc` |
| Sysinternals (Process Explorer, Autoruns) | Deep process and startup checks | download from Microsoft |

## Health check script

[`Get-SystemHealth.ps1`](scripts/Get-SystemHealth.ps1) collects the first-look information for a ticket in one go — uptime, disk space, memory, top processes, pending reboot, recent critical errors — and saves it to a text file I can attach to the ticket.

```powershell
.\Get-SystemHealth.ps1               # local PC
.\Get-SystemHealth.ps1 -ComputerName WS01
```

## Screenshots

See [screenshots/](screenshots/).
