<#
.SYNOPSIS
    Creates the lab OU structure and department security groups.

.DESCRIPTION
    Builds a standard OU layout under a top-level "Corp" OU:
      Corp
       ├─ Users\<Department>
       ├─ Groups
       ├─ Workstations
       ├─ Servers
       ├─ Service Accounts
       └─ Disabled Users
    Then creates one global security group per department (GRP-<Department>).
    Safe to re-run: existing OUs and groups are skipped.

.EXAMPLE
    .\Create-OUStructure.ps1 -WhatIf
    .\Create-OUStructure.ps1
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]   $RootOU      = 'Corp',
    [string[]] $Departments = @('Finance', 'HR', 'IT', 'Operations', 'Sales')
)

Import-Module ActiveDirectory -ErrorAction Stop

$domainDN = (Get-ADDomain).DistinguishedName
$rootDN   = "OU=$RootOU,$domainDN"

function New-OUIfMissing {
    param([string]$Name, [string]$Path)
    $dn = "OU=$Name,$Path"
    if (Get-ADOrganizationalUnit -Filter "DistinguishedName -eq '$dn'" -ErrorAction SilentlyContinue) {
        Write-Verbose "Exists: $dn"
    }
    elseif ($PSCmdlet.ShouldProcess($dn, 'Create OU')) {
        New-ADOrganizationalUnit -Name $Name -Path $Path -ProtectedFromAccidentalDeletion $true
        Write-Host "Created OU: $dn" -ForegroundColor Green
    }
}

New-OUIfMissing -Name $RootOU -Path $domainDN

foreach ($ou in 'Users', 'Groups', 'Workstations', 'Servers', 'Service Accounts', 'Disabled Users') {
    New-OUIfMissing -Name $ou -Path $rootDN
}

foreach ($dept in $Departments) {
    New-OUIfMissing -Name $dept -Path "OU=Users,$rootDN"

    $groupName = "GRP-$dept"
    if (-not (Get-ADGroup -Filter "Name -eq '$groupName'" -ErrorAction SilentlyContinue)) {
        if ($PSCmdlet.ShouldProcess($groupName, 'Create security group')) {
            New-ADGroup -Name $groupName -GroupScope Global -GroupCategory Security `
                -Path "OU=Groups,$rootDN" -Description "$dept department staff"
            Write-Host "Created group: $groupName" -ForegroundColor Green
        }
    }
}

# Send newly joined computers to the Workstations OU instead of the default Computers container
if ($PSCmdlet.ShouldProcess("OU=Workstations,$rootDN", 'Set as default computer container (redircmp)')) {
    redircmp "OU=Workstations,$rootDN" | Out-Null
}

Write-Host "OU structure complete." -ForegroundColor Cyan
