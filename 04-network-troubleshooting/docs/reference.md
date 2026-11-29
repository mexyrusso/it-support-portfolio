# Subnetting & Ports Reference

[← Back to network troubleshooting](../README.md)

## Private IP ranges (RFC 1918)

| Range | CIDR | Typical use |
|---|---|---|
| 10.0.0.0 – 10.255.255.255 | 10.0.0.0/8 | Corporate networks |
| 172.16.0.0 – 172.31.255.255 | 172.16.0.0/12 | Corporate / cloud |
| 192.168.0.0 – 192.168.255.255 | 192.168.0.0/16 | Home and small office |
| 169.254.0.0 – 169.254.255.255 | 169.254.0.0/16 | APIPA — **means DHCP failed** |
| 127.0.0.1 | — | Loopback (the PC itself) |

## Common subnet sizes

| CIDR | Mask | Usable hosts |
|---|---|---|
| /30 | 255.255.255.252 | 2 |
| /29 | 255.255.255.248 | 6 |
| /28 | 255.255.255.240 | 14 |
| /27 | 255.255.255.224 | 30 |
| /26 | 255.255.255.192 | 62 |
| /25 | 255.255.255.128 | 126 |
| /24 | 255.255.255.0 | 254 |
| /23 | 255.255.254.0 | 510 |
| /22 | 255.255.252.0 | 1,022 |

## Ports a help desk should know

| Port | Protocol | Service |
|---|---|---|
| 20/21 | TCP | FTP |
| 22 | TCP | SSH / SFTP |
| 23 | TCP | Telnet (insecure) |
| 25 / 587 | TCP | SMTP / SMTP submission |
| 53 | TCP/UDP | DNS |
| 67/68 | UDP | DHCP |
| 80 / 443 | TCP | HTTP / HTTPS |
| 88 | TCP/UDP | Kerberos |
| 110 / 995 | TCP | POP3 / POP3S |
| 143 / 993 | TCP | IMAP / IMAPS |
| 389 / 636 | TCP | LDAP / LDAPS |
| 445 | TCP | SMB (file shares) |
| 3389 | TCP | Remote Desktop |
| 9100 | TCP | Raw printing |

## OSI model quick map

| Layer | Name | Help desk example |
|---|---|---|
| 7 | Application | Outlook error, browser error |
| 6 | Presentation | TLS/certificate errors |
| 5 | Session | VPN session drops |
| 4 | Transport | Port blocked (TCP 443) |
| 3 | Network | Wrong IP/gateway, routing |
| 2 | Data Link | Switch port, VLAN, MAC, Wi-Fi association |
| 1 | Physical | Unplugged cable, bad port, no Wi-Fi signal |
