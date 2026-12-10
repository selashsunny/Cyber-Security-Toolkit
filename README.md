# Cyber Security Toolkit

<div align="center">

```text
╭──────────────────────────────────────────────────────────────────────────────────────╮
│                                                                                      │
│        ▄███▄ █   █ ████▄ █████ ████▄ █████ ▄███▄ ▄███▄ █     █   █ ███ █████         │
│        █   ▀ ▀█ █▀ █   █ █     █   █   █   █   █ █   █ █     █ ▄█▀  █    █           │
│        █      ▀█▀  ████  ████  ████▀   █   █   █ █   █ █     ███    █    █           │
│        █   ▄   █   █   █ █     █  █▄   █   █   █ █   █ █     █ ▀█▄  █    █           │
│        ▀███▀   █   ████▀ █████ █   █   █   ▀███▀ ▀███▀ █████ █   █ ███   █           │
│                                                                                      │
│                  ◆  CYBERTOOLKIT  v1.1.0  · Toolkit Created By Selash Sunny  ◆      │
│                     700+ tools across 33 categories  ·  Authorized Use Only          │
╰──────────────────────────────────────────────────────────────────────────────────────╯
```

**A single-file Bash TUI launcher, installer, and reference catalog for the cybersecurity and OSINT tool landscape.**

