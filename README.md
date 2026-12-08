# 🛡️ Cybersecurity Toolkit

**One script. 150+ cybersecurity tools. Organized by category, from beginner to pro.**

`run.sh` is a single launcher that shows every tool by category, tells you which ones are installed, installs the missing ones, opens their docs, and points you to a full **noob-to-pro learning path**.

> ⚠️ **For authorized testing, learning and defense only.** See [Legal & Ethics](#-legal--ethics).

---

## 🚀 Quick start

```bash
git clone https://github.com/selashsunny/Cybersecurity-Toolkit.git
cd Cybersecurity-Toolkit
chmod +x run.sh
./run.sh
```

That's it. The menu looks like this:

```
  ============================================================
   CYBERTOOLKIT v1.0.0  -  cybersecurity tools, noob to pro
  ============================================================

  Categories
    1) Recon & OSINT                              12 tools,  3 ready
    2) Scanning & Enumeration                     10 tools,  2 ready
    3) Vulnerability Assessment                    6 tools,  0 ready
    ...
   16) Online Tools & Threat Intel (web)          17 tools, 17 ready
   17) Platforms, Labs & Practice (web)           14 tools, 14 ready

  s) search   a) all tools   p) install starter pack   g) learning path
  c) system check   h) help   q) quit
```

Pick a category, pick a tool, and you get what it does, its level, install command, website, and one-key actions to **install**, **run**, open the **man page** or open the **website**.

**Brand new?** Press `p` to install the beginner starter pack, then `g` to see the learning path.

---

## 📚 What's inside

| # | Category | Examples |
|---|----------|----------|
| 1 | Recon & OSINT | whois, dig, theHarvester, Amass, Sherlock, Maltego |
| 2 | Scanning & Enumeration | Nmap, Masscan, Gobuster, ffuf, snmpwalk |
| 3 | Vulnerability Assessment | Nuclei, OpenVAS, Nikto, testssl.sh, WPScan |
| 4 | Web App Security | Burp Suite, OWASP ZAP, sqlmap, mitmproxy |
| 5 | Network Analysis & Traffic | Wireshark, tcpdump, Scapy, iperf3, mtr |
| 6 | Password & Crypto Auditing | John, Hashcat, Hydra, SecLists |
| 7 | Wireless Security | Aircrack-ng, Kismet, wavemon |
| 8 | Exploitation & Post-Exploitation | Metasploit, searchsploit, Impacket, BloodHound |
| 9 | Digital Forensics & IR | Autopsy, Sleuth Kit, Volatility 3, Plaso |
| 10 | Reverse Engineering & Malware | Ghidra, radare2, YARA, capa, oletools |
| 11 | Blue Team: Detection & Defense | Suricata, Snort, Zeek, Wazuh, Fail2ban, Sigma |
| 12 | Hardening & Compliance | Lynis, OpenSCAP, ssh-audit, AIDE, auditd |
| 13 | Cloud, Container & Code Security | Trivy, Prowler, Checkov, Gitleaks, Semgrep |
| 14 | Crypto, Privacy & Secure Comms | GnuPG, OpenSSL, WireGuard, Tor, VeraCrypt |
| 15 | Steganography & CTF | Steghide, zsteg, pwntools, xxd |
| 16 | Online Tools & Threat Intel | CyberChef, VirusTotal, Shodan, MITRE ATT&CK, NVD |
| 17 | Platforms, Labs & Practice | TryHackMe, Hack The Box, OverTheWire, Kali, REMnux |

Full list with links and difficulty levels: **[docs/TOOLS.md](docs/TOOLS.md)**

Every tool is tagged **Beginner / Intermediate / Advanced**, so you always know where to start.

---

## 🧭 Noob → Pro guide

The complete roadmap lives in **[docs/GUIDE.md](docs/GUIDE.md)**:

- Stage 0 – Mindset, ethics and building a safe home lab
- Stage 1 – Foundations: Linux, networking, scripting
- Stage 2 – Security fundamentals: crypto, OWASP Top 10, CVE/CVSS, ATT&CK
- Stage 3 – Offensive basics (red team)
- Stage 4 – Defensive security (blue team, DFIR)
- Stage 5 – Specialization tracks (network/ISP, AppSec, cloud, malware RE, GRC)
- Stage 6 – Going pro: research, bug bounty, certifications, career
- A 12-month study plan, a pentest report template and a certification map

---

## ⚙️ Usage

```text
./run.sh                 interactive menu
./run.sh --list          list all tools with install status
./run.sh --installed     only installed tools
./run.sh --missing       only missing tools
./run.sh --install nmap  install a single tool (by name or command)
./run.sh --starter       install the beginner starter pack
./run.sh --markdown      print the catalog as Markdown
./run.sh -y ...          skip confirmation prompts
./run.sh --help
```

Legend in the menu: `[ok ]` installed · `[ no]` not installed · `[web]` online resource.

---

## 💻 Requirements & platforms

| Platform | Support |
|----------|---------|
| Kali / Parrot / Debian / Ubuntu | ✅ Full (installs via `apt`) |
| macOS | ✅ Full for CLI tools (installs via Homebrew) |
| Windows | ✅ Via **WSL2**: `wsl --install -d kali-linux`, then run `./run.sh` inside it. Git Bash can browse the catalog but cannot install. |

Needs only `bash` 3.2+ (default on macOS and every Linux). Some tools install through `pipx`, `go`, `cargo` or `gem`; the script tells you if one of those is missing.

Some packages (for example Metasploit, BloodHound, Maltego) are only in the Kali repositories. On other systems the script shows the website for a manual install.

---

## ➕ Adding a tool

The whole catalog is a table at the top of `run.sh`. Add one line:

```
category | name | command(s) | apt pkg | brew pkg | other install cmd | website | level | description
```

- Use `-` for "none".
- Several commands for detection: `nc,ncat`. Python module: `py:scapy`. File or directory: `/usr/share/seclists`. Online resource: `web`.
- Level is `Beginner`, `Intermediate` or `Advanced`.
- Then refresh the docs: `./run.sh --markdown > docs/TOOLS.md`

Pull requests are welcome. Please only add reputable, maintained tools.

---

## 📁 Repository layout

```
Cybersecurity-Toolkit/
├── run.sh            # the single launcher + tool database
├── README.md
├── LICENSE
└── docs/
    ├── GUIDE.md      # noob-to-pro roadmap
    └── TOOLS.md      # generated tool catalog
```

---

## ⚖️ Legal & ethics

- Only test systems **you own** or have **explicit written permission** to test.
- Unauthorized scanning, access or disruption is illegal in most countries (for example the IT Act, 2000 in India, the CFAA in the US, the Computer Misuse Act in the UK).
- Practice on your own lab, or on platforms built for it (TryHackMe, Hack The Box, OverTheWire, DVWA, Juice Shop).
- This repository only **catalogs and installs** existing, publicly available open-source and commercial tools. It contains no exploits or malware. The authors accept no liability for misuse.

`run.sh` asks you to accept this notice the first time you run it.

---

## 📄 License

MIT. See [LICENSE](LICENSE). Each listed tool keeps its own license.
