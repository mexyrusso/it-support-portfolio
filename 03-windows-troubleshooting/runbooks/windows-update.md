# Runbook: Windows Update Failures

[← Back to Windows troubleshooting](../README.md)

**Symptoms:** update stuck at a percentage, "Some update files are missing or have problems", error codes like `0x80070002`, `0x800f0922`, `0x80073712`.

## Steps

1. **Note the error code and KB number** (Settings → Windows Update → Update history).
2. **Basics:** restart, check free disk space (need ~20 GB for feature updates), check internet/VPN.
3. **Run the troubleshooter:** Settings → System → Troubleshoot → Other troubleshooters → Windows Update.
4. **Repair system files:**
   ```cmd
   DISM /Online /Cleanup-Image /RestoreHealth
   sfc /scannow
   ```
5. **Reset Windows Update components** (admin Command Prompt):
   ```cmd
   net stop wuauserv
   net stop bits
   net stop cryptsvc
   ren C:\Windows\SoftwareDistribution SoftwareDistribution.old
   ren C:\Windows\System32\catroot2 catroot2.old
   net start cryptsvc
   net start bits
   net start wuauserv
   ```
6. **Check the log:**
   ```powershell
   Get-WindowsUpdateLog    # creates WindowsUpdate.log on the Desktop
   ```
7. **Install manually** from the Microsoft Update Catalog using the KB number.

## Common error codes

| Code | Usual meaning | Try |
|---|---|---|
| 0x80070002 / 0x80070003 | Files missing | Reset components (step 5) |
| 0x80073712 | Component store damaged | DISM RestoreHealth |
| 0x800f0922 | Can't reach update server / VPN, or System Reserved partition full | Disconnect VPN, check partition |
| 0x80240034 | Download failed | Check network, clear SoftwareDistribution |
| 0x8024402c | Proxy/firewall blocking | Check proxy settings: `netsh winhttp show proxy` |

## Escalate if

- Same update fails on many devices (likely a WSUS/Intune policy or bad update — tell the patching team)
- Device is managed by WSUS/Intune and shows "Some settings are managed by your organization" — check the policy before changing anything locally
