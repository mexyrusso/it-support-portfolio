# KB-0042 · Fix "You've been signed in with a temporary profile"

[← Back to incident management](../README.md) · _Sample KB article_

| Audience | Service Desk (Tier 1–2) |
|---|---|
| Applies to | Windows 10 / 11, domain-joined PCs |
| Last reviewed | 2026-11-25 · Owner: Emma |
| Keywords | temporary profile, desktop empty, files missing, TEMP user, profile .bak |

## Symptoms

After sign-in the user sees: **"We can't sign in to your account"** or **"You've been signed in with a temporary profile."** The desktop is empty and files seem to be gone. Changes are lost at sign-out.

## Cause

Windows couldn't load the user's profile (often after a forced shutdown or an update). It creates a temporary profile instead. **The user's files are usually still on the disk.**

## Resolution

1. Tell the user their files are very likely safe and **not to save new work** until fixed.
2. Ask them to **restart** (not shut down) and sign in again. If fixed, stop here.
3. Sign in with an **admin account**.
4. Get the user's SID:
   ```powershell
   Get-CimInstance Win32_UserAccount -Filter "Name='username'" | Select Name, SID
   ```
5. Open **regedit** → `HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList`
6. **Right-click ProfileList → Export** to save a backup.
7. Find the SID:
   - If there are two keys (`SID` and `SID.bak`): rename `SID` → `SID.old`, then rename `SID.bak` → `SID`.
8. Click the `SID` key and set **State = 0** and **RefCount = 0** (create RefCount as DWORD if missing).
9. Check **ProfileImagePath** = `C:\Users\username`.
10. Restart. Have the user sign in — desktop and files should be back.

## If this doesn't work

Create a new profile and copy the data across — see [User profile runbook](../../03-windows-troubleshooting/runbooks/user-profile.md). Escalate to Tier 2 if files aren't in `C:\Users\username` or OneDrive.

## Related

INC tickets tagged *Profile* · [User profile runbook](../../03-windows-troubleshooting/runbooks/user-profile.md)
