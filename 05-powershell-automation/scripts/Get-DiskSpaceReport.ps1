<#
.SYNOPSIS
    Checks free disk space on many computers and flags low drives. Read-only.

.EXAMPLE
    .\Get-DiskSpaceReport.ps1 -ComputerName WS01, WS02, DC01
    Get-Content .\computers.txt | .\Get-DiskSpaceReport.ps1 -WarningPercent 15 -ExportPath .\disk.csv
#>
[CmdletBinding()]
param(
    [Parameter(ValueFromPipeline)]
    [string[]] $ComputerName = $env:COMPUTERNAME,
    [int]      $WarningPercent = 15,
    [int]      $CriticalPercent = 5,
    [string]   $ExportPath
)

begin   { $all = [System.Collections.Generic.List[object]]::new() }

process {
    foreach ($pc in $ComputerName) {
        try {
            $disks = Get-CimInstance Win32_LogicalDisk -ComputerName $pc -Filter 'DriveType=3' -ErrorAction Stop
            foreach ($d in $disks) {
                $freePct = [math]::Round($d.FreeSpace / $d.Size * 100, 1)
                $all.Add([pscustomobject]@{
                    Computer = $pc
                    Drive    = $d.DeviceID
                    SizeGB   = [math]::Round($d.Size / 1GB, 0)
                    FreeGB   = [math]::Round($d.FreeSpace / 1GB, 1)
                    FreePct  = $freePct
                    Status   = if ($freePct -lt $CriticalPercent) { 'CRITICAL' } elseif ($freePct -lt $WarningPercent) { 'WARNING' } else { 'OK' }
                })
            }
        }
        catch {
            $all.Add([pscustomobject]@{ Computer = $pc; Drive = '-'; SizeGB = $null; FreeGB = $null; FreePct = $null; Status = 'UNREACHABLE' })
        }
    }
}

end {
    $all | Sort-Object @{e = { switch ($_.Status) { 'CRITICAL' { 0 } 'UNREACHABLE' { 1 } 'WARNING' { 2 } default { 3 } } } }, Computer |
        Format-Table -AutoSize
    if ($ExportPath) {
        $all | Export-Csv $ExportPath -NoTypeInformation
        Write-Host "Exported to $ExportPath" -ForegroundColor Cyan
    }
}
