<#
.SYNOPSIS
    Offboards an Active Directory user in one consistent step.

.DESCRIPTION
    1. Saves the user's current group memberships to a CSV (so access can be restored)
    2. Disables the account
    3. Resets the password to a random value
    4. Removes the user from all groups except Domain Users
    5. Updates the description with the date and ticket number
    6. Moves the account to the Disabled Users OU
    Everything is written to a transcript log. Use -WhatIf to preview.

.EXAMPLE
    .\Invoke-UserOffboarding.ps1 -SamAccountName jsmith -TicketNumber INC0012345 -WhatIf
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)] [string] $SamAccountName,
    [Parameter(Mandatory)] [string] $TicketNumber,
    [string] $DisabledOU = 'OU=Disabled Users,OU=Corp,DC=corp,DC=emmalab,DC=local',
    [string] $LogFolder  = 'C:\IT\Logs\Offboarding'
)

Import-Module ActiveDirectory -ErrorAction Stop

if (-not (Test-Path $LogFolder)) { New-Item -ItemType Directory -Path $LogFolder -Force -WhatIf:$false | Out-Null }
$stamp = Get-Date -Format 'yyyyMMdd_HHmm'
Start-Transcript -Path (Join-Path $LogFolder "$SamAccountName`_$stamp.log") -WhatIf:$false | Out-Null

try {
    $user = Get-ADUser -Identity $SamAccountName -Properties MemberOf, Description, Enabled -ErrorAction Stop
    Write-Host "Offboarding $($user.Name) ($SamAccountName) for ticket $TicketNumber"

    # 1. Save group memberships first
    $groups = $user.MemberOf | ForEach-Object { Get-ADGroup $_ | Select-Object Name, DistinguishedName }
    $groupFile = Join-Path $LogFolder "$SamAccountName`_groups_$stamp.csv"
    $groups | Export-Csv $groupFile -NoTypeInformation -WhatIf:$false
    Write-Host "Saved $($groups.Count) group memberships to $groupFile"

    # 2. Disable
    if ($PSCmdlet.ShouldProcess($SamAccountName, 'Disable account')) {
        Disable-ADAccount -Identity $user
    }

    # 3. Random password (nobody needs to know it)
    if ($PSCmdlet.ShouldProcess($SamAccountName, 'Reset password to random value')) {
        Add-Type -AssemblyName System.Web
        $random = [System.Web.Security.Membership]::GeneratePassword(24, 6)
        Set-ADAccountPassword -Identity $user -Reset -NewPassword (ConvertTo-SecureString $random -AsPlainText -Force)
        Remove-Variable random
    }

    # 4. Remove groups
    foreach ($g in $groups) {
        if ($PSCmdlet.ShouldProcess($g.Name, "Remove $SamAccountName from group")) {
            Remove-ADGroupMember -Identity $g.DistinguishedName -Members $user -Confirm:$false
        }
    }

    # 5. Description
    $newDescription = "Disabled $(Get-Date -Format 'yyyy-MM-dd') - $TicketNumber"
    if ($PSCmdlet.ShouldProcess($SamAccountName, "Set description '$newDescription'")) {
        Set-ADUser -Identity $user -Description $newDescription
    }

    # 6. Move to Disabled Users OU
    if ($PSCmdlet.ShouldProcess($SamAccountName, "Move to $DisabledOU")) {
        Move-ADObject -Identity $user.DistinguishedName -TargetPath $DisabledOU
    }

    Write-Host "Offboarding complete for $SamAccountName." -ForegroundColor Green
    Write-Host 'Next: Microsoft 365 steps (block sign-in, convert mailbox, OneDrive) - see 02-microsoft-365-admin/docs/onboarding-offboarding.md'
}
catch {
    Write-Error "Offboarding failed: $($_.Exception.Message)"
}
finally {
    Stop-Transcript | Out-Null
}
