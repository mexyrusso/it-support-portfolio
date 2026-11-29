# Active Directory Troubleshooting Runbook

[← Back to AD lab](../README.md)

## 1. Account locked out

**Symptoms:** "The referenced account is currently locked out and may not be logged on to."

1. Verify the caller's identity using the approved method before touching the account.
2. Check status:
   ```powershell
   Get-ADUser jsmith -Properties LockedOut, BadLogonCount, LastBadPasswordAttempt, lockoutTime
   ```
3. Unlock: `Unlock-ADAccount jsmith`
4. **Find the source** if it keeps happening — on the DC (PDC emulator), filter the Security log for **Event ID 4740**. The *Caller Computer Name* shows where the bad attempts came from.
   ```powershell
   Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4740} -MaxEvents 20 |
       Select-Object TimeCreated, @{n='User';e={$_.Properties[0].Value}}, @{n='Source';e={$_.Properties[1].Value}}
   ```
5. Common causes: old password saved on a phone (email), mapped drive with saved credentials, Credential Manager entry, scheduled task or service running as the user.

## 2. Password reset

1. Verify identity.
2. Reset and force change at logon:
   ```powershell
   Set-ADAccountPassword jsmith -Reset -NewPassword (Read-Host -AsSecureString 'Temp password')
   Set-ADUser jsmith -ChangePasswordAtLogon $true
   Unlock-ADAccount jsmith
   ```
3. Give the temporary password through an approved channel (never by email to the same account).
4. Record in the ticket: who verified, method used, time. **Never write the password in the ticket.**

## 3. "The trust relationship between this workstation and the primary domain failed"

1. Log in with a local admin account (or cached domain admin).
2. Try repairing the secure channel without leaving the domain:
   ```powershell
   Test-ComputerSecureChannel -Verbose
   Test-ComputerSecureChannel -Repair -Credential CORP\admin.emma
   ```
3. If repair fails: remove from domain to a workgroup, restart, rejoin, restart.
4. Root cause is often a restored VM snapshot or a machine left off for a long time.

## 4. User can't log in — "There are currently no logon servers available"

1. Check network cable / Wi-Fi and IP: `ipconfig /all` — is DNS pointing to `10.10.10.10`?
2. Can the client find a DC? `nltest /dsgetdc:corp.emmalab.local`
3. Test DNS records: `nslookup -type=SRV _ldap._tcp.dc._msdcs.corp.emmalab.local`
4. On the DC, confirm services are running: `Get-Service NTDS, DNS, Netlogon, KDC`
5. Check time is in sync (Kerberos fails beyond 5 minutes of skew): `w32tm /query /status`

## 5. Mapped drive missing

1. `gpresult /r` — is *USR – Mapped Drives* applied?
2. Is the user in the target group? `Get-ADPrincipalGroupMembership jsmith | Select Name`
3. Group changes need the user to **log off and on** (new Kerberos ticket). Or run `klist purge` then `gpupdate /force`.
4. Can they reach the share? `Test-Path \\DC01\Shared`

## 6. Health checks on the DC

```powershell
dcdiag /v                      # full DC health test
repadmin /replsummary          # replication (when more than one DC)
Get-Service NTDS, DNS, Netlogon, KDC, W32Time
Get-ADDomainController -Filter * | Select Name, IPv4Address, OperationMasterRoles
```

## Useful Event IDs

| ID | Log | Meaning |
|---|---|---|
| 4740 | Security | Account locked out |
| 4625 | Security | Failed logon (check *Failure Reason* / *Sub Status*) |
| 4624 | Security | Successful logon |
| 4720 / 4726 | Security | User created / deleted |
| 4728 / 4732 | Security | Member added to global / local group |
| 5719 | System | Netlogon could not reach a DC |
| 1030 / 1058 | System | Group Policy could not read from SYSVOL |
