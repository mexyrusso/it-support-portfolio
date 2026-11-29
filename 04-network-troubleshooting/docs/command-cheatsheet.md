# Network Command Cheat Sheet (Windows)

[← Back to network troubleshooting](../README.md)

## IP configuration

| Command | What it does | Look for |
|---|---|---|
| `ipconfig` | Basic IP, mask, gateway | Address in the right range |
| `ipconfig /all` | Full detail: MAC, DHCP server, DNS servers, lease times | DHCP Enabled, DNS server correct |
| `ipconfig /release` then `/renew` | Get a new DHCP lease | New valid address |
| `ipconfig /flushdns` | Clear the local DNS cache | Fixes stale name results |
| `ipconfig /displaydns` | Show cached DNS entries | Wrong cached IP |
| `Get-NetIPConfiguration` | PowerShell version of ipconfig | |
| `Get-NetAdapter` | Adapter status and link speed | Status **Up**, expected speed (1 Gbps) |

## Connectivity

| Command | What it does | Look for |
|---|---|---|
| `ping 10.10.10.1` | ICMP test to a host | Replies, time under ~10 ms on LAN |
| `ping -t host` | Continuous ping (Ctrl+C to stop) | Dropped replies = unstable connection |
| `tracert 8.8.8.8` | Shows each router hop | Where `* * *` / timeouts start |
| `pathping 8.8.8.8` | tracert + packet loss per hop | Loss % at a specific hop |
| `Test-NetConnection host -Port 443` | Tests a TCP port | `TcpTestSucceeded : True` |
| `Test-NetConnection host -TraceRoute` | PowerShell traceroute | |

## DNS

| Command | What it does |
|---|---|
| `nslookup google.com` | Resolve a name using the default DNS server |
| `nslookup google.com 8.8.8.8` | Resolve using a specific server (compare results) |
| `nslookup -type=MX contoso.com` | Mail server records |
| `nslookup -type=SRV _ldap._tcp.dc._msdcs.corp.emmalab.local` | Find domain controllers |
| `Resolve-DnsName google.com` | PowerShell version, more detail |
| `Clear-DnsClientCache` | PowerShell flush DNS |

## Connections and ports

| Command | What it does |
|---|---|
| `netstat -ano` | All connections with process IDs |
| `netstat -ano \| findstr :443` | Connections on port 443 |
| `Get-NetTCPConnection -State Listen` | Listening ports |
| `tasklist /fi "PID eq 1234"` | Which program owns a PID |
| `arp -a` | IP-to-MAC table (spot duplicate IPs) |

## Wi-Fi

| Command | What it does |
|---|---|
| `netsh wlan show interfaces` | Signal %, SSID, channel, band |
| `netsh wlan show profiles` | Saved Wi-Fi networks |
| `netsh wlan delete profile name="Office-WiFi"` | Forget a network |
| `netsh wlan show wlanreport` | HTML report of Wi-Fi disconnects |

## Reset the network stack (last resort, needs restart)

```cmd
netsh winsock reset
netsh int ip reset
ipconfig /flushdns
```
Or: Settings → Network & internet → Advanced network settings → **Network reset**.

## Proxy and firewall

| Command | What it does |
|---|---|
| `netsh winhttp show proxy` | System proxy setting |
| `Get-NetFirewallProfile \| Select Name, Enabled` | Firewall on/off per profile |
| `Get-NetConnectionProfile` | Network category (Domain / Private / Public) |
