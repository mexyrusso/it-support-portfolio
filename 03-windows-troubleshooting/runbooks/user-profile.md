# Runbook: User Profile Issues

[← Back to Windows troubleshooting](../README.md)

**Symptoms:** "You've been signed in with a temporary profile", desktop and files missing, settings reset every login.

## Temporary profile

1. Have the user **sign out and restart** once — sometimes a file lock clears.
2. Sign in as an admin. Find the user's SID:
   ```powershell
   Get-CimInstance Win32_UserAccount -Filter "Name='jsmith'" | Select Name, SID
   ```
3. Open `regedit` → `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList`.
   **Export the key first** (backup).
4. Look for the user's SID:
   - Two keys, one ending in **`.bak`** → the `.bak` one is the real profile. Rename the one without `.bak` to `.old`, remove `.bak` from the real one.
   - In the real profile key set **`State` = 0** and **`RefCount` = 0**.
   - Check `ProfileImagePath` points to `C:\Users\jsmith`.
5. Restart and have the user sign in.

## Create a fresh profile (when the old one is corrupted)

1. Confirm the user's files are backed up (OneDrive or copy `C:\Users\jsmith`).
2. System Properties → Advanced → **User Profiles → Settings** → delete the profile (or rename the folder to `jsmith.old` and delete its ProfileList key).
3. User signs in → new profile is created.
4. Copy back Desktop, Documents, Downloads, browser favourites. Re-set Outlook and OneDrive sign-in.

## Files "missing" but profile is fine

- Check OneDrive **Known Folder Move** — files may be in `C:\Users\jsmith\OneDrive - Company\Desktop`.
- Check for folder redirection GPO pointing to a server share that's offline.
- Search: `Get-ChildItem C:\Users\jsmith -Recurse -Filter "*report*" -ErrorAction SilentlyContinue`

## Escalate if

- Profile issue affects many users (likely GPO, roaming profile server or FSLogix issue)
- Data appears lost and isn't in OneDrive/backup
