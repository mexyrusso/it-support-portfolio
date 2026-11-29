<#
.SYNOPSIS
    Lists who has Full Access and Send As on every shared mailbox.

.DESCRIPTION
    Read-only. Useful for access reviews and for answering
    "who can see the accounts@ mailbox?" tickets.

.EXAMPLE
    .\Get-MailboxAccessReport.ps1 -ExportPath .\SharedMailboxAccess.csv
#>
[CmdletBinding()]
param(
    [string] $ExportPath
)

if (-not (Get-ConnectionInformation -ErrorAction SilentlyContinue)) {
    Connect-ExchangeOnline -ShowBanner:$false
}

$report = foreach ($mbx in Get-EXOMailbox -RecipientTypeDetails SharedMailbox -ResultSize Unlimited) {

    Get-EXOMailboxPermission -Identity $mbx.UserPrincipalName |
        Where-Object { $_.User -notlike 'NT AUTHORITY\*' -and $_.AccessRights -contains 'FullAccess' } |
        ForEach-Object {
            [pscustomobject]@{ Mailbox = $mbx.PrimarySmtpAddress; User = $_.User; Access = 'FullAccess' }
        }

    Get-EXORecipientPermission -Identity $mbx.UserPrincipalName |
        Where-Object { $_.Trustee -notlike 'NT AUTHORITY\*' } |
        ForEach-Object {
            [pscustomobject]@{ Mailbox = $mbx.PrimarySmtpAddress; User = $_.Trustee; Access = 'SendAs' }
        }
}

$report | Sort-Object Mailbox, User | Format-Table -AutoSize

if ($ExportPath) {
    $report | Export-Csv $ExportPath -NoTypeInformation
    Write-Host "Exported to $ExportPath" -ForegroundColor Cyan
}
