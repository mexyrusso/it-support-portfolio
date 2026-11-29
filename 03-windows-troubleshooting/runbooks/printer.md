# Runbook: Printer Problems

[← Back to Windows troubleshooting](../README.md)

## First questions

- One user or everyone on that printer? (Everyone = printer/server problem. One user = PC problem.)
- Any error on the printer's display? Paper, toner, jam?
- Network printer, shared from a print server, or USB?

## Steps

1. **Check the printer itself** — powered on, online, no errors, has paper. Print a test/config page from its panel.
2. **Can the PC reach it?**
   ```powershell
   Test-NetConnection 10.10.10.50 -Port 9100     # raw printing port
   ping 10.10.10.50
   ```
3. **Clear the print queue** (stuck job blocks everything behind it):
   ```powershell
   Stop-Service Spooler -Force
   Remove-Item C:\Windows\System32\spool\PRINTERS\* -Force
   Start-Service Spooler
   ```
4. **Check the default printer** and that the user is printing to the right one (and not "Microsoft Print to PDF").
5. **Remove and re-add** the printer:
   ```powershell
   Get-Printer | Select Name, PortName, DriverName
   Remove-Printer -Name "Office-MFP"
   Add-Printer -ConnectionName "\\PRINTSRV01\Office-MFP"
   ```
6. **Driver problems** — garbled output or crashes usually mean a wrong driver. Install the vendor's universal driver.

## Escalate if

- Hardware fault (jams repeat, error codes on device) → vendor/managed print service
- All users affected and the print server is the cause → server team
- Need a driver deployed to many PCs → GPO/Intune

## Document

Printer name/IP, error seen, whether the queue was cleared, driver version installed.
