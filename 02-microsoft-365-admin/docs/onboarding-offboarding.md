# Microsoft 365 Onboarding & Offboarding

[← Back to M365 project](../README.md)

## Onboarding checklist (new starter)

| # | Step | Where | Done |
|---|---|---|---|
| 1 | Confirm approved request (manager, start date, role, department) | Ticket | ☐ |
| 2 | Create user — display name, UPN, usage location `CA` | M365 admin → Users → Add user, or `New-M365User.ps1` | ☐ |
| 3 | Add to licence group (e.g. `LIC-M365-BusinessPremium`) | Entra → Groups | ☐ |
| 4 | Add to department security group and Teams team | Entra / Teams admin | ☐ |
| 5 | Add to distribution lists and shared mailboxes per role | Exchange admin | ☐ |
| 6 | Set manager, job title, department, office | User properties | ☐ |
| 7 | Prepare device — Intune enrolment / Autopilot or domain join | Intune / AD | ☐ |
| 8 | Send welcome info to manager (not to the new user's mailbox) with first-logon steps | Email to manager | ☐ |
| 9 | First day: user signs in, sets password, registers MFA (Authenticator) | With user | ☐ |
| 10 | Confirm Outlook, Teams, OneDrive sync and printer work; close ticket | With user | ☐ |

## Offboarding checklist (leaver)

Run on the leave date/time HR confirms. For a **sudden or hostile exit**, do steps 1–3 immediately.

| # | Step | Command / location | Done |
|---|---|---|---|
| 1 | Block sign-in | `Update-MgUser -UserId <upn> -AccountEnabled:$false` | ☐ |
| 2 | Reset password | M365 admin → Reset password | ☐ |
| 3 | Revoke all sessions | `Revoke-MgUserSignInSession -UserId <upn>` | ☐ |
| 4 | Remove MFA methods and registered devices | Entra → User → Authentication methods / Devices | ☐ |
| 5 | Set auto-reply (if manager requests) | Exchange admin → Mailbox → Automatic replies | ☐ |
| 6 | Convert mailbox to shared, give manager Full Access | `Set-Mailbox <upn> -Type Shared` · `Add-MailboxPermission` | ☐ |
| 7 | Transfer OneDrive files to manager | M365 admin → User → OneDrive → Create link to files | ☐ |
| 8 | Remove from groups, Teams and distribution lists | Entra / Exchange | ☐ |
| 9 | Remove licence (after mailbox converted) | Remove from licence group | ☐ |
| 10 | Wipe or retire company device; collect hardware | Intune → Devices → Wipe / Retire | ☐ |
| 11 | Disable on-prem AD account and move to *Disabled Users* OU (hybrid) | `Disable-ADAccount` | ☐ |
| 12 | Record everything in the ticket; schedule deletion per retention policy | Ticket | ☐ |

> Mailbox conversion must happen **before** the licence is removed, or the mailbox goes into a 30-day deleted state.
