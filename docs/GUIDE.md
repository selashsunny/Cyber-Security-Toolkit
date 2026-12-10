# Cybersecurity: Noob → Pro Guide

A practical roadmap that pairs every stage with the tools in `run.sh`, free labs, and a clear "you're ready to move on when…" checkpoint.

> Rule zero: **only practice on systems you own or are explicitly authorized to test.**

**How to use this guide**

1. Work the stages in order, but don't wait to be "perfect" before moving on.
2. Spend about **70% of your time hands-on** (labs, building, breaking in your own lab) and 30% reading or watching.
3. Keep notes: a personal wiki or repo of commands, mistakes and write-ups. Writing it down is how it sticks.
4. In `run.sh`, press `g` for a short version of this path, and look for tools tagged with your current level.

---

## Stage 0: Mindset, ethics and your lab

**Goals:** understand what is legal, set up a safe place to practice.

**Learn**
- The CIA triad (confidentiality, integrity, availability), risk, threat, vulnerability, exploit.
- Authorization: scope, rules of engagement, written permission.
- Red team (attack), blue team (defend), purple team (both together).

**Build your lab**
- A laptop or PC with 16 GB RAM is comfortable (8 GB works with one VM at a time).
- Hypervisor: VirtualBox, VMware Workstation/Player, or Proxmox.
- Attacker VM: **Kali Linux** (or Parrot).
- Targets: DVWA, OWASP Juice Shop, and VulnHub machines.
- Network: put VMs on a **host-only or internal network** so nothing touches the internet or your home devices.
- Take a **snapshot** before every experiment.

**Done when:** you can boot Kali and a vulnerable target on an isolated network and ping between them.

---

## Stage 1: Foundations (4–8 weeks)

Almost every security skill sits on these four things.

### 1. Linux command line
Files and permissions, users/groups, processes, `grep`, `sed`, `awk`, `find`, pipes, `ssh`, `systemd`, package managers, cron, logs in `/var/log`.
- Practice: **OverTheWire – Bandit**.

### 2. Networking
- OSI and TCP/IP models, IP addressing and subnetting, NAT, VLANs.
- ARP, DHCP, DNS, ICMP, TCP handshake, UDP, HTTP/HTTPS, TLS, SMTP.
- Routing basics, firewalls, VPNs.
- Tools: `dig`, `curl`, `mtr`, `tcpdump`, **Wireshark**, **Nmap**, `netcat`.
- Exercise: capture your own traffic in Wireshark while loading a website; identify DNS, TCP handshake, TLS hello.

### 3. Windows and Active Directory basics
Users, services, registry, event logs, PowerShell, how domains and Kerberos work at a high level.

### 4. Scripting
- **Bash** for automation and **Python** for everything else (sockets, requests, parsing, small tools).
- Exercise: write a script that pings a list of hosts and writes results to a CSV.

**Free resources:** TryHackMe *Pre-Security* path, Professor Messer (Network+/Security+ videos), Cisco Networking Academy intro courses.

**Done when:** you can explain what happens when you type a URL and press Enter, and you can read a packet capture.

---

## Stage 2: Security fundamentals (4–6 weeks)

- **Cryptography basics:** hashing vs encryption, symmetric vs asymmetric, certificates and PKI, TLS, salting. Tools: `openssl`, `gpg`, **CyberChef**.
- **Authentication & access:** passwords, MFA, sessions, OAuth/SSO, least privilege.
- **OWASP Top 10** (web) and the **OWASP API Security Top 10**.
- **Vulnerability language:** CVE, CWE, CVSS scoring, exploit vs proof of concept. Sites: **NVD**, **Exploit-DB**.
- **MITRE ATT&CK:** map attacker behaviors (tactics and techniques). Used by both red and blue teams.
- **Frameworks & standards:** NIST CSF, ISO/IEC 27001, CIS Controls, PCI DSS.
- **Threat modeling:** STRIDE, data-flow diagrams.

**Certification checkpoint:** CompTIA Security+ (or equivalent knowledge).

**Done when:** you can explain SQL injection, XSS, CSRF and broken access control and how each is prevented.

---

## Stage 3: Offensive security basics (2–4 months)

Follow the standard methodology:

```
Recon → Scanning → Enumeration → Exploitation → Post-exploitation → Reporting
```

| Phase | What you do | Tools in run.sh |
|-------|-------------|-----------------|
| Recon (passive) | Gather public info about a target | whois, dig, theHarvester, Amass, Shodan, Sherlock |
| Scanning | Find live hosts, open ports, services | Nmap, Masscan, arp-scan |
| Enumeration | Dig into services, shares, directories | Gobuster, ffuf, enum4linux-ng, snmpwalk, WhatWeb |
| Vulnerability analysis | Match findings to known flaws | Nuclei, Nikto, OpenVAS, testssl.sh, searchsploit |
| Web testing | Intercept and manipulate requests | Burp Suite, OWASP ZAP, sqlmap, curl |
| Password auditing | Test weak credentials (authorized only) | Hashcat, John, Hydra, SecLists |
| Exploitation | Validate the risk with a controlled exploit | Metasploit |
| Post-exploitation | Privilege escalation, lateral movement, AD paths | Impacket, NetExec, BloodHound, GTFOBins |
| Reporting | Explain risk and fixes clearly | see the report template below |

