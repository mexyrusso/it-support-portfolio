# Reading Command Output

[← Back to network troubleshooting](../README.md)

Example output from the lab, with notes on what to check.

## ipconfig /all

```text
Ethernet adapter Ethernet:

   Connection-specific DNS Suffix  . : corp.emmalab.local       <- right domain
   Physical Address. . . . . . . . . : 00-15-5D-01-0A-21
   DHCP Enabled. . . . . . . . . . . : Yes                      <- should be Yes on clients
   IPv4 Address. . . . . . . . . . . : 10.10.10.104(Preferred)  <- in the 10.10.10.0/24 range
   Subnet Mask . . . . . . . . . . . : 255.255.255.0
   Lease Obtained. . . . . . . . . . : Saturday, November 28, 2026 9:02:11 AM
   Default Gateway . . . . . . . . . : 10.10.10.1               <- must be present
   DHCP Server . . . . . . . . . . . : 10.10.10.10
   DNS Servers . . . . . . . . . . . : 10.10.10.10              <- the DC, not the router
```

**Red flags:** `169.254.x.x` (no DHCP) · blank Default Gateway · DNS pointing to the router or a public DNS on a domain PC · "Media disconnected".

## tracert

```text
Tracing route to 8.8.8.8 over a maximum of 30 hops

  1    <1 ms    <1 ms    <1 ms  10.10.10.1        <- our gateway: OK
  2     2 ms     1 ms     2 ms  192.168.1.1       <- host's router: OK
  3     *        *        *     Request timed out.
  4    12 ms    11 ms    12 ms  96.1.209.1        <- traffic continues, so hop 3 just ignores ICMP
  5    14 ms    13 ms    14 ms  8.8.8.8
```

**How to read it:** a single `* * *` line followed by more replies is normal (router doesn't answer pings). If **every** line after a hop is `* * *`, the problem is at or just after the last hop that replied.

## nslookup

```text
> nslookup intranet.corp.emmalab.local
Server:  dc01.corp.emmalab.local      <- which DNS server answered
Address:  10.10.10.10

Name:    intranet.corp.emmalab.local
Address:  10.10.10.20                 <- the IP the name points to
```

**Red flags:** `Server: UnKnown` (no reverse lookup zone — not always a problem) · `DNS request timed out` (can't reach DNS server) · `Non-existent domain` (no record, or a typo).

## Test-NetConnection

```text
PS> Test-NetConnection dc01 -Port 445

ComputerName     : dc01
RemoteAddress    : 10.10.10.10
RemotePort       : 445
InterfaceAlias   : Ethernet
SourceAddress    : 10.10.10.104
TcpTestSucceeded : True        <- the port is open and reachable
```
