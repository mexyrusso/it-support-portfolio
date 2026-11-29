# Group Policy Baseline

[← Back to AD lab](../README.md)

| GPO | Linked to | Settings | Why |
|---|---|---|---|
| **Default Domain Policy** (edited) | Domain | Min password length 12 · history 24 · max age 90 days · complexity on · lockout after 5 bad attempts · lockout duration 15 min · reset counter 15 min | Password and lockout policy only works at domain level for domain accounts |
| **WS – Security Baseline** | Workstations OU | Screen lock after 10 min · disable guest account · Windows Firewall on (all profiles) · block USB storage (Removable Storage Access) | Basic endpoint hardening |
| **USR – Mapped Drives** | Users OU | Drive maps (Group Policy Preferences, item-level targeting by group): `S:` → `\\DC01\Shared`, `F:` → `\\DC01\Finance` (GRP-Finance only) | Users get the right drives without manual setup |
| **USR – Desktop Settings** | Users OU | Company wallpaper · block Control Panel for non-IT · redirect Documents to `\\DC01\Home$\%USERNAME%` | Consistent desktop, files backed up on server |
| **WS – Windows Update** | Workstations OU | Auto download and schedule install 3:00 AM · active hours 7 AM–7 PM | Patching without disrupting work |

## Commands used

```powershell
# Create and link a GPO
New-GPO -Name "WS - Security Baseline" | New-GPLink -Target "OU=Workstations,OU=Corp,DC=corp,DC=emmalab,DC=local"

# On a client: apply now and confirm what applied
gpupdate /force
gpresult /r                    # summary for current user and computer
gpresult /h C:\Temp\gp.html    # full HTML report

# On the DC: report on one GPO
Get-GPOReport -Name "WS - Security Baseline" -ReportType Html -Path C:\Temp\ws-baseline.html

# Back up all GPOs before changes
Backup-GPO -All -Path C:\GPOBackups
```

## Troubleshooting a GPO that is not applying

1. Run `gpresult /r` on the client — is the GPO listed under *Applied* or *Denied*? Note the reason.
2. Check the object is in the OU the GPO is linked to (user GPOs → user's OU; computer GPOs → computer's OU).
3. Check **Security Filtering** — `Authenticated Users` or the target group needs *Read* and *Apply*.
4. Check for a **WMI filter** or **Block Inheritance** on the OU.
5. Check DNS and DC reachability: `nltest /dsgetdc:corp.emmalab.local`
6. Look in **Event Viewer → Applications and Services Logs → Microsoft → Windows → GroupPolicy → Operational**.
7. Computer settings need a restart; some user settings (drive maps, folder redirection) need a log off/on.
