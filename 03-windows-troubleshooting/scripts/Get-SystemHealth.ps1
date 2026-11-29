<#
.SYNOPSIS
    First-look health check for a Windows PC. Read-only.

.DESCRIPTION
    Collects the information I need at the start of most Windows tickets:
    OS and uptime, CPU/memory use, disk space, top processes, pending reboot,
    stopped automatic services, and the last 24 hours of critical/error events.
    Saves a text report that can be attached to the ticket.

.EXAMPLE
    .\Get-SystemHealth.ps1
    .\Get-SystemHealth.ps1 -ComputerName WS01 -OutputFolder C:\Temp
#>
[CmdletBinding()]
param(
    [string] $ComputerName = $env:COMPUTERNAME,
    [string] $OutputFolder = $env:TEMP
)

$scriptBlock = {
    $os  = Get-CimInstance Win32_OperatingSystem
    $cs  = Get-CimInstance Win32_ComputerSystem
    $cpu = (Get-CimInstance Win32_Processor | Measure-Object LoadPercentage -Average).Average

    $pendingReboot = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or
                     (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')

    [pscustomobject]@{
        Summary = [pscustomobject]@{
            Computer      = $env:COMPUTERNAME
            OS            = "$($os.Caption) ($($os.BuildNumber))"
            Model         = "$($cs.Manufacturer) $($cs.Model)"
            UptimeDays    = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 1)
            CPUPercent    = $cpu
            MemoryUsedPct = [math]::Round((1 - $os.FreePhysicalMemory / $os.TotalVisibleMemorySize) * 100, 0)
            TotalRAMGB    = [math]::Round($cs.TotalPhysicalMemory / 1GB, 1)
            PendingReboot = $pendingReboot
        }
        Disks = Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
            [pscustomobject]@{
                Drive   = $_.DeviceID
                SizeGB  = [math]::Round($_.Size / 1GB, 0)
                FreeGB  = [math]::Round($_.FreeSpace / 1GB, 1)
                FreePct = [math]::Round($_.FreeSpace / $_.Size * 100, 0)
            }
        }
        TopProcesses = Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 5 `
            Name, Id, @{n = 'MemoryMB'; e = { [math]::Round($_.WorkingSet64 / 1MB, 0) } }, @{n = 'CPUsec'; e = { [math]::Round($_.CPU, 0) } }
        StoppedAutoServices = Get-CimInstance Win32_Service -Filter "StartMode='Auto' AND State<>'Running'" |
            Select-Object Name, DisplayName, State
        RecentErrors = Get-WinEvent -FilterHashtable @{ LogName = 'System', 'Application'; Level = 1, 2; StartTime = (Get-Date).AddDays(-1) } `
                -MaxEvents 15 -ErrorAction SilentlyContinue |
            Select-Object TimeCreated, LogName, Id, ProviderName, @{n = 'Message'; e = { ($_.Message -split "`n")[0] } }
    }
}

if ($ComputerName -eq $env:COMPUTERNAME) {
    $data = & $scriptBlock
}
else {
    $data = Invoke-Command -ComputerName $ComputerName -ScriptBlock $scriptBlock
}

$report = @(
    "=== System Health Report: $ComputerName  ($(Get-Date -Format 'yyyy-MM-dd HH:mm')) ==="
    ($data.Summary      | Format-List | Out-String)
    "--- Disks ---";                   ($data.Disks               | Format-Table -AutoSize | Out-String)
    "--- Top 5 processes by memory ---"; ($data.TopProcesses     | Format-Table -AutoSize | Out-String)
    "--- Automatic services not running ---"; ($data.StoppedAutoServices | Format-Table -AutoSize | Out-String)
    "--- Critical/Error events, last 24h ---"; ($data.RecentErrors | Format-Table -AutoSize -Wrap | Out-String)
)

$report | Write-Output

foreach ($d in $data.Disks | Where-Object FreePct -lt 10) {
    Write-Warning "Drive $($d.Drive) has only $($d.FreePct)% free."
}
if ($data.Summary.PendingReboot) { Write-Warning 'A restart is pending.' }

$file = Join-Path $OutputFolder ("Health_{0}_{1:yyyyMMdd_HHmm}.txt" -f $ComputerName, (Get-Date))
$report | Out-File $file -Encoding utf8
Write-Host "Report saved: $file" -ForegroundColor Cyan
