# IT Support Portfolio — Emma

**IT Support Specialist · Help Desk Analyst · Service Desk Analyst · Technical Support Specialist**

Hands-on labs, runbooks and scripts that show how I set up, support and fix Windows, Active Directory, Microsoft 365 and network environments — and how I document the work so the next technician can pick it up.

📍 Metro Vancouver, BC · Open to on-site, hybrid and remote roles

---

## Quick links for recruiters

| # | Project | What it shows | Key skills |
|---|---------|---------------|-----------|
| 01 | [Active Directory & Windows Server 2022 Lab](01-active-directory-lab/) | Built a domain from scratch: DC, DNS, DHCP, OUs, users, groups, GPOs | AD DS, DNS, DHCP, Group Policy |
| 02 | [Microsoft 365 Administration](02-microsoft-365-admin/) | User lifecycle, licensing, MFA, mailboxes, Teams/SharePoint access | Entra ID, Exchange Online, Intune basics |
| 03 | [Windows Troubleshooting](03-windows-troubleshooting/) | Step-by-step runbooks for the tickets help desks see every day | Event Viewer, SFC/DISM, profiles, printers, updates |
| 04 | [Network Troubleshooting](04-network-troubleshooting/) | Layer-by-layer method plus real command output to read | TCP/IP, DNS, DHCP, ipconfig, nslookup, tracert |
| 05 | [PowerShell Automation](05-powershell-automation/) | Scripts that cut repeat work: onboarding, offboarding, reports | PowerShell, AD module, Microsoft Graph |
| 06 | [Incident Management & Documentation](06-incident-management/) | Ticket writing, priority matrix, KB articles, post-incident reviews | ITIL-aligned practice, SLAs, knowledge base |

> **Short on time?** Start with [Windows Troubleshooting](03-windows-troubleshooting/) and [Incident Management](06-incident-management/sample-tickets/) — they show how I work a ticket from first contact to closure.

---

## About me

I bring IT administration, security and operations support experience to front-line IT support:

- **First-contact resolution of 80%+** and **SLA compliance above 85%** on Tier 1–2 operational support cases (FedEx, Operations Support Specialist)
- Designed and delivered **security awareness training for 1,000+ staff** with a **90%+ completion rate**
- Led **ISO 27001 internal audits across 3 countries**; supported global policy audits reaching **95% compliance**
- Worked with **Microsoft Entra ID** in a live business environment (akaani)
- Recognized as a **Cybersecurity Awareness Ambassador** at Providence Health Care

## Certifications

| Certification | Status |
|---|---|
| CompTIA Security+ (SY0-701) | ✅ Certified |
| Project Management Professional (PMP) | ✅ Certified |
| CompTIA Network+ | 📘 In progress |

**Education:** Master of Administrative Science — Computer Security & Forensic Administration

## Skills

**Support & Service Desk:** Ticket triage · Priority and SLA management · Remote support · Clear user communication · Knowledge base writing
**Windows & Identity:** Windows 10/11 · Windows Server 2022 · Active Directory · Group Policy · DNS · DHCP · Entra ID
**Microsoft 365:** Admin center · Exchange Online · Teams · SharePoint/OneDrive · MFA and Conditional Access basics · Licensing
**Networking:** TCP/IP · Subnetting · DNS/DHCP troubleshooting · Wi-Fi and VPN basics · ipconfig, ping, tracert, nslookup, netstat
**Scripting & Tools:** PowerShell · Microsoft Graph PowerShell · Event Viewer · Sysinternals · Hyper-V/VirtualBox
**Security:** Least privilege · Account lockout and password policy · Phishing response · ISO 27001 audit experience

---

## How this repository is organized

```
it-support-portfolio/
├── 01-active-directory-lab/        Domain build, GPOs, AD scripts, troubleshooting
├── 02-microsoft-365-admin/         M365 user lifecycle, licensing, MFA, mailbox tasks
├── 03-windows-troubleshooting/     Runbooks for common Windows tickets
├── 04-network-troubleshooting/     Layered method, command cheat sheet, scenarios
├── 05-powershell-automation/       Reusable admin scripts with -WhatIf support
└── 06-incident-management/         Templates, priority matrix, sample tickets, KB articles
```

Every project folder has the same layout:

- **README.md** — goal, environment, what I did, what I learned
- **scripts/** — PowerShell I wrote for the lab (commented, safe to read)
- **docs/** or **runbooks/** — step-by-step procedures
- **screenshots/** — evidence from the lab, with a list of what each image shows

## Lab environment

| Component | Details |
|---|---|
| Hypervisor | Hyper-V (VirtualBox also works) |
| Domain controller | Windows Server 2022 Standard (Desktop Experience) — `DC01` |
| Clients | Windows 11 Pro — `WS01`, `WS02` |
| Domain | `corp.emmalab.local` |
| Network | Internal switch `10.10.10.0/24`, gateway/NAT on host |
| Cloud | Microsoft 365 Business Premium developer/trial tenant |

## Safety note

All names, users, IP addresses and tickets in this repository are from my lab or are made up for practice. No employer data is included. Scripts that change things support `-WhatIf` so you can preview them first.

---

## Contact

- **LinkedIn:** _add your LinkedIn URL here_
- **Email:** _add your email here_
