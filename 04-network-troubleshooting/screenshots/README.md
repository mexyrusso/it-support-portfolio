# Screenshots — Network Troubleshooting

[← Back to network troubleshooting](../README.md)

Lab evidence for the scenarios. Images are saved in this folder using the file names below.

| # | What it shows | File |
|---|---|---|
| 1 | `ipconfig /all` with an APIPA (169.254) address — Scenario 1 | `01-apipa-address.png` |
| 2 | DHCP service restarted and lease renewed | `02-dhcp-renew.png` |
| 3 | `nslookup` timing out while `ping 1.1.1.1` works — Scenario 2 | `03-dns-failure.png` |
| 4 | `Test-NetConnection -Port 445` False → True — Scenario 3 | `04-smb-port-test.png` |
| 5 | `tracert` output | `05-tracert.png` |
| 6 | `Test-NetworkPath.ps1` showing PASS/FAIL steps | `06-test-networkpath.png` |
