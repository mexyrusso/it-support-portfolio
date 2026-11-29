# 02 · Microsoft 365 Administration

[← Back to portfolio home](../README.md)

## Goal

Run the Microsoft 365 tasks a service desk handles every week — new starters, leavers, licences, MFA, mailbox access and Teams/SharePoint permissions — in both the admin centers and PowerShell.

## Environment

| Item | Details |
|---|---|
| Tenant | Microsoft 365 Business Premium trial / developer tenant |
| Identity | Microsoft Entra ID (cloud-only users, security groups) |
| Admin centers | Microsoft 365 admin, Entra admin, Exchange admin, Teams admin, SharePoint admin, Intune |
| PowerShell | Microsoft Graph PowerShell SDK, ExchangeOnlineManagement |

## What I did

| Area | Tasks |
|---|---|
| **User lifecycle** | Created users, assigned licences through **group-based licensing**, set usage location, reset passwords, blocked sign-in for leavers |
| **Security** | Turned on MFA with Security Defaults, then replaced with a **Conditional Access** policy (require MFA for all users, exclude break-glass account); registered Authenticator; revoked sessions for a compromised account |
| **Exchange Online** | Created a shared mailbox, gave Full Access and Send As, set up a distribution list, converted a leaver's mailbox to shared, set an out-of-office, ran a message trace |
| **Teams & SharePoint** | Created a team for a department, managed owners/members, checked external sharing settings, restored a deleted file from the recycle bin |
| **Intune (basics)** | Enrolled a Windows 11 VM, checked device compliance, ran a remote sync |

Step-by-step procedures: **[Onboarding & offboarding](docs/onboarding-offboarding.md)** · **[Common M365 tickets](docs/m365-troubleshooting.md)**

## Scripts

| Script | Purpose |
|---|---|
| [`New-M365User.ps1`](scripts/New-M365User.ps1) | Create a user, set usage location, add to licence group |
| [`Get-M365LicenseReport.ps1`](scripts/Get-M365LicenseReport.ps1) | Licences purchased vs. assigned, plus unlicensed users — useful before buying more seats |
| [`Get-MailboxAccessReport.ps1`](scripts/Get-MailboxAccessReport.ps1) | Who has Full Access / Send As on shared mailboxes |

## Key commands

```powershell
# Connect
Connect-MgGraph -Scopes "User.ReadWrite.All","Group.ReadWrite.All","Directory.Read.All"
Connect-ExchangeOnline -UserPrincipalName admin@contoso.onmicrosoft.com

# Find a user and their licences
Get-MgUser -UserId jsmith@contoso.onmicrosoft.com -Property DisplayName,AccountEnabled,UsageLocation
Get-MgUserLicenseDetail -UserId jsmith@contoso.onmicrosoft.com | Select SkuPartNumber

# Block sign-in and sign the user out everywhere (leaver or compromised account)
Update-MgUser -UserId jsmith@contoso.onmicrosoft.com -AccountEnabled:$false
Revoke-MgUserSignInSession -UserId jsmith@contoso.onmicrosoft.com

# Shared mailbox access
Add-MailboxPermission  -Identity "accounts@contoso.onmicrosoft.com" -User jsmith -AccessRights FullAccess -AutoMapping $true
Add-RecipientPermission -Identity "accounts@contoso.onmicrosoft.com" -Trustee jsmith -AccessRights SendAs -Confirm:$false

# Convert a leaver's mailbox to shared (frees the licence)
Set-Mailbox -Identity jsmith@contoso.onmicrosoft.com -Type Shared

# Message trace — "I never got the email"
Get-MessageTraceV2 -RecipientAddress jsmith@contoso.onmicrosoft.com -StartDate (Get-Date).AddDays(-2) -EndDate (Get-Date)
```

## Screenshots

See [screenshots/](screenshots/).

## What I learned

- Group-based licensing removes most "user has no mailbox" tickets — but every user needs a **usage location** first or the licence fails.
- For a compromised account the order matters: **reset password → revoke sessions → check MFA methods → check inbox rules** for forwarding.
- Converting a leaver's mailbox to shared keeps the mail and frees the licence (shared mailboxes under 50 GB don't need one).
