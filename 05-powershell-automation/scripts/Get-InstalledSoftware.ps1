<#
.SYNOPSIS
    Lists installed software from the registry. Read-only.

.DESCRIPTION
    Reads the 64-bit, 32-bit and per-user Uninstall registry keys.
    Avoids Win32_Product, which is slow and can trigger MSI repairs.

.EXAMPLE
    .\Get-InstalledSoftware.ps1 -Name "*Chrome*"
    .\Get-InstalledSoftware.ps1 -ComputerName WS01 | Export-Csv .\WS01-software.csv -NoTypeInformation
#>
[CmdletBinding()]
param(
    [string] $ComputerName = $env:COMPUTERNAME,
    [string] $Name = '*'
)

$scriptBlock = {
    param($Filter)
    $paths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    Get-ItemProperty $paths -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -and $_.DisplayName -like $Filter -and -not $_.SystemComponent } |
        Select-Object DisplayName, DisplayVersion, Publisher,
            @{n = 'InstallDate'; e = { if ($_.InstallDate -match '^\d{8}$') { [datetime]::ParseExact($_.InstallDate, 'yyyyMMdd', $null).ToString('yyyy-MM-dd') } } } |
        Sort-Object DisplayName -Unique
}

if ($ComputerName -eq $env:COMPUTERNAME) {
    & $scriptBlock $Name
}
else {
    Invoke-Command -ComputerName $ComputerName -ScriptBlock $scriptBlock -ArgumentList $Name |
        Select-Object DisplayName, DisplayVersion, Publisher, InstallDate, PSComputerName
}
