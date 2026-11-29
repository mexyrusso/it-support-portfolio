# 05 · PowerShell Automation

[← Back to portfolio home](../README.md)

## Goal

Turn repeat service desk tasks into scripts that are **quick, consistent and safe**: every script that changes something supports `-WhatIf`, logs what it did, and can be attached to the ticket as evidence.

## Scripts

| Script | Problem it solves | Changes things? |
|---|---|---|
| [`Invoke-UserOffboarding.ps1`](scripts/Invoke-UserOffboarding.ps1) | Leaver process in one step: disable, reset password, strip groups (saved first), move to Disabled OU, log | Yes — `-WhatIf` supported |
| [`Get-StaleADAccounts.ps1`](scripts/Get-StaleADAccounts.ps1) | Finds users and computers not used in 90+ days for clean-up review | No (report) |
| [`Get-LockedOutUsers.ps1`](scripts/Get-LockedOutUsers.ps1) | Lists locked accounts and the PC causing the lockout (Event 4740) | No (report); `-Unlock` optional |
| [`Get-DiskSpaceReport.ps1`](scripts/Get-DiskSpaceReport.ps1) | Checks free space across many PCs/servers and flags low drives | No (report) |
| [`Get-InstalledSoftware.ps1`](scripts/Get-InstalledSoftware.ps1) | Lists installed software from the registry (faster and safer than `Win32_Product`) | No (report) |
| [`Get-ADGroupMembershipReport.ps1`](scripts/Get-ADGroupMembershipReport.ps1) | Exports members of groups for access reviews | No (report) |

More scripts in other projects: [bulk AD users](../01-active-directory-lab/scripts/New-BulkADUsers.ps1) · [M365 new user](../02-microsoft-365-admin/scripts/New-M365User.ps1) · [system health](../03-windows-troubleshooting/scripts/Get-SystemHealth.ps1) · [network path test](../04-network-troubleshooting/scripts/Test-NetworkPath.ps1)

## Standards I follow

- **Comment-based help** at the top of every script (`Get-Help .\script.ps1 -Full` works)
- **`[CmdletBinding(SupportsShouldProcess)]`** so `-WhatIf` and `-Confirm` work on anything that makes changes
- **Read-only by default** — reports never change anything
- **No passwords in code** — use `Read-Host -AsSecureString` or a secrets vault
- **Logging** — transcripts or CSV output saved with a timestamp for the ticket
- **Error handling** — `try/catch` with clear messages, so one failure doesn't stop a whole batch

## Example: offboarding with a preview first

```powershell
# See exactly what would happen
.\Invoke-UserOffboarding.ps1 -SamAccountName jsmith -TicketNumber INC0012345 -WhatIf

# Run it for real
.\Invoke-UserOffboarding.ps1 -SamAccountName jsmith -TicketNumber INC0012345
```

## Running the scripts

```powershell
# Allow local scripts for this session only
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned

# AD scripts need RSAT
Add-WindowsCapability -Online -Name Rsat.ActiveDirectory.DS-LDS.Tools~~~~0.0.1.0

# Microsoft 365 scripts
Install-Module Microsoft.Graph, ExchangeOnlineManagement -Scope CurrentUser
```

## Time saved (lab estimate)

| Task | Manual | Scripted |
|---|---|---|
| Offboard one user (AD part) | ~10 min of clicks | under 1 min |
| Create 25 users with groups | ~60 min | ~2 min |
| Disk space check on 20 PCs | ~40 min | ~1 min |

## Screenshots

See [screenshots/](screenshots/).
