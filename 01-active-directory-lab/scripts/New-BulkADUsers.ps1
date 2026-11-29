<#
.SYNOPSIS
    Creates AD users in bulk from a CSV file.

.DESCRIPTION
    Reads users.csv (FirstName, LastName, Department, Title) and for each row:
      - builds a username (first initial + last name, lowercase, e.g. jsmith)
      - creates the account in OU=<Department>,OU=Users,OU=Corp
      - sets a temporary password and forces a change at first logon
      - adds the user to GRP-<Department>
    Existing usernames are skipped and reported. A results CSV is written for the ticket.

.EXAMPLE
    .\New-BulkADUsers.ps1 -CsvPath .\users.csv -WhatIf
    .\New-BulkADUsers.ps1 -CsvPath .\users.csv
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateScript({ Test-Path $_ })]
    [string] $CsvPath,

    [string] $RootOU = 'Corp'
)

Import-Module ActiveDirectory -ErrorAction Stop

$domain   = Get-ADDomain
$upnSuffix = $domain.DNSRoot
$tempPassword = Read-Host -AsSecureString -Prompt 'Temporary password for new users'

$results = foreach ($row in Import-Csv $CsvPath) {
    $sam  = ($row.FirstName.Substring(0, 1) + $row.LastName).ToLower() -replace '[^a-z0-9]', ''
    $path = "OU=$($row.Department),OU=Users,OU=$RootOU,$($domain.DistinguishedName)"

    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        [pscustomobject]@{ User = $sam; Status = 'Skipped - already exists' }
        continue
    }

    if ($PSCmdlet.ShouldProcess($sam, "Create user in $path")) {
        try {
            New-ADUser -Name "$($row.FirstName) $($row.LastName)" `
                -GivenName $row.FirstName -Surname $row.LastName `
                -SamAccountName $sam -UserPrincipalName "$sam@$upnSuffix" `
                -DisplayName "$($row.FirstName) $($row.LastName)" `
                -Title $row.Title -Department $row.Department `
                -Path $path -AccountPassword $tempPassword `
                -ChangePasswordAtLogon $true -Enabled $true -ErrorAction Stop

            Add-ADGroupMember -Identity "GRP-$($row.Department)" -Members $sam -ErrorAction Stop
            [pscustomobject]@{ User = $sam; Status = 'Created' }
        }
        catch {
            [pscustomobject]@{ User = $sam; Status = "Failed - $($_.Exception.Message)" }
        }
    }
}

$results | Format-Table -AutoSize
$outFile = "BulkUserResults_{0:yyyyMMdd_HHmm}.csv" -f (Get-Date)
$results | Export-Csv $outFile -NoTypeInformation
Write-Host "Results saved to $outFile" -ForegroundColor Cyan