**Labs, in this order:** TryHackMe *Jr Penetration Tester* → PortSwigger Web Security Academy (do all the apprentice labs) → Hack The Box *Starting Point* / easy machines → VulnHub.

**Certification checkpoints:** eJPT, PNPT. (CEH is widely recognized by employers but less hands-on.)

**Done when:** you can fully compromise an easy boot-to-root machine **without a walkthrough** and write a clean report.

---

## Stage 4: Defensive security (2–4 months)

Defense is where most jobs are. Learn how to **see** attacks, not only how to perform them.

- **Logging and monitoring:** syslog, Windows Event Logs, `auditd`, centralized logging, SIEM concepts. Tool: **Wazuh**.
- **Network detection:** **Suricata**, **Snort**, **Zeek**. Write and tune simple rules.
- **Host hardening:** CIS Benchmarks, **Lynis**, **OpenSCAP**, `ssh-audit`, **AIDE**, firewall rules (`ufw`, `nftables`), **Fail2ban**.
- **Incident response (IR):** preparation → detection → containment → eradication → recovery → lessons learned (NIST SP 800-61).
- **Digital forensics (DFIR):** disk imaging, timeline analysis, memory analysis. Tools: **Autopsy**, **Sleuth Kit**, **Volatility 3**, **Plaso**, `ddrescue`.
- **Threat intelligence:** VirusTotal, AbuseIPDB, urlscan.io, ANY.RUN, Spamhaus.
- **Detection engineering:** **Sigma** rules, **YARA** rules, mapping detections to ATT&CK.

**Labs:** LetsDefend, CyberDefenders, Security Onion (build your own mini SOC), TryHackMe *SOC Level 1*.

**Certification checkpoints:** BTL1, CompTIA CySA+, GIAC GCIH/GCIA (expensive, very respected).

**Done when:** you can take an alert, investigate logs and packet captures, and write an incident summary with a timeline and recommended fixes.

---

## Stage 5: Specialize (3–6 months each)

Pick one or two. Depth beats breadth from here on.

### A. Network and ISP / telecom security
- Routing security: BGP hijacks, **RPKI** route origin validation, prefix filtering, BGP communities.
- Anti-spoofing: **BCP 38/84** (ingress filtering, uRPF).
- DDoS handling: flow telemetry (NetFlow/sFlow/IPFIX), RTBH, FlowSpec, scrubbing, rate limiting, amplification vectors (DNS/NTP/memcached/SSDP).
- Device hardening: SNMPv3, SSH-only management, AAA (TACACS+/RADIUS), control-plane policing, config baselines.
- Subscriber-side threats: botnet/infected-CPE detection, abuse desk workflows, blocklist hygiene (Spamhaus, AbuseIPDB).
- Tools: Nmap, `snmpwalk`, Wireshark/`tshark`, Zeek, Suricata, `iperf3`, `hping3` (lab only), Scapy, Lynis.

### B. Web / application security (AppSec)
Burp Suite mastery, authentication and session flaws, API testing, secure code review, **Semgrep**, **Bandit**, dependency scanning (**Trivy**, **Grype**), secrets scanning (**Gitleaks**, **TruffleHog**), DevSecOps pipelines.

### C. Cloud and container security
IAM design, storage and network misconfigurations, Kubernetes hardening. Tools: **Prowler**, **ScoutSuite**, **Checkov**, **kube-bench**, **Trivy**. Certs: AWS Security Specialty, AZ-500.

### D. Malware analysis and reverse engineering
Static analysis (strings, PE/ELF headers, **capa**, **YARA**), dynamic analysis in a sandbox (**ANY.RUN**, Hybrid Analysis, your own isolated VM), debugging (**GDB**, x64dbg), disassembly (**Ghidra**, **radare2**). Environments: **REMnux**, **FLARE VM**. **Always analyze malware in an isolated VM with no network or a fake network.**

### E. Digital forensics
Deep-dive into file system, memory, mobile and cloud forensics; chain of custody and evidence handling; court-ready reporting.

