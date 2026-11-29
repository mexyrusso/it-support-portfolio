<#
.SYNOPSIS
    Creates a Microsoft 365 user and adds them to a licence group.

.DESCRIPTION
    Uses Microsoft Graph PowerShell. Sets usage location (required for licensing),
    forces a password change at first sign-in, and adds the user to a group that
    assigns licences (group-based licensing) plus any extra groups.

.EXAMPLE
    .\New-M365User.ps1 -FirstName Ava -LastName Chen -Domain contoso.onmicrosoft.com `
        -Department Finance -JobTitle Accountant -LicenseGroup "LIC-M365-BusinessPremium" `
        -AdditionalGroups "SG-Finance" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)] [string] $FirstName,
    [Parameter(Mandatory)] [string] $LastName,
    [Parameter(Mandatory)] [string] $Domain,
    [string]   $Department,
    [string]   $JobTitle,
    [string]   $UsageLocation = 'CA',
    [Parameter(Mandatory)] [string] $LicenseGroup,
    [string[]] $AdditionalGroups = @()
)

if (-not (Get-MgContext)) {
    Connect-MgGraph -Scopes 'User.ReadWrite.All', 'Group.ReadWrite.All' -NoWelcome
}

$mailNick = ("$FirstName.$LastName").ToLower() -replace '[^a-z0-9.]', ''
$upn      = "$mailNick@$Domain"

if (Get-MgUser -Filter "userPrincipalName eq '$upn'" -ErrorAction SilentlyContinue) {
    Write-Warning "$upn already exists. Nothing changed."
    return
}

# Random 16-character temporary password; shown once so it can be given to the manager securely
$chars = [char[]]'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#$%'
$tempPassword = -join (1..16 | ForEach-Object { $chars | Get-Random })

$params = @{
    AccountEnabled    = $true
    DisplayName       = "$FirstName $LastName"
    GivenName         = $FirstName
    Surname           = $LastName
    MailNickname      = $mailNick
    UserPrincipalName = $upn
    UsageLocation     = $UsageLocation
    PasswordProfile   = @{ Password = $tempPassword; ForceChangePasswordNextSignIn = $true }
}
if ($Department) { $params.Department = $Department }
if ($JobTitle)   { $params.JobTitle   = $JobTitle }

if ($PSCmdlet.ShouldProcess($upn, 'Create Microsoft 365 user')) {
    $user = New-MgUser @params

    foreach ($groupName in @($LicenseGroup) + $AdditionalGroups) {
        $group = Get-MgGroup -Filter "displayName eq '$groupName'" | Select-Object -First 1
        if ($group) {
            New-MgGroupMember -GroupId $group.Id -DirectoryObjectId $user.Id
            Write-Host "Added to $groupName" -ForegroundColor Green
        }
        else {
            Write-Warning "Group not found: $groupName"
        }
    }

    Write-Host "`nCreated $upn" -ForegroundColor Cyan
    Write-Host "Temporary password (give to manager securely, do not put in the ticket): $tempPassword"
}
