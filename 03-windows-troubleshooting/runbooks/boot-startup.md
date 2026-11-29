# Runbook: Boot & Startup Problems

[← Back to Windows troubleshooting](../README.md)

## Blue screen (BSOD)

1. Record the **stop code** (e.g. `IRQL_NOT_LESS_OR_EQUAL`, `CRITICAL_PROCESS_DIED`) and any file named (e.g. `nvlddmkm.sys` = NVIDIA driver).
2. If Windows starts: check **Reliability Monitor** and **Event Viewer → System** for *BugCheck* (Event ID 1001) and *Kernel-Power* (41).
3. Common fixes:
   - Update or roll back the driver named in the stop code (Device Manager → Driver → Roll Back)
   - Uninstall the most recent update or software
   - Run memory test: `mdsched.exe`
   - Repair system files: `DISM /Online /Cleanup-Image /RestoreHealth` then `sfc /scannow`
4. Crash dumps are in `C:\Windows\Minidump` — attach to the ticket if escalating.

## Stuck on "Automatic Repair" or boot loop

1. Let Automatic Repair finish once. If it loops, choose **Advanced options**.
2. Try in order:
   1. **Startup Repair**
   2. **Uninstall Updates** (latest quality update first)
   3. **Startup Settings → Safe Mode** — if it starts, remove the recent driver/software
   4. **System Restore** to a point before the problem
3. From **Command Prompt** in recovery:
   ```cmd
   chkdsk C: /f
   sfc /scannow /offbootdir=C:\ /offwindir=C:\Windows
   bootrec /scanos
   bootrec /rebuildbcd
   ```
   > On BitLocker devices you'll need the **recovery key** first (Entra ID → Devices, or AD → computer object → BitLocker Recovery tab). Verify the user before giving it out.
4. Last resort: **Reset this PC** (keep files) or reimage — only after confirming user data is backed up (OneDrive / file share).

## Black screen after login

1. `Ctrl+Shift+Esc` — if Task Manager opens, **File → Run new task → `explorer.exe`**.
2. `Win+Ctrl+Shift+B` restarts the graphics driver.
3. Check external monitor / docking station; try another display port.
4. Update or roll back the display driver in Safe Mode.

## Very slow startup

1. Task Manager → **Startup apps** — check *Startup impact*.
2. Event Viewer → **Applications and Services Logs → Microsoft → Windows → Diagnostics-Performance → Operational**, Event ID **100** shows boot time; 101–110 show what slowed it down.
3. Check for slow GPO processing (mapped drives to servers that no longer exist).

## Escalate if

- Hardware failure suspected (disk not detected in BIOS, repeated memory errors)
- BitLocker recovery key cannot be found
- Reimage needed and user data is not backed up
