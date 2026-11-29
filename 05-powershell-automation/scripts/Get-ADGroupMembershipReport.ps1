<#
.SYNOPSIS
    Exports the members of AD groups for access reviews. Read-only.

.EXAMPLE
    .\Get-ADGroupMembershipReport.ps1 -GroupName "GRP-Finance", "Domain Admins"
    .\Get-ADGroupMembershipReport.ps1 -SearchBase "OU=Groups,OU=Corp,DC=corp,DC=emmalab,DC=local" -ExportPath .\access-review.csv
#>
[CmdletBinding(DefaultParameterSetName = 'ByName')]
param(
    [Parameter(ParameterSetName = 'ByName', Mandatory)] [string[]] $GroupName,
    [Parameter(ParameterSetName = 'ByOU',   Mandatory)] [string]   $SearchBase,
    [switch] $Recursive,
    [string] $ExportPath
)

Import-Module ActiveDirectory -ErrorAction Stop

$groups = if ($PSCmdlet.ParameterSetName -eq 'ByName') {
    $GroupName | ForEach-Object { Get-ADGroup $_ }
} else {
    Get-ADGroup -Filter * -SearchBase $SearchBase
}

$report = foreach ($g in $groups) {
    $members = Get-ADGroupMember -Identity $g -Recursive:$Recursive
    if (-not $members) {
        [pscustomobject]@{ Group = $g.Name; Member = '(empty)'; SamAccountName = ''; Type = ''; Enabled = '' }
        continue
    }
    foreach ($m in $members) {
        $enabled = if ($m.objectClass -eq 'user') { (Get-ADUser $m).Enabled } else { '' }
        [pscustomobject]@{
            Group          = $g.Name
            Member         = $m.Name
            SamAccountName = $m.SamAccountName
            Type           = $m.objectClass
            Enabled        = $enabled
        }
    }
}

$report | Format-Table -AutoSize

$disabledInGroups = $report | Where-Object { $_.Enabled -eq $false }
if ($disabledInGroups) {
    Write-Warning "$(@($disabledInGroups).Count) disabled account(s) still in groups - review for removal."
}

if ($ExportPath) {
    $report | Export-Csv $ExportPath -NoTypeInformation
    Write-Host "Exported to $ExportPath" -ForegroundColor Cyan
}
