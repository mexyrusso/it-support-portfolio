<#
.SYNOPSIS
    Reports enabled users and computers that haven't logged on in N days. Read-only.

.DESCRIPTION
    Uses lastLogonTimestamp (replicated, accurate to about 14 days) so it is
    fine for clean-up reviews. Nothing is disabled - the CSV goes to the
    account owners / managers for review first.

.EXAMPLE
    .\Get-StaleADAccounts.ps1 -Days 90 -ExportFolder C:\Reports
#>
[CmdletBinding()]
param(
    [int]    $Days = 90,
    [string] $ExportFolder = '.'
)

Import-Module ActiveDirectory -ErrorAction Stop
$cutoff = (Get-Date).AddDays(-$Days)

$users = Get-ADUser -Filter { Enabled -eq $true } -Properties LastLogonTimestamp, WhenCreated, Department, Manager |
    Where-Object { -not $_.LastLogonTimestamp -or [datetime]::FromFileTime($_.LastLogonTimestamp) -lt $cutoff } |
    Where-Object { $_.WhenCreated -lt $cutoff } |   # skip brand-new accounts
    Select-Object Name, SamAccountName, Department,
        @{n = 'LastLogon'; e = { if ($_.LastLogonTimestamp) { [datetime]::FromFileTime($_.LastLogonTimestamp) } else { 'Never' } } },
        @{n = 'Manager';   e = { if ($_.Manager) { (Get-ADUser $_.Manager).Name } } },
        DistinguishedName

$computers = Get-ADComputer -Filter { Enabled -eq $true } -Properties LastLogonTimestamp, OperatingSystem |
    Where-Object { -not $_.LastLogonTimestamp -or [datetime]::FromFileTime($_.LastLogonTimestamp) -lt $cutoff } |
    Select-Object Name, OperatingSystem,
        @{n = 'LastLogon'; e = { if ($_.LastLogonTimestamp) { [datetime]::FromFileTime($_.LastLogonTimestamp) } else { 'Never' } } },
        DistinguishedName

Write-Host "Stale users (>$Days days): $(@($users).Count)" -ForegroundColor Yellow
$users | Format-Table Name, SamAccountName, Department, LastLogon -AutoSize
Write-Host "Stale computers (>$Days days): $(@($computers).Count)" -ForegroundColor Yellow
$computers | Format-Table Name, OperatingSystem, LastLogon -AutoSize

$stamp = Get-Date -Format 'yyyyMMdd'
$users     | Export-Csv (Join-Path $ExportFolder "StaleUsers_$stamp.csv")     -NoTypeInformation
$computers | Export-Csv (Join-Path $ExportFolder "StaleComputers_$stamp.csv") -NoTypeInformation
Write-Host "CSV reports saved to $ExportFolder" -ForegroundColor Cyan
