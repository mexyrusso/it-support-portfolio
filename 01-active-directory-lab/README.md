# 01 · Active Directory & Windows Server 2022 Lab

[← Back to portfolio home](../README.md)

## Goal

Build a small business domain from scratch and run it the way a service desk would: create users, manage groups, push policy, and fix the problems users actually call about (lockouts, password resets, "I can't log in", missing drives).

## Environment

![Lab topology](diagrams/lab-topology.svg)

| Host | Role | OS | IP |
|---|---|---|---|
| DC01 | AD DS, DNS, DHCP | Windows Server 2022 | 10.10.10.10 (static) |
| WS01 | Domain client | Windows 11 Pro | DHCP (10.10.10.100–200) |
| WS02 | Domain client | Windows 11 Pro | DHCP |

Domain: `corp.emmalab.local` · NetBIOS: `CORP`

## What I built

1. **Prepared the server** — static IP, renamed to `DC01`, set DNS to itself, installed updates
2. **Installed AD DS and promoted the DC** — new forest `corp.emmalab.local`
3. **Configured DNS** — forward lookup zone (AD-integrated), reverse zone `10.10.10.in-addr.arpa`, forwarders to `1.1.1.1` / `8.8.8.8`
4. **Configured DHCP** — scope `10.10.10.100–200`, options 003 (router), 006 (DNS), 015 (domain name); authorized in AD
5. **Designed the OU structure** — departments, separate OUs for workstations, servers, service accounts and disabled users ([script](scripts/Create-OUStructure.ps1))
6. **Bulk-created 25 users from CSV** with department groups ([script](scripts/New-BulkADUsers.ps1), [sample CSV](scripts/users.csv))
7. **Joined Windows 11 clients** to the domain and moved them to the Workstations OU
8. **Built Group Policy** — password and lockout policy, mapped drives, desktop restrictions ([GPO baseline](docs/gpo-baseline.md))
9. **Created a shared folder** with group-based NTFS permissions (AGDLP model)

## Key commands

```powershell
# Install AD DS and promote a new forest
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "corp.emmalab.local" -DomainNetbiosName "CORP" -InstallDns

# DHCP scope
Install-WindowsFeature DHCP -IncludeManagementTools
Add-DhcpServerv4Scope -Name "Corp-LAN" -StartRange 10.10.10.100 -EndRange 10.10.10.200 -SubnetMask 255.255.255.0
Set-DhcpServerv4OptionValue -ScopeId 10.10.10.0 -Router 10.10.10.1 -DnsServer 10.10.10.10 -DnsDomain "corp.emmalab.local"
Add-DhcpServerInDC -DnsName "DC01.corp.emmalab.local" -IPAddress 10.10.10.10

# Join a client to the domain (run on the client)
Add-Computer -DomainName "corp.emmalab.local" -OUPath "OU=Workstations,OU=Corp,DC=corp,DC=emmalab,DC=local" -Restart
```

## Everyday help desk tasks in AD

| Task | ADUC (GUI) | PowerShell |
|---|---|---|
| Unlock account | User → Account tab → *Unlock account* | `Unlock-ADAccount -Identity jsmith` |
| Reset password | Right-click user → *Reset Password* | `Set-ADAccountPassword jsmith -Reset -NewPassword (Read-Host -AsSecureString)` then `Set-ADUser jsmith -ChangePasswordAtLogon $true` |
| Check lockout status | Account tab | `Get-ADUser jsmith -Properties LockedOut,BadLogonCount,LastBadPasswordAttempt` |
| Find locked-out users | Saved query | `Search-ADAccount -LockedOut` |
| Add to group | Member Of tab → Add | `Add-ADGroupMember "GRP-Finance" -Members jsmith` |
| Disable leaver | Right-click → *Disable Account* | `Disable-ADAccount jsmith` |

Full procedures: **[AD troubleshooting runbook](docs/ad-troubleshooting.md)**

## Screenshots

See [screenshots/](screenshots/) for evidence of each build step.

## What I learned

- DNS is the first thing to check when anything AD-related breaks. Clients must point to the DC for DNS, not to the router.
- Keeping users, computers and service accounts in separate OUs makes GPO targeting simple and avoids surprises.
- Password resets should always force a change at next logon and be logged in the ticket.
