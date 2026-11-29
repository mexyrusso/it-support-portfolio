# Runbook: Slow Computer

[← Back to Windows troubleshooting](../README.md)

**Symptoms:** slow to start, apps freeze, fan running constantly, "Not responding".

## Quick checks (5 minutes)

1. **When did it start?** After an update, new software, or always? Check `perfmon /rel`.
2. **Uptime** — many "slow PC" tickets are fixed by a restart. Fast Startup means *Shut down* is not a real restart.
   ```powershell
   (Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
   ```
3. **Task Manager → Processes**, sort by CPU, Memory and Disk. Note the top process.
4. **Free disk space** — under 10% free on C: causes slowdowns.
   ```powershell
   Get-PSDrive C | Select-Object @{n='FreeGB';e={[math]::Round($_.Free/1GB,1)}}, @{n='UsedGB';e={[math]::Round($_.Used/1GB,1)}}
   ```

## Fixes by cause

| Finding | Fix |
|---|---|
| Disk at 100% | Check for Windows Update / Defender scan running (let it finish); run `chkdsk C: /scan`; check SMART: `Get-PhysicalDisk \| Select FriendlyName, HealthStatus, MediaType` |
| Memory over 90% | Close/restart heavy apps (browser tabs, Teams); check RAM size in `msinfo32`; request upgrade if under 8 GB |
| One process using high CPU | Restart the app; update it; if it's an unknown process, scan with Defender and check its file location |
| Low disk space | Storage Sense / Disk Cleanup (`cleanmgr`), clear `%temp%`, move files to OneDrive; find large folders with `WinDirStat` |
| Too many startup apps | Task Manager → **Startup apps** → disable non-essential (with the user's OK) |
| Slow after an update | Check Reliability Monitor; check for driver updates; uninstall the update only with approval |
| Corrupted system files | `DISM /Online /Cleanup-Image /RestoreHealth` then `sfc /scannow`, restart |
| Malware suspected | Disconnect from network, Defender full/offline scan, **escalate to Security** |

## Escalate if

- Disk health shows *Warning* / *Unhealthy* (hardware replacement)
- Malware is confirmed
- Several users report slowness at once (could be network, server or a bad update — raise a **major incident**)

## Document

Top process found, disk/memory numbers before and after, what was changed, whether the user confirmed it's fixed.