### F. Governance, risk and compliance (GRC) / audit
ISO 27001 controls and audits, risk registers, policy writing, security architecture documentation, evidence collection, vendor risk, regulatory requirements in your region (for example, India's CERT-In directions on incident reporting and log retention). Certs: ISO 27001 Lead Implementer/Auditor, CISA, CISM, CRISC.

---

## Stage 6: Going pro

- **Publish:** blog write-ups, GitHub tools, conference or meetup talks. Public work beats a résumé.
- **Bug bounty:** HackerOne, Bugcrowd, Intigriti. Read program scope carefully. Start with VDPs (no payout) to learn.
- **Responsible disclosure:** follow the program rules, give vendors time to fix, never access more data than needed to prove impact.
- **Advanced certifications (choose by direction):**
  - Offensive: **OSCP** → OSEP / OSWE / OSED
  - Defensive: GCIH, GCFA, GCIA, GNFA
  - Management: **CISSP**, CISM
- **Contribute:** open-source security tools, Sigma/YARA rules, documentation, CVE research.
- **Mentor:** teaching is the fastest way to find gaps in your knowledge.

**Typical career paths:** SOC analyst → threat hunter / IR → senior DFIR · Pentester → red team operator · Security engineer → security architect · Auditor → GRC lead → CISO.

---

## 12-month study plan

| Month | Focus | Concrete targets |
|-------|-------|------------------|
| 1 | Lab + Linux | Lab running, finish OverTheWire Bandit to level ~20 |
| 2 | Networking | Wireshark/tcpdump exercises, subnetting by hand, 5 Nmap scan types explained |
| 3 | Scripting + Windows | 5 small Bash/Python tools, basic PowerShell and AD concepts |
| 4 | Security fundamentals | Security+ study, OWASP Top 10 labs on PortSwigger |
| 5 | Web testing | Burp Suite workflow, 20+ PortSwigger labs |
| 6 | Pentest methodology | TryHackMe Jr Pentester, first 5 easy HTB/VulnHub boxes |
| 7 | Privilege escalation + AD | Linux/Windows privesc, BloodHound, first domain compromise in lab |
| 8 | Defense basics | Build Security Onion or Wazuh lab, write Suricata and Sigma rules |
| 9 | IR + DFIR | LetsDefend/CyberDefenders cases, memory analysis with Volatility |
| 10 | Specialization (choose) | Deep dive into one track from Stage 5 |
| 11 | Portfolio | 3 public write-ups, 1 GitHub tool, a full sample pentest or audit report |
| 12 | Certification + job prep | Sit an entry/intermediate cert (eJPT, PNPT, BTL1, CySA+) and apply |

If you only have a few hours a week, double each phase. The order matters more than the speed.

---

## Weekly practice routine

- **3 sessions** of hands-on lab work (2 hrs each).
- **1 session** of reading: CVEs of the week, a security blog, a conference talk.
- **1 session** of writing: document what you did in your notes or blog.
- **Monthly:** one new tool from `run.sh`. Read its docs, then use it on your lab.

Good sources: Krebs on Security, The DFIR Report, SANS Internet Storm Center, PortSwigger Research, Project Zero, CISA advisories.

---

## Pentest / audit report template

Clear reporting is half the job.

```markdown
# <Engagement name>: Security Assessment Report

## 1. Executive summary
Two paragraphs, no jargon. Overall risk rating and the top 3 things to fix.

## 2. Scope & methodology
- In-scope systems / IP ranges / URLs
- Dates and testing window
- Approach (black/grey/white box), standards used (OWASP, PTES, NIST 800-115)
- Limitations and exclusions

## 3. Findings summary
| ID | Title | Severity (CVSS) | Affected asset | Status |
|----|-------|-----------------|----------------|--------|

## 4. Detailed findings (one per issue)
### F-001: <Title>
- **Severity:** High (CVSS 8.1)
- **Description:** what is wrong
- **Impact:** what an attacker could do
- **Evidence:** screenshots, requests/responses, command output
- **Reproduction steps:** numbered, exact
- **Remediation:** concrete fix and priority
- **References:** CVE / CWE / OWASP links

## 5. Positive observations
What was done well.

## 6. Conclusion & next steps
Retest plan and timeline.

## Appendix
Tool list, raw scan output, evidence.
```

---

## Certification map

| Level | Defensive / General | Offensive | Management / GRC |
|-------|--------------------|-----------|------------------|
| Entry | CompTIA Security+, BTL1 | eJPT | ISO 27001 Foundation |
| Mid | CySA+, GCIH | PNPT, CEH, OSCP | CISA, ISO 27001 Lead Implementer/Auditor |
| Senior | GCFA, GCIA, GREM | OSEP, OSWE, OSED | CISSP, CISM, CRISC |

Certifications open doors, but **practical skill and public proof of work** get you hired and promoted.

---

## Handy habits of professionals

- Always get scope and permission in writing before touching anything.
- Snapshot, then experiment. Never test on production without explicit approval.
- Log everything you do (timestamps, commands, outputs).
- Report responsibly and protect any sensitive data you encounter.
- Automate the boring parts, understand the manual way first.
- Never stop learning: tools change, fundamentals don't.
