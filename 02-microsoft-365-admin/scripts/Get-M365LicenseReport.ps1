<#
.SYNOPSIS
    Reports licences purchased vs. assigned, and lists enabled users with no licence.

.EXAMPLE
    .\Get-M365LicenseReport.ps1
    .\Get-M365LicenseReport.ps1 -ExportPath .\LicenseReport.csv
#>
[CmdletBinding()]
param(
    [string] $ExportPath
)

if (-not (Get-MgContext)) {
    Connect-MgGraph -Scopes 'Organization.Read.All', 'User.Read.All' -NoWelcome
}

$skus = Get-MgSubscribedSku | ForEach-Object {
    [pscustomobject]@{
        License   = $_.SkuPartNumber
        Purchased = $_.PrepaidUnits.Enabled
        Assigned  = $_.ConsumedUnits
        Available = $_.PrepaidUnits.Enabled - $_.ConsumedUnits
    }
}

Write-Host "`n=== Licence summary ===" -ForegroundColor Cyan
$skus | Sort-Object License | Format-Table -AutoSize

$unlicensed = Get-MgUser -All -Filter 'accountEnabled eq true' `
        -Property DisplayName, UserPrincipalName, AssignedLicenses, UserType |
    Where-Object { $_.UserType -eq 'Member' -and $_.AssignedLicenses.Count -eq 0 } |
    Select-Object DisplayName, UserPrincipalName

Write-Host "=== Enabled members with no licence: $($unlicensed.Count) ===" -ForegroundColor Cyan
$unlicensed | Format-Table -AutoSize

if ($ExportPath) {
    $skus | Export-Csv $ExportPath -NoTypeInformation
    Write-Host "Licence summary exported to $ExportPath"
}
