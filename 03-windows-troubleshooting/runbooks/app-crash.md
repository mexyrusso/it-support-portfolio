# Runbook: Application Crashes (Office, Teams, others)

[← Back to Windows troubleshooting](../README.md)

## Steps

1. **Get the details** — which app, what they were doing, exact error. Does it happen with every file or just one?
2. **Check Event Viewer → Windows Logs → Application** for **Event ID 1000** (Application Error) and **1026** (.NET Runtime). Note the *Faulting module* — that tells you where to look.
3. **Restart the app and the PC.** Check for app updates.

## Microsoft Office

| Step | Action |
|---|---|
| Safe mode | Run `outlook.exe /safe` (or `excel /safe`, `winword /safe`). If it works, an **add-in** is the cause → File → Options → Add-ins → disable COM add-ins one at a time |
| Quick repair | Settings → Apps → Microsoft 365 → Modify → **Quick Repair** (no internet needed) |
| Online repair | Same place → **Online Repair** (reinstalls Office, takes longer) |
| Outlook profile | Control Panel → Mail → Show Profiles → Add a new profile |
| Outlook data file | Run `SCANPST.EXE` on the OST/PST, or delete the OST to rebuild it (cloud mailbox only) |

## Microsoft Teams (new Teams)

1. Quit Teams fully (system tray → Quit).
2. Clear the cache: Settings → Apps → Microsoft Teams → Advanced options → **Reset**
   (or delete `%LocalAppData%\Packages\MSTeams_8wekyb3d8bbwe\LocalCache\Microsoft\MSTeams`).
3. Sign back in.

## Any application

- Run as a different user — if it works, it's a profile/settings issue.
- Repair or reinstall from Settings → Apps (or Company Portal / Software Center if managed).
- Check it isn't being blocked by antivirus (Defender → Protection history).

## Escalate if

- Crash affects many users after an update → app owner / vendor
- Line-of-business app → app support team with Event ID 1000 details attached