[![Version](https://img.shields.io/badge/version-1.1.0-00d7ff?style=flat-square)](#)
[![Shell](https://img.shields.io/badge/bash-4.0%2B-4eaa25?style=flat-square&logo=gnu-bash&logoColor=white)](#requirements)
[![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS%20%7C%20WSL2-8a2be2?style=flat-square)](#installation--quick-start)
[![Tools](https://img.shields.io/badge/catalog-700%2B%20tools%20%7C%2033%20categories-ffaf00?style=flat-square)](#tool-categories)
[![Use](https://img.shields.io/badge/use-Authorized%20Testing%20Only-ff5f5f?style=flat-square)](#legal--ethical-use)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Requirements](#requirements)
- [Installation & Quick Start](#installation--quick-start)
- [Interactive TUI Guide](#interactive-tui-guide)
- [CLI Reference](#cli-reference)
- [Beginner Starter Pack](#beginner-starter-pack)
- [Tool Categories](#tool-categories)
- [Built-in Learning Path](#built-in-learning-path)
- [How Installation & Detection Work](#how-installation--detection-work)
- [Extending the Tool Catalog](#extending-the-tool-catalog)
- [Configuration & Files](#configuration--files)
- [Generating Markdown Documentation](#generating-markdown-documentation)
- [Contributing](#contributing)
- [Legal & Ethical Use](#legal--ethical-use)
- [License](#license)

---

## Overview

**CyberToolkit** (`run.sh`) consolidates **700+ curated cybersecurity, red team, blue team, DFIR, cloud security, and OSINT tools** into one zero-dependency Bash script. Instead of hunting through scattered bookmarks and repositories, you can browse by discipline, check what is already installed on your machine, install missing tools through your native package manager, open documentation, or launch tools straight from your terminal.

---

## Key Features

- **Modern Terminal UI:** 256-color cyber theme with a gradient `CYBERTOOLKIT` block-art header, rounded borders, responsive width scaling (`60`–`104` columns), and graceful fallbacks for 8-color or non-TTY environments.
- **Live Readiness Tracking:** Visual progress bars (`████░░░░`) and color-coded counters for every category plus a full-system readiness dashboard.
- **Fast Cached Detection:** Checks binaries on `$PATH`, Python modules (`py:module`), local paths (`/usr/share/...`), and web resources once at startup with instant in-memory status refreshes after installs.
- **Multi-Ecosystem Installer:** Automatically resolves installations across `apt-get`, `brew`, `pipx`, `go`, `cargo`, `gem`, `npm`, `docker`, and `git`, with missing-runtime hints.
- **Unified Search & Pagination:** Search across tool names, categories, and descriptions; browse paginated 16-item views with dynamic text truncation.
- **Built-in Deduplication:** Automatically deduplicates entries by tool name at load time.
- **Scriptable CLI Mode:** Export installed/missing inventories, automate installs with `-y`, or regenerate `docs/TOOLS.md` with `--markdown`.
- **Zero External Framework Dependencies:** Pure Bash + standard POSIX/coreutils (`awk`, `tr`, `tput`, `stty`).

---

## Requirements

- **OS:** Kali Linux, Debian, Ubuntu, macOS, or Windows via **WSL2**
- **Shell:** Bash `4.0+` (macOS users should install modern Bash via `brew install bash` if running default macOS Bash 3.2)
- **Optional Package Managers** (detected automatically):
  - System: `apt-get` (Debian/Ubuntu/Kali) or `brew` (macOS)
  - Language / Ecosystem: `pipx`, `go`, `cargo`, `gem`, `npm`, `docker`, `git`

---

## Installation & Quick Start

### Linux (Kali / Debian / Ubuntu) & macOS

```bash
git clone https://github.com/selashsunny/Cyber-Security-Toolkit.git
cd Cyber-Security-Toolkit
chmod +x run.sh
./run.sh
```

### Windows (WSL2)

Native Windows shells (Git Bash / MSYS2 / Cygwin) can browse the catalog and open web links, while local tool installs require WSL2:

```powershell
# Run in PowerShell (Administrator)
wsl --install -d kali-linux
```

Then open your WSL2 terminal and run the Linux commands above.

### First-Run Notice

On first launch, CyberToolkit displays an **Authorized Use Only** prompt. Type `I AGREE` to continue. Your acknowledgment is stored locally so you will not be prompted again.

---

## Interactive TUI Guide

### Status & Level Indicators

| Symbol / Badge | Meaning |
| :--- | :--- |
| `●` (Green) | Tool is installed locally |
| `◇` (Cyan) | Online / web-based resource |
| `○` (Red) | Local tool not yet installed |
| `Beginner` / `Intermediate` / `Advanced` | Suggested skill level |

### Keyboard Shortcuts

#### Main Menu
| Key | Action |
| :--- | :--- |
| `01`–`33` | Open a tool category |
| `s` | Search across tool names, categories, and descriptions |
| `a` | Browse all tools (paginated) |
| `p` | Install the 16-tool Beginner Starter Pack |
| `g` | View the 7-stage Cybersecurity Learning Path |
| `c` | Run System Check (OS, package managers, readiness gauge) |
| `h` | Show CLI usage and options |
| `q` | Quit |

#### Category / Search List View
| Key | Action |
| :--- | :--- |
| `<number>` | Open detailed view for a tool |
| `n` / `p` | Next / Previous page |
| `i` | Install all missing local tools in the current view |
| `b` / `q` | Return to previous menu |

#### Tool Detail View
| Key | Action |
| :--- | :--- |
| `i` | Install the tool (or open URL for web resources) |
| `r` | Run tool (`--help` in pager for CLI tools, detached background launch for GUI apps, browser for web tools) |
| `m` | Open the tool's `man` page |
| `o` | Open official website / repository in default browser |
| `b` / `q` | Return to tool list |

---

## CLI Reference

```text
Usage: ./run.sh [option]
```

| Flag | Description |
| :--- | :--- |
| *(none)* | Launch the interactive TUI menu |
| `--list` | Print all tools with category, difficulty level, and status (`installed`, `missing`, `web`) |
| `--installed` | Print only locally installed tools |
| `--missing` | Print only local tools that are not yet installed |
| `--install NAME` | Install a single tool by display name or binary name (e.g., `./run.sh --install nmap`) |
| `--starter` | Install the Beginner Starter Pack |
| `--markdown` | Export the entire catalog as formatted Markdown tables |
| `-y`, `--yes` | Auto-confirm prompts (non-interactive installs) |
| `-v`, `--version` | Print CyberToolkit version |
| `-h`, `--help` | Display usage information |

### Examples

```bash
# Audit which local tools are already installed
./run.sh --installed

# Find missing tools in a specific category
./run.sh --missing | grep -i "Web App"

# Install a single tool without prompts
./run.sh -y --install gobuster

# Install the full beginner starter pack unattended
./run.sh -y --starter

# Regenerate the Markdown catalog
mkdir -p docs && ./run.sh --markdown > docs/TOOLS.md
```

---

## Beginner Starter Pack

Triggered via `[p]` in the TUI or `./run.sh --starter`, this pack installs 16 foundational utilities for networking, web testing, password auditing, cryptography, metadata inspection, and host hardening:

| Tool | Purpose | Tool | Purpose |
| :--- | :--- | :--- | :--- |
| **nmap** | Port scanning & service enumeration | **sqlmap** | SQL injection detection & testing |
| **tshark** | CLI packet capture & analysis | **john** | Password hash auditing |
| **tcpdump** | Lightweight network traffic capture | **hashcat** | GPU-accelerated hash recovery |
| **whois** | Domain & IP registration lookup | **gpg** | File/email encryption & signing |
| **dig** | DNS record querying & debugging | **openssl** | TLS inspection, certs & hashing |
| **curl** | HTTP request crafting & debugging | **lynis** | Unix/Linux security auditing |
| **nikto** | Web server vulnerability scanning | **exiftool** | Image/document metadata extraction |
| **gobuster** | Directory, DNS & vhost brute-forcing | **ufw** | Host firewall management |

---

## Tool Categories

CyberToolkit organizes **700+ unique entries** across **33 categories**:

| # | Category | Focus Area |
| :-: | :--- | :--- |
| 01 | **Recon & OSINT** | Username, email, phone, domain, DNS, passive intel & dorking |
| 02 | **Scanning & Enumeration** | Port scanning, ARP discovery, SNMP, SMB & web fuzzing |
| 03 | **Vulnerability Assessment** | CVE templates, TLS/SSL auditing, WordPress & network scanners |
| 04 | **Web App Security** | Intercepting proxies, SQLi/XSS/SSRF/CRLF testers & API discovery |
| 05 | **Network Analysis & Traffic** | Packet capture, bandwidth monitoring, packet crafting & MITM labs |
| 06 | **Password & Crypto Auditing** | Hash cracking, online login testing, wordlists & AD credential checks |
| 07 | **Wireless Security** | Wi-Fi monitoring, handshake capture, WPS & rogue-AP testing |
| 08 | **Exploitation & Post-Exploitation** | Exploitation frameworks, AD attack paths, Kerberos & C2 frameworks |
| 09 | **Digital Forensics & Incident Response** | Disk/memory forensics, file carving, Windows logs & rootkit scans |
| 10 | **Reverse Engineering & Malware Analysis** | Disassemblers, debuggers, binary triage, YARA & macro analysis |
| 11 | **Blue Team: Detection & Defense** | IDS/IPS, SIEM/XDR, eBPF monitoring, Sigma rules & SOC case tooling |
| 12 | **Hardening & Compliance** | System audits, CIS/STIG scanning, SSH auditing & file integrity |
| 13 | **Cloud, Container & Code Security** | Container/IaC scanners, AWS/Azure/GCP audits, SAST & secret detection |
| 14 | **Crypto, Privacy & Secure Comms** | Encryption, Tor/I2P, VPNs, MAC spoofing, password vaults & privacy OS |
| 15 | **Dark Web & Tor OSINT** | Clearnet/`.onion` search engines, hidden service auditing & directories |
| 16 | **Data Breach & Leak Search** | Credential exposure lookups, infostealer intel & breach monitors |
| 17 | **Steganography & CTF** | Hex dumps, image/audio stego tools & binary exploitation libraries |
| 18 | **Online Tools & Threat Intel (web)** | Malware sandboxes, IOC feeds, APT trackers, MITRE ATT&CK & CyberChef |
| 19 | **Platforms, Labs & Practice (web)** | CTF arenas, vulnerable VMs, security distros, bug bounty & tutorials |
| 20 | **Geolocation & Image OSINT** | Satellite/3D maps, shadow analysis, reverse image & AI-image forensics |
| 21 | **Facial Recognition & People Search** | Reverse face search, biometric libraries & public people directories |
| 22 | **Mobile Application Security** | Android/iOS static & dynamic analysis, APK decompiling & Frida |
| 23 | **Financial & Public Records Intelligence** | Corporate registries, filings, VIN/plate lookups, FOIA & court records |
| 24 | **Hardware Hacking** | SDR, RFID/NFC, Wi-Fi adapters & physical security testing hardware |
| 25 | **Social Media & Content Intelligence** | Instagram, X/Twitter, Reddit, TikTok, Discord & social analytics |
| 26 | **Telegram & Regional OSINT** | Telegram channel analytics/archiving, VK tools & regional OSINT packs |
| 27 | **Blockchain & Crypto Intelligence** | Block explorers, transaction flow graphing & on-chain compliance |
| 28 | **Transparency & Leak Archives** | Public document archives, Wayback Machine & declassified vaults |
| 29 | **Social Engineering (Authorized Testing)** | Phishing simulation & awareness-testing frameworks |
| 30 | **Bug Bounty Recon Automation** | Subdomain pipelines, URL harvesting, headless screenshots & CLI glue |
| 31 | **AI-Powered OSINT & Research** | Computer vision, AI Burp extensions & source-grounded AI assistants |
| 32 | **All-in-One Frameworks & Wordlists** | Multi-tool launchers, recon pipelines & classic password wordlists |
| 33 | **OSINT APIs & Browser Extensions** | Intelligence APIs & investigator browser add-ons |

---

## Built-in Learning Path

Press `[g]` from the main menu to review the structured progression built into the launcher:

- **Stage 0 — Mindset & Lab:** Ethics, legal boundaries, and setting up an isolated home lab (Kali VM + practice targets).
- **Stage 1 — Foundations:** Linux CLI, TCP/IP, DNS, HTTP/TLS, scripting (`dig`, `curl`, `tcpdump`, `wireshark`, `nmap`, OverTheWire Bandit).
- **Stage 2 — Security Core:** Cryptography, authentication, OWASP Top 10, CVE/CVSS, MITRE ATT&CK.
- **Stage 3 — Offensive Basics:** Recon → Scan → Enumerate → Exploit → Report (`nmap`, `burp`, `sqlmap`, `hydra`, `msf`, TryHackMe, PortSwigger).
- **Stage 4 — Defensive & DFIR:** Logging, IDS, hardening, incident response, forensics (`suricata`, `zeek`, `wazuh`, `lynis`, CyberDefenders, LetsDefend).
- **Stage 5 — Specialize:** Network/ISP, AppSec, Cloud, Malware RE, DFIR, or GRC.
- **Stage 6 — Pro Level:** Vulnerability research, CVEs, bug bounties, advanced certifications, mentoring.

---

## How Installation & Detection Work

### 1. Tool Detection (`check_installed`)
Each tool entry defines one or more detection probes in its `command(s)` column:
- `binary1,binary2` — checks `$PATH` using `command -v`
- `py:module` — checks Python importability via `python3 -c "import module"`
- `/path/to/file` — checks filesystem existence (`[ -e ... ]`)
- `web` — marks the entry as an online resource (`◇`)

### 2. Installation Priority (`install_tool`)
When installing a missing local tool, CyberToolkit automatically tries:
1. **`apt-get install -y`** (runs `apt-get update` once per session via `sudo`/root if on Debian/Ubuntu/Kali)
2. **`brew install`** (if Homebrew is available)
3. **Fallback command** (`pipx`, `go install`, `cargo install`, `gem install`, `npm install -g`, `docker pull`, or `git clone`)
4. If no automated method is defined, displays the tool's official URL for manual setup.

### 3. Launching Tools (`run_tool`)
- **Web resources:** Opened via `xdg-open`, `open`, `wslview`, or `explorer.exe`.
- **GUI tools** (`wireshark`, `burpsuite`, `zaproxy`, `ghidra`, `autopsy`, `cutter`, `maltego`, `bloodhound`, `veracrypt`, `keepassxc`, `onionshare`, `bleachbit`): Launched detached via `nohup`.
- **CLI tools:** Displays `<tool> --help` in `${PAGER:-less}` (use `[m]` for the full man page).

---

## Extending the Tool Catalog

Everything lives in the `tools_db()` heredoc inside `run.sh`. Adding a tool requires **one line** with 9 pipe-delimited (`|`) fields—no other code needs to be edited:

```text
category|name|command(s)|apt pkg|brew pkg|other install cmd|website|level|description
```

| Field | Format / Example |
| :--- | :--- |
| `category` | Existing or new category name (e.g., `Web App Security`) |
| `name` | Display name (deduplicated case-insensitively at load time) |
| `command(s)` | Comma-separated binaries (`nc,ncat`), `py:scapy`, `/usr/share/seclists`, or `web` |
| `apt pkg` | Debian/Kali package name, or `-` |
| `brew pkg` | Homebrew formula/cask name, or `-` |
| `other install cmd` | Fallback install command (`pipx`, `go`, `cargo`, `gem`, `npm`, `docker`, `git`), or `-` |
| `website` | Official homepage or GitHub repository URL |
| `level` | `Beginner`, `Intermediate`, or `Advanced` |
| `description` | Concise one-line summary |

Example entry:

```text
Scanning & Enumeration|RustScan|rustscan|-|rustscan|cargo install rustscan|https://github.com/RustScan/RustScan|Intermediate|Fast port scanner that hands results to Nmap
```

---

## Configuration & Files

| Path | Description |
| :--- | :--- |
| `run.sh` | Standalone CyberToolkit executable and embedded tool database |
| `${XDG_CONFIG_HOME:-$HOME/.config}/cybertoolkit/accepted` | Timestamp file recording acceptance of the authorized-use notice |
| `docs/TOOLS.md` *(optional)* | Auto-generated Markdown catalog created by `./run.sh --markdown` |

### PATH Tip for Go / Python / Rust Tools

If you install tools via `pipx`, `go`, or `cargo`, ensure their binary directories are in your shell profile (`~/.bashrc` or `~/.zshrc`):

```bash
export PATH="$PATH:$HOME/.local/bin:$HOME/go/bin:$HOME/.cargo/bin"
```

---

## Generating Markdown Documentation

Keep a browsable Markdown catalog in sync with `run.sh` automatically:

```bash
mkdir -p docs
./run.sh --markdown > docs/TOOLS.md
```

---

## Contributing

1. Fork the repository and create a feature branch (`git checkout -b add-tools`).
2. Add or update entries in `tools_db()` inside `run.sh`.
3. Validate syntax and check for issues:
   ```bash
   bash -n run.sh
   ./run.sh --list | head
   ```
4. Regenerate `docs/TOOLS.md` if tracked in your repository (`./run.sh --markdown > docs/TOOLS.md`).
5. Open a Pull Request describing your additions.

---

## Legal & Ethical Use

> **WARNING — AUTHORIZED USE ONLY**
>
> CyberToolkit is provided strictly for **authorized security testing, defensive engineering, OSINT research, and educational labs**.
>
> Many tools cataloged in this project can disrupt systems, expose sensitive data, or violate computer crime and privacy laws if misused. **Only test systems, networks, and accounts that you own or have explicit written permission to assess.** The authors and contributors assume no liability and are not responsible for any misuse or damage caused by this software.

---

## License

This project is released under the [MIT License](LICENSE). Individual third-party tools referenced or installed by CyberToolkit remain subject to their respective licenses.
