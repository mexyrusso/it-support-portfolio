# 04 · Network Troubleshooting

[← Back to portfolio home](../README.md)

## Goal

Fix "the internet is down" tickets quickly by working **bottom-up through the network layers** instead of guessing, and explain the result to the user in plain words.

## My method

![Network troubleshooting flow](diagrams/troubleshooting-flow.svg)

| Step | Question | Command | Good result |
|---|---|---|---|
| 1. Physical | Is it connected? | Link lights, `Get-NetAdapter` | Status **Up** |
| 2. IP config | Did it get a valid address? | `ipconfig /all` | Not `169.254.x.x`; correct gateway and DNS |
| 3. Local network | Can I reach the gateway? | `ping 10.10.10.1` | Replies |
| 4. Beyond | Can I reach the internet by IP? | `ping 1.1.1.1` | Replies |
| 5. DNS | Do names resolve? | `nslookup google.com` | Returns an IP |
| 6. Path | Where does it stop? | `tracert 8.8.8.8` | Shows the failing hop |
| 7. Service | Is the app port open? | `Test-NetConnection server -Port 443` | `TcpTestSucceeded : True` |

**Rule of thumb:** if `ping 1.1.1.1` works but `ping google.com` fails, it's **DNS**. If you get a `169.254` address, it's **DHCP**.

## Contents

| Document | What's in it |
|---|---|
| [Command cheat sheet](docs/command-cheatsheet.md) | Windows network commands with what to look for in the output |
| [Troubleshooting scenarios](docs/scenarios.md) | Six realistic tickets worked from symptom to fix |
| [Reading command output](docs/reading-output.md) | Annotated `ipconfig`, `tracert` and `nslookup` output |
| [Subnetting & ports reference](docs/reference.md) | CIDR table, private ranges, common ports |
| [`Test-NetworkPath.ps1`](scripts/Test-NetworkPath.ps1) | Runs steps 1–7 automatically and reports where it fails |

## Script example

```powershell
.\Test-NetworkPath.ps1 -Target intranet.corp.emmalab.local -Port 443
```

Checks adapter, IP, gateway, internet, DNS and the target port, and prints **PASS / FAIL** for each step with a suggested next action.

## Screenshots

See [screenshots/](screenshots/).

## What I learned

- Most "network" tickets are one of four things: cable/Wi-Fi, DHCP, DNS, or the VPN.
- Always check whether it's **one user or many**. Many users means don't touch the PC — escalate to the network team.
- `ping` failing doesn't always mean a host is down; firewalls often block ICMP. Test the actual port with `Test-NetConnection`.
