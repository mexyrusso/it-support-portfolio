# Network Troubleshooting Scenarios

[← Back to network troubleshooting](../README.md)

Lab-based practice tickets. Each was reproduced in the lab and fixed using the layered method.

---

## Scenario 1 — "No internet" with a 169.254 address

**Symptom:** WS01 shows "No internet". `ipconfig` shows `169.254.33.12`.
**Cause found:** DHCP service stopped on DC01 (I stopped it to reproduce).
**Steps:**
1. `169.254.x.x` = APIPA → the PC couldn't reach a DHCP server.
2. Checked other PCs — WS02 also failed after its lease renewed → server side, not the PC.
3. On DC01: `Get-Service DHCPServer` → *Stopped*. `Start-Service DHCPServer`.
4. On WS01: `ipconfig /release` → `ipconfig /renew` → got `10.10.10.104`.

**Prevent:** monitor the DHCP service; check scope isn't running out of addresses (`Get-DhcpServerv4ScopeStatistics`).

---

## Scenario 2 — Websites don't load but Teams calls still work

**Symptom:** Browser shows "DNS_PROBE_FINISHED_NXDOMAIN".
**Steps:**
1. `ping 1.1.1.1` → replies. Internet path is fine.
2. `nslookup google.com` → *DNS request timed out*. → **DNS problem**.
3. `ipconfig /all` → DNS server was set manually to `10.10.10.99` (wrong).
4. Set adapter back to *Obtain DNS automatically*; `ipconfig /flushdns`.

**Prevent:** don't set static DNS on clients; deploy DNS through DHCP option 006.

---

## Scenario 3 — Can reach the internet but not the file server

**Symptom:** `\\DC01\Shared` — "Windows cannot access".
**Steps:**
1. `ping DC01` → resolves and replies.
2. `Test-NetConnection DC01 -Port 445` → **False**. SMB blocked.
3. `Get-NetConnectionProfile` on the client → network category was **Public** (firewall blocks file sharing).
4. Found the PC wasn't detecting the domain network (NLA) because it booted before the network was ready. Restarted the *Network Location Awareness* service → category changed to **DomainAuthenticated** → share opened.

---

## Scenario 4 — One website fails, everything else works

**Steps:**
1. `nslookup intranet.corp.emmalab.local` → returned an **old IP**.
2. `ipconfig /displaydns` → stale cached entry. Also checked the `hosts` file (`C:\Windows\System32\drivers\etc\hosts`) — clean.
3. `ipconfig /flushdns` → correct IP → site loads.
4. Updated the DNS A record TTL on the server so changes take effect faster next time.

---

## Scenario 5 — Wi-Fi keeps dropping

**Steps:**
1. `netsh wlan show interfaces` → signal **38%** on 2.4 GHz.
2. `netsh wlan show wlanreport` → frequent disconnects at the same times.
3. Updated the Wi-Fi driver; set the adapter's power management to not turn off the device; moved the user's connection to the 5 GHz SSID.
4. Signal 80%+, no drops over the next day. Logged a note for the network team about a weak spot in that area.

---

## Scenario 6 — VPN connects but can't reach internal apps

**Steps:**
1. VPN shows connected. `ipconfig` → VPN adapter has an IP.
2. `nslookup app.corp.emmalab.local` → fails; but `ping 10.10.10.20` works → **DNS over VPN** problem.
3. VPN adapter's DNS wasn't being used (home router DNS first). Checked the interface metric: `Get-NetIPInterface | Sort InterfaceMetric`.
4. Reconnected the VPN client after an update; DNS suffix and servers applied. If it keeps happening → escalate to the network team with the output above.
