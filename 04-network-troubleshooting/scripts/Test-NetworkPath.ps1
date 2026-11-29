<#
.SYNOPSIS
    Layer-by-layer network check that shows exactly where connectivity fails. Read-only.

.DESCRIPTION
    Runs, in order: adapter status -> IP address (APIPA check) -> default gateway ->
    internet by IP -> DNS resolution -> target TCP port. Prints PASS/FAIL with a
    suggested next step, and stops at the first failure unless -RunAll is used.

.EXAMPLE
    .\Test-NetworkPath.ps1
    .\Test-NetworkPath.ps1 -Target intranet.corp.emmalab.local -Port 443 -RunAll
#>
[CmdletBinding()]
param(
    [string] $Target     = 'www.microsoft.com',
    [int]    $Port       = 443,
    [string] $InternetIP = '1.1.1.1',
    [switch] $RunAll
)

$results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param([string]$Step, [bool]$Passed, [string]$Detail, [string]$NextStep)
    $results.Add([pscustomobject]@{
        Step     = $Step
        Result   = if ($Passed) { 'PASS' } else { 'FAIL' }
        Detail   = $Detail
        NextStep = if ($Passed) { '' } else { $NextStep }
    })
    $color = if ($Passed) { 'Green' } else { 'Red' }
    Write-Host ("[{0}] {1} - {2}" -f $results[-1].Result, $Step, $Detail) -ForegroundColor $color
    return $Passed
}

function Stop-IfFailed([bool]$ok) {
    if (-not $ok -and -not $RunAll) {
        Write-Host "`nStopped at first failure. Suggested next step: $($results[-1].NextStep)" -ForegroundColor Yellow
        $results | Format-Table -AutoSize -Wrap
        exit 1
    }
}

# 1. Adapter
$config = Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq 'Up' -and $_.IPv4DefaultGateway } | Select-Object -First 1
$ok = Add-Result '1. Adapter up' ([bool]$config) `
    ($(if ($config) { "$($config.InterfaceAlias) ($($config.NetAdapter.LinkSpeed))" } else { 'No connected adapter with a gateway' })) `
    'Check cable / Wi-Fi, run Get-NetAdapter, check Device Manager for driver issues.'
Stop-IfFailed $ok

# 2. IP address
$ip = $config.IPv4Address.IPAddress | Select-Object -First 1
$ok = Add-Result '2. Valid IP' ($ip -and $ip -notlike '169.254.*') "IPv4 $ip" `
    'APIPA address means DHCP failed: ipconfig /release then /renew; check the DHCP server.'
Stop-IfFailed $ok

# 3. Gateway
$gw = $config.IPv4DefaultGateway.NextHop | Select-Object -First 1
$ok = Add-Result '3. Gateway reachable' (Test-Connection $gw -Count 2 -Quiet) "Gateway $gw" `
    'Local network problem: check switch port/VLAN or Wi-Fi; check for IP conflict with arp -a.'
Stop-IfFailed $ok

# 4. Internet by IP
$ok = Add-Result '4. Internet by IP' (Test-Connection $InternetIP -Count 2 -Quiet) "Ping $InternetIP" `
    'Gateway works but no internet: router/ISP/firewall issue - check other users, escalate to network team.'
Stop-IfFailed $ok

# 5. DNS
$dnsServers = ($config.DNSServer | Where-Object AddressFamily -eq 2).ServerAddresses -join ', '
try {
    $resolved = Resolve-DnsName $Target -ErrorAction Stop | Where-Object { $_.IPAddress } | Select-Object -First 1
    $ok = Add-Result '5. DNS resolves' $true "$Target -> $($resolved.IPAddress) (DNS: $dnsServers)" ''
}
catch {
    $ok = Add-Result '5. DNS resolves' $false "Could not resolve $Target (DNS: $dnsServers)" `
        'DNS problem: ipconfig /flushdns, check DNS servers in ipconfig /all, compare with nslookup <name> 8.8.8.8.'
}
Stop-IfFailed $ok

# 6. Target port
$tnc = Test-NetConnection $Target -Port $Port -WarningAction SilentlyContinue
$ok = Add-Result "6. Port $Port open" $tnc.TcpTestSucceeded "$Target`:$Port" `
    'Host resolves but port is closed/blocked: check firewall, proxy (netsh winhttp show proxy) or the service on the server.'
Stop-IfFailed $ok

Write-Host "`nAll checks passed." -ForegroundColor Cyan
$results | Format-Table -AutoSize -Wrap
