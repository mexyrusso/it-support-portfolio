<#
.SYNOPSIS
    Lists locked-out users and the computer that caused each lockout.

.DESCRIPTION
    Finds locked accounts with Search-ADAccount, then reads Event ID 4740 from the
    PDC emulator's Security log to show the "Caller Computer Name" (the source of
    the bad passwords - often a phone or a saved credential).
    Read-only unless -Unlock is used (supports -WhatIf). Run as an account that
    can read the DC Security log.

.EXAMPLE
    .\Get-LockedOutUsers.ps1
    .\Get-LockedOutUsers.ps1 -Identity jsmith -Unlock -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string] $Identity,
    [int]    $HoursBack = 24,
    [switch] $Unlock
)

Import-Module ActiveDirectory -ErrorAction Stop
$pdc = (Get-ADDomain).PDCEmulator

$locked = if ($Identity) {
    Get-ADUser $Identity -Properties LockedOut | Where-Object LockedOut
} else {
    Search-ADAccount -LockedOut -UsersOnly
}

if (-not $locked) { Write-Host 'No locked-out users found.' -ForegroundColor Green; return }

$events = Get-WinEvent -ComputerName $pdc -FilterHashtable @{
    LogName = 'Security'; Id = 4740; StartTime = (Get-Date).AddHours(-$HoursBack)
} -ErrorAction SilentlyContinue

$report = foreach ($u in $locked) {
    $last = $events | Where-Object { $_.Properties[0].Value -eq $u.SamAccountName } | Select-Object -First 1
    [pscustomobject]@{
        User           = $u.SamAccountName
        Name           = $u.Name
        LockedAt       = $last.TimeCreated
        SourceComputer = if ($last) { $last.Properties[1].Value } else { 'Not found in log window' }
    }
}

$report | Format-Table -AutoSize

if ($Unlock) {
    foreach ($u in $locked) {
        if ($PSCmdlet.ShouldProcess($u.SamAccountName, 'Unlock account')) {
            Unlock-ADAccount -Identity $u
            Write-Host "Unlocked $($u.SamAccountName)" -ForegroundColor Green
        }
    }
    Write-Host 'Reminder: fix the source computer/device or the account will lock again.' -ForegroundColor Yellow
}
