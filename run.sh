#!/usr/bin/env bash
#
# run.sh - CyberToolkit: one launcher for the whole cybersecurity tool landscape.
#
#   ./run.sh              interactive menu (categories -> tools -> install / run / docs)
#   ./run.sh --list       print every tool and whether it is installed
#   ./run.sh --help       all options
#
# Works on Kali / Debian / Ubuntu (apt) and macOS (Homebrew). On Windows use WSL2.
# For authorized security testing, learning and defense ONLY. See README.md.

VERSION="1.0.0"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/cybertoolkit"
ACK_FILE="$CONFIG_DIR/accepted"
ASSUME_YES=0
APT_UPDATED=0
GUI_TOOLS="wireshark burpsuite zaproxy ghidra ghidraRun autopsy cutter maltego bloodhound veracrypt keepassxc"
STARTER_PACK="nmap tshark tcpdump whois dig curl nikto gobuster sqlmap john hashcat gpg openssl lynis exiftool ufw"

# ----------------------------------------------------------------------------
# Colors (only when writing to a capable terminal)
# ----------------------------------------------------------------------------
if [ -t 1 ] && command -v tput >/dev/null 2>&1 && [ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]; then
  B=$(tput bold); D=$(tput dim); R=$(tput setaf 1); G=$(tput setaf 2)
  Y=$(tput setaf 3); C=$(tput setaf 6); N=$(tput sgr0)
else
  B=""; D=""; R=""; G=""; Y=""; C=""; N=""
fi

# ----------------------------------------------------------------------------
# TOOL DATABASE
# Format (pipe separated, 9 fields):
#   category | name | command(s) | apt pkg | brew pkg | other install cmd | website | level | description
# command(s): comma list; "py:mod" = python module; "/path" = file/dir; "web" = online resource
# Use "-" for "none". To add a tool, add one line here - nothing else to change.
# ----------------------------------------------------------------------------
tools_db() { cat <<'DB'
Recon & OSINT|whois|whois|whois|whois|-|https://www.iana.org/whois|Beginner|Look up domain and IP registration details
Recon & OSINT|dig|dig|dnsutils|bind|-|https://www.isc.org/bind/|Beginner|Query DNS records (A, MX, TXT, NS) and debug resolution
Recon & OSINT|dnsrecon|dnsrecon|dnsrecon|dnsrecon|-|https://github.com/darkoperator/dnsrecon|Intermediate|DNS enumeration, zone transfer checks and brute force
Recon & OSINT|theHarvester|theHarvester,theharvester|theharvester|-|-|https://github.com/laramies/theHarvester|Beginner|Collect emails, subdomains and hosts from public sources
Recon & OSINT|Amass|amass|amass|amass|go install -v github.com/owasp-amass/amass/v4/...@master|https://github.com/owasp-amass/amass|Intermediate|In-depth attack surface mapping and subdomain discovery
Recon & OSINT|Subfinder|subfinder|subfinder|subfinder|go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest|https://github.com/projectdiscovery/subfinder|Beginner|Fast passive subdomain discovery
Recon & OSINT|recon-ng|recon-ng|recon-ng|-|-|https://github.com/lanmaster53/recon-ng|Intermediate|Modular web reconnaissance framework
Recon & OSINT|SpiderFoot|spiderfoot|spiderfoot|-|-|https://github.com/smicallef/spiderfoot|Intermediate|Automated OSINT collection with a web UI
Recon & OSINT|Sherlock|sherlock|sherlock|sherlock|pipx install sherlock-project|https://github.com/sherlock-project/sherlock|Beginner|Find usernames across hundreds of social networks
Recon & OSINT|ExifTool|exiftool|libimage-exiftool-perl|exiftool|-|https://exiftool.org|Beginner|Read and strip metadata from images, PDFs and documents
Recon & OSINT|Shodan CLI|shodan|python3-shodan|-|pipx install shodan|https://cli.shodan.io|Intermediate|Search internet-exposed devices from the terminal (API key needed)
Recon & OSINT|Maltego|maltego|maltego|-|-|https://www.maltego.com|Intermediate|Graph-based link analysis for OSINT investigations (GUI)
Scanning & Enumeration|Nmap|nmap|nmap|nmap|-|https://nmap.org|Beginner|Port scanning, service detection and NSE scripts - learn this first
Scanning & Enumeration|Masscan|masscan|masscan|masscan|-|https://github.com/robertdavidgraham/masscan|Intermediate|Very fast TCP port scanner for large address ranges
Scanning & Enumeration|RustScan|rustscan|-|rustscan|cargo install rustscan|https://github.com/RustScan/RustScan|Intermediate|Fast port scanner that hands results to Nmap
Scanning & Enumeration|arp-scan|arp-scan|arp-scan|arp-scan|-|https://github.com/royhills/arp-scan|Beginner|Discover hosts on the local network using ARP
Scanning & Enumeration|netdiscover|netdiscover|netdiscover|-|-|https://github.com/netdiscover-scanner/netdiscover|Beginner|Active and passive ARP host discovery
Scanning & Enumeration|snmpwalk|snmpwalk|snmp|net-snmp|-|https://www.net-snmp.org|Intermediate|Walk SNMP trees on routers and switches - key for network audits
Scanning & Enumeration|enum4linux-ng|enum4linux-ng|enum4linux-ng|-|pipx install enum4linux-ng|https://github.com/cddmp/enum4linux-ng|Intermediate|Enumerate SMB/Windows hosts: shares, users, policies
Scanning & Enumeration|Gobuster|gobuster|gobuster|gobuster|go install github.com/OJ/gobuster/v3@latest|https://github.com/OJ/gobuster|Beginner|Brute-force directories, DNS subdomains and virtual hosts
Scanning & Enumeration|ffuf|ffuf|ffuf|ffuf|go install github.com/ffuf/ffuf/v2@latest|https://github.com/ffuf/ffuf|Intermediate|Fast web fuzzer for paths, parameters and headers
Scanning & Enumeration|WhatWeb|whatweb|whatweb|-|-|https://github.com/urbanadventurer/WhatWeb|Beginner|Fingerprint web technologies, CMS and server versions
Vulnerability Assessment|Nuclei|nuclei|nuclei|nuclei|go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest|https://github.com/projectdiscovery/nuclei|Intermediate|Template-based scanner for known CVEs and misconfigurations
Vulnerability Assessment|OpenVAS / GVM|gvmd|gvm|-|-|https://greenbone.github.io/docs/|Intermediate|Full open-source vulnerability management suite (Greenbone)
Vulnerability Assessment|Nikto|nikto|nikto|nikto|-|https://github.com/sullo/nikto|Beginner|Classic web server scanner for dangerous files and old software
Vulnerability Assessment|testssl.sh|testssl.sh,testssl|testssl.sh|testssl|-|https://testssl.sh|Beginner|Test TLS/SSL ciphers, protocols and known flaws
Vulnerability Assessment|sslscan|sslscan|sslscan|sslscan|-|https://github.com/rbsec/sslscan|Beginner|Quick TLS cipher and certificate check
Vulnerability Assessment|WPScan|wpscan|wpscan|wpscan|gem install wpscan|https://wpscan.com|Beginner|WordPress vulnerability scanner
Web App Security|Burp Suite|burpsuite|burpsuite|-|-|https://portswigger.net/burp|Beginner|Industry-standard intercepting proxy and web testing suite (GUI)
Web App Security|OWASP ZAP|zaproxy|zaproxy|-|-|https://www.zaproxy.org|Beginner|Free intercepting proxy and web scanner (GUI)
Web App Security|sqlmap|sqlmap|sqlmap|sqlmap|-|https://sqlmap.org|Intermediate|Detect and test SQL injection flaws
Web App Security|wfuzz|wfuzz|wfuzz|-|pipx install wfuzz|https://github.com/xmendez/wfuzz|Intermediate|Web application fuzzer
Web App Security|dirb|dirb|dirb|-|-|https://sourceforge.net/projects/dirb/|Beginner|Simple web content scanner
Web App Security|mitmproxy|mitmproxy|mitmproxy|mitmproxy|-|https://mitmproxy.org|Intermediate|Interactive HTTPS proxy to inspect and modify traffic
Web App Security|curl|curl|curl|curl|-|https://curl.se|Beginner|Swiss-army knife for crafting and debugging HTTP requests
Network Analysis & Traffic|Wireshark|wireshark|wireshark|-|-|https://www.wireshark.org|Beginner|The standard packet analyzer (GUI)
Network Analysis & Traffic|TShark|tshark|tshark|wireshark|-|https://www.wireshark.org/docs/man-pages/tshark.html|Beginner|Command-line Wireshark for scripted captures
Network Analysis & Traffic|tcpdump|tcpdump|tcpdump|tcpdump|-|https://www.tcpdump.org|Beginner|Capture and filter packets from the command line
Network Analysis & Traffic|Netcat|nc,ncat|netcat-openbsd|netcat|-|https://nmap.org/ncat/|Beginner|Read/write raw TCP/UDP: banner grabbing, simple listeners
Network Analysis & Traffic|mtr|mtr|mtr-tiny|mtr|-|https://github.com/traviscross/mtr|Beginner|Traceroute and ping combined for path diagnosis
Network Analysis & Traffic|iperf3|iperf3|iperf3|iperf3|-|https://iperf.fr|Beginner|Measure network throughput between two hosts
Network Analysis & Traffic|iftop|iftop|iftop|iftop|-|https://pdw.ex-parrot.com/iftop/|Beginner|Live per-connection bandwidth usage
Network Analysis & Traffic|nethogs|nethogs|nethogs|nethogs|-|https://github.com/raboof/nethogs|Beginner|Bandwidth usage per process
Network Analysis & Traffic|termshark|termshark|termshark|termshark|-|https://github.com/gcla/termshark|Intermediate|Wireshark-style terminal UI
Network Analysis & Traffic|Bettercap|bettercap|bettercap|bettercap|-|https://www.bettercap.org|Advanced|Network monitoring and MITM framework - lab use only
Network Analysis & Traffic|hping3|hping3|hping3|hping|-|https://www.hping.org|Advanced|Craft custom TCP/IP packets for firewall and stack testing
Network Analysis & Traffic|Scapy|scapy,py:scapy|python3-scapy|-|pipx install scapy|https://scapy.net|Advanced|Python packet crafting and dissection
Password & Crypto Auditing|John the Ripper|john|john|john-jumbo|-|https://www.openwall.com/john/|Intermediate|Password hash cracker for auditing weak passwords
Password & Crypto Auditing|Hashcat|hashcat|hashcat|hashcat|-|https://hashcat.net/hashcat/|Intermediate|GPU-accelerated password recovery
Password & Crypto Auditing|Hydra|hydra|hydra|hydra|-|https://github.com/vanhauser-thc/thc-hydra|Intermediate|Online login tester for network services
Password & Crypto Auditing|Medusa|medusa|medusa|medusa|-|https://github.com/jmk-foofus/medusa|Intermediate|Parallel login tester
Password & Crypto Auditing|CeWL|cewl|cewl|cewl|-|https://github.com/digininja/CeWL|Intermediate|Build custom wordlists by spidering a website
Password & Crypto Auditing|Crunch|crunch|crunch|crunch|-|https://sourceforge.net/projects/crunch-wordlist/|Beginner|Generate wordlists from patterns
Password & Crypto Auditing|hashID|hashid|hashid|-|pipx install hashid|https://github.com/psypanda/hashID|Beginner|Identify hash types
Password & Crypto Auditing|SecLists|/usr/share/seclists,/opt/homebrew/share/seclists,/usr/local/share/seclists|seclists|seclists|-|https://github.com/danielmiessler/SecLists|Beginner|Huge collection of wordlists for fuzzing and auditing
Wireless Security|Aircrack-ng|aircrack-ng|aircrack-ng|aircrack-ng|-|https://www.aircrack-ng.org|Intermediate|Wi-Fi security auditing suite (monitor, capture, test)
Wireless Security|Kismet|kismet|kismet|kismet|-|https://www.kismetwireless.net|Intermediate|Wireless network detector, sniffer and IDS
Wireless Security|wavemon|wavemon|wavemon|-|-|https://github.com/uoaerg/wavemon|Beginner|Live Wi-Fi signal and link monitor
Wireless Security|iw|iw|iw|-|-|https://wireless.docs.kernel.org/en/latest/en/users/documentation/iw.html|Beginner|Configure and inspect Linux wireless interfaces
Wireless Security|hcxtools|hcxpcapngtool|hcxtools|hcxtools|-|https://github.com/ZerBea/hcxtools|Advanced|Convert Wi-Fi captures for offline auditing
Exploitation & Post-Exploitation|Metasploit Framework|msfconsole|metasploit-framework|-|-|https://www.metasploit.com|Intermediate|The most widely used exploitation and validation framework
Exploitation & Post-Exploitation|searchsploit|searchsploit|exploitdb|exploitdb|-|https://www.exploit-db.com|Beginner|Offline search of the Exploit-DB archive
Exploitation & Post-Exploitation|Impacket|impacket-secretsdump,secretsdump.py,py:impacket|python3-impacket|-|pipx install impacket|https://github.com/fortra/impacket|Advanced|Python toolkit for Windows network protocols (SMB, Kerberos)
Exploitation & Post-Exploitation|NetExec|nxc,netexec|netexec|netexec|pipx install git+https://github.com/Pennyw0rth/NetExec|https://github.com/Pennyw0rth/NetExec|Advanced|Assess Active Directory, SMB, WinRM and SSH at scale
Exploitation & Post-Exploitation|BloodHound|bloodhound|bloodhound|-|-|https://github.com/SpecterOps/BloodHound|Advanced|Map Active Directory attack paths (GUI)
Digital Forensics & Incident Response|Autopsy|autopsy|autopsy|-|-|https://www.autopsy.com|Intermediate|GUI disk forensics platform built on The Sleuth Kit
Digital Forensics & Incident Response|The Sleuth Kit|fls|sleuthkit|sleuthkit|-|https://www.sleuthkit.org|Intermediate|Command-line disk image and file system analysis
Digital Forensics & Incident Response|Volatility 3|vol,vol.py,volatility3|volatility3|-|pipx install volatility3|https://github.com/volatilityfoundation/volatility3|Advanced|Memory forensics framework
Digital Forensics & Incident Response|Binwalk|binwalk|binwalk|binwalk|-|https://github.com/ReFirmLabs/binwalk|Intermediate|Firmware analysis and embedded file extraction
Digital Forensics & Incident Response|Foremost|foremost|foremost|-|-|https://foremost.sourceforge.net|Beginner|Carve deleted files out of disk images
Digital Forensics & Incident Response|bulk_extractor|bulk_extractor|bulk-extractor|bulk_extractor|-|https://github.com/simsong/bulk_extractor|Intermediate|Extract emails, URLs and artifacts from disk images
Digital Forensics & Incident Response|TestDisk / PhotoRec|testdisk|testdisk|testdisk|-|https://www.cgsecurity.org|Beginner|Recover partitions and deleted files
Digital Forensics & Incident Response|GNU ddrescue|ddrescue|gddrescue|ddrescue|-|https://www.gnu.org/software/ddrescue/|Beginner|Image failing drives with minimal data loss
Digital Forensics & Incident Response|Plaso (log2timeline)|log2timeline.py,log2timeline|plaso-tools|-|-|https://plaso.readthedocs.io|Advanced|Build super timelines from logs and artifacts
Digital Forensics & Incident Response|rkhunter|rkhunter|rkhunter|rkhunter|-|https://rkhunter.sourceforge.net|Beginner|Scan Linux for rootkits and suspicious changes
Digital Forensics & Incident Response|chkrootkit|chkrootkit|chkrootkit|-|-|http://www.chkrootkit.org|Beginner|Check Linux for known rootkits
Digital Forensics & Incident Response|ClamAV|clamscan|clamav|clamav|-|https://www.clamav.net|Beginner|Open-source antivirus scanner
Reverse Engineering & Malware Analysis|Ghidra|ghidra,ghidraRun|ghidra|ghidra|-|https://ghidra-sre.org|Advanced|Open-source reverse engineering suite from the NSA (GUI)
Reverse Engineering & Malware Analysis|radare2|r2|radare2|radare2|-|https://rada.re|Advanced|Scriptable reverse engineering framework
Reverse Engineering & Malware Analysis|Cutter|cutter|cutter|-|-|https://cutter.re|Advanced|GUI front-end for radare2/Rizin
Reverse Engineering & Malware Analysis|GDB|gdb|gdb|gdb|-|https://www.sourceware.org/gdb/|Intermediate|The GNU debugger for native binaries
Reverse Engineering & Malware Analysis|binutils (strings, objdump)|objdump|binutils|binutils|-|https://www.gnu.org/software/binutils/|Beginner|strings, objdump, readelf: first look at any binary
Reverse Engineering & Malware Analysis|strace|strace|strace|-|-|https://strace.io|Intermediate|Trace the system calls a program makes
Reverse Engineering & Malware Analysis|YARA|yara|yara|yara|-|https://virustotal.github.io/yara/|Intermediate|Pattern matching to identify and classify malware
Reverse Engineering & Malware Analysis|capa|capa|-|capa|-|https://github.com/mandiant/capa|Advanced|Detect capabilities in executables
Reverse Engineering & Malware Analysis|UPX|upx|upx-ucl|upx|-|https://upx.github.io|Beginner|Pack and unpack executables - common in malware triage
Reverse Engineering & Malware Analysis|oletools|olevba|python3-oletools|-|pipx install oletools|https://github.com/decalage2/oletools|Intermediate|Analyze malicious Office documents and macros
Blue Team: Detection & Defense|Snort|snort|snort|snort|-|https://www.snort.org|Intermediate|Classic network IDS/IPS
Blue Team: Detection & Defense|Suricata|suricata|suricata|suricata|-|https://suricata.io|Intermediate|High-performance IDS/IPS and network security monitor
Blue Team: Detection & Defense|Zeek|zeek|zeek|zeek|-|https://zeek.org|Advanced|Network analysis framework that produces rich logs
Blue Team: Detection & Defense|Wazuh agent|/var/ossec/bin/wazuh-control|-|-|-|https://wazuh.com|Intermediate|Open-source SIEM/XDR: host monitoring and log analysis
Blue Team: Detection & Defense|Fail2ban|fail2ban-client|fail2ban|fail2ban|-|https://github.com/fail2ban/fail2ban|Beginner|Ban IPs that show brute-force behavior
Blue Team: Detection & Defense|CrowdSec|crowdsec|-|crowdsec|-|https://www.crowdsec.net|Intermediate|Collaborative IPS using shared threat intelligence
Blue Team: Detection & Defense|osquery|osqueryi|-|-|-|https://osquery.io|Intermediate|Query endpoints with SQL for visibility and hunting
Blue Team: Detection & Defense|UFW|ufw|ufw|-|-|https://launchpad.net/ufw|Beginner|Simple firewall front-end for iptables/nftables
Blue Team: Detection & Defense|nftables|nft|nftables|-|-|https://netfilter.org/projects/nftables/|Intermediate|Modern Linux packet filtering framework
Blue Team: Detection & Defense|Sigma CLI|sigma|-|-|pipx install sigma-cli|https://sigmahq.io|Advanced|Convert generic Sigma detection rules into SIEM queries
Hardening & Compliance|Lynis|lynis|lynis|lynis|-|https://cisofy.com/lynis/|Beginner|Security audit and hardening scanner for Unix/Linux
Hardening & Compliance|OpenSCAP|oscap|openscap-scanner|-|-|https://www.open-scap.org|Intermediate|Scan systems against CIS/STIG compliance profiles
Hardening & Compliance|ssh-audit|ssh-audit|ssh-audit|ssh-audit|pipx install ssh-audit|https://github.com/jtesta/ssh-audit|Beginner|Audit SSH server and client configuration
Hardening & Compliance|AIDE|aide|aide|aide|-|https://aide.github.io|Intermediate|File integrity monitoring
Hardening & Compliance|auditd|auditctl|auditd|-|-|https://github.com/linux-audit/audit-userspace|Intermediate|Linux kernel audit logging
Cloud, Container & Code Security|Trivy|trivy|-|trivy|-|https://trivy.dev|Beginner|Scan containers, IaC and dependencies for vulnerabilities
Cloud, Container & Code Security|Grype|grype|-|grype|-|https://github.com/anchore/grype|Beginner|Vulnerability scanner for images and filesystems
Cloud, Container & Code Security|Prowler|prowler|-|prowler|pipx install prowler|https://github.com/prowler-cloud/prowler|Intermediate|AWS/Azure/GCP security best-practice assessments
Cloud, Container & Code Security|ScoutSuite|scout|-|-|pipx install scoutsuite|https://github.com/nccgroup/ScoutSuite|Intermediate|Multi-cloud security auditing
Cloud, Container & Code Security|Checkov|checkov|-|checkov|pipx install checkov|https://www.checkov.io|Intermediate|Static analysis for Terraform, CloudFormation and Kubernetes
Cloud, Container & Code Security|kube-bench|kube-bench|-|-|-|https://github.com/aquasecurity/kube-bench|Intermediate|Check Kubernetes against the CIS benchmark
Cloud, Container & Code Security|Gitleaks|gitleaks|gitleaks|gitleaks|-|https://github.com/gitleaks/gitleaks|Beginner|Find secrets committed to git repositories
Cloud, Container & Code Security|TruffleHog|trufflehog|-|trufflehog|-|https://github.com/trufflesecurity/trufflehog|Intermediate|Find and verify leaked credentials
Cloud, Container & Code Security|Semgrep|semgrep|-|semgrep|pipx install semgrep|https://semgrep.dev|Intermediate|Fast static analysis with custom rules
Cloud, Container & Code Security|Bandit|bandit|bandit|bandit|pipx install bandit|https://github.com/PyCQA/bandit|Beginner|Security linter for Python code
Crypto, Privacy & Secure Comms|GnuPG|gpg|gnupg|gnupg|-|https://gnupg.org|Beginner|Encrypt, sign and verify files and email
Crypto, Privacy & Secure Comms|OpenSSL|openssl|openssl|openssl|-|https://www.openssl.org|Beginner|Certificates, keys, TLS testing and hashing
Crypto, Privacy & Secure Comms|age|age|age|age|-|https://age-encryption.org|Beginner|Simple modern file encryption
Crypto, Privacy & Secure Comms|VeraCrypt|veracrypt|-|-|-|https://veracrypt.fr|Beginner|Disk and container encryption (GUI)
Crypto, Privacy & Secure Comms|KeePassXC|keepassxc|keepassxc|-|-|https://keepassxc.org|Beginner|Offline password manager
Crypto, Privacy & Secure Comms|Tor|tor|tor|tor|-|https://www.torproject.org|Beginner|Anonymity network client
Crypto, Privacy & Secure Comms|WireGuard|wg|wireguard-tools|wireguard-tools|-|https://www.wireguard.com|Intermediate|Fast, modern VPN
Crypto, Privacy & Secure Comms|proxychains-ng|proxychains4,proxychains|proxychains4|proxychains-ng|-|https://github.com/rofl0r/proxychains-ng|Intermediate|Force programs through proxy chains
Steganography & CTF|xxd|xxd|xxd|-|-|https://github.com/vim/vim/tree/master/src/xxd|Beginner|Hex dump and reverse hex dump
Steganography & CTF|Steghide|steghide|steghide|-|-|https://steghide.sourceforge.net|Beginner|Hide and extract data in images and audio
Steganography & CTF|zsteg|zsteg|-|-|gem install zsteg|https://github.com/zed-0xff/zsteg|Intermediate|Detect hidden data in PNG and BMP files
Steganography & CTF|Stegseek|stegseek|stegseek|-|-|https://github.com/RickdeJager/stegseek|Intermediate|Fast steghide password cracker
Steganography & CTF|pwntools|py:pwn|python3-pwntools|-|python3 -m pip install --user --break-system-packages pwntools|https://docs.pwntools.com|Advanced|Python library for CTFs and exploit development
Online Tools & Threat Intel (web)|CyberChef|web|-|-|-|https://gchq.github.io/CyberChef/|Beginner|Encode, decode, decrypt and analyze data in the browser
Online Tools & Threat Intel (web)|VirusTotal|web|-|-|-|https://www.virustotal.com|Beginner|Scan files, URLs and hashes with dozens of engines
Online Tools & Threat Intel (web)|Shodan|web|-|-|-|https://www.shodan.io|Beginner|Search engine for internet-connected devices
Online Tools & Threat Intel (web)|Censys|web|-|-|-|https://search.censys.io|Intermediate|Internet-wide host and certificate search
Online Tools & Threat Intel (web)|urlscan.io|web|-|-|-|https://urlscan.io|Beginner|Sandbox-scan and screenshot suspicious URLs
Online Tools & Threat Intel (web)|ANY.RUN|web|-|-|-|https://any.run|Intermediate|Interactive online malware sandbox
Online Tools & Threat Intel (web)|Hybrid Analysis|web|-|-|-|https://www.hybrid-analysis.com|Intermediate|Free automated malware analysis reports
Online Tools & Threat Intel (web)|AbuseIPDB|web|-|-|-|https://www.abuseipdb.com|Beginner|Check and report malicious IP addresses
Online Tools & Threat Intel (web)|Spamhaus|web|-|-|-|https://www.spamhaus.org|Intermediate|Blocklists and reputation data - vital for ISPs
Online Tools & Threat Intel (web)|MXToolbox|web|-|-|-|https://mxtoolbox.com|Beginner|DNS, mail and blacklist lookups
Online Tools & Threat Intel (web)|Have I Been Pwned|web|-|-|-|https://haveibeenpwned.com|Beginner|Check whether an email appeared in known breaches
Online Tools & Threat Intel (web)|SSL Labs|web|-|-|-|https://www.ssllabs.com/ssltest/|Beginner|Grade a public site's TLS configuration
Online Tools & Threat Intel (web)|Security Headers|web|-|-|-|https://securityheaders.com|Beginner|Grade a site's HTTP security headers
Online Tools & Threat Intel (web)|MITRE ATT&CK|web|-|-|-|https://attack.mitre.org|Beginner|Knowledge base of adversary tactics and techniques
Online Tools & Threat Intel (web)|NVD|web|-|-|-|https://nvd.nist.gov|Beginner|National Vulnerability Database: CVE details and CVSS scores
Online Tools & Threat Intel (web)|GTFOBins|web|-|-|-|https://gtfobins.github.io|Intermediate|Unix binaries that can be abused for privilege escalation
Online Tools & Threat Intel (web)|OWASP Cheat Sheets|web|-|-|-|https://cheatsheetseries.owasp.org|Beginner|Practical secure-development and defense cheat sheets
Platforms, Labs & Practice (web)|TryHackMe|web|-|-|-|https://tryhackme.com|Beginner|Guided browser-based labs - the best starting point
Platforms, Labs & Practice (web)|Hack The Box|web|-|-|-|https://www.hackthebox.com|Intermediate|Realistic machines and challenges, plus Academy paths
Platforms, Labs & Practice (web)|OverTheWire|web|-|-|-|https://overthewire.org/wargames/|Beginner|Linux command-line wargames (start with Bandit)
Platforms, Labs & Practice (web)|PortSwigger Academy|web|-|-|-|https://portswigger.net/web-security|Beginner|Free, best-in-class web security training with labs
Platforms, Labs & Practice (web)|picoCTF|web|-|-|-|https://picoctf.org|Beginner|Beginner-friendly CTF platform
Platforms, Labs & Practice (web)|OWASP Juice Shop|web|-|-|-|https://owasp.org/www-project-juice-shop/|Beginner|Deliberately insecure web app for practice (self-host)
Platforms, Labs & Practice (web)|DVWA|web|-|-|-|https://github.com/digininja/DVWA|Beginner|Damn Vulnerable Web App for local labs
Platforms, Labs & Practice (web)|VulnHub|web|-|-|-|https://www.vulnhub.com|Intermediate|Downloadable vulnerable VMs
Platforms, Labs & Practice (web)|LetsDefend|web|-|-|-|https://letsdefend.io|Beginner|SOC analyst simulation and alert triage practice
Platforms, Labs & Practice (web)|CyberDefenders|web|-|-|-|https://cyberdefenders.org|Intermediate|Blue-team labs: DFIR, SOC and threat hunting
Platforms, Labs & Practice (web)|Kali Linux|web|-|-|-|https://www.kali.org|Beginner|Pentest distribution with most tools preinstalled
Platforms, Labs & Practice (web)|Security Onion|web|-|-|-|https://securityonionsolutions.com|Intermediate|Free network security monitoring and SOC platform
Platforms, Labs & Practice (web)|REMnux|web|-|-|-|https://remnux.org|Advanced|Linux toolkit for malware reverse engineering
Platforms, Labs & Practice (web)|FLARE VM|web|-|-|-|https://github.com/mandiant/flare-vm|Advanced|Windows malware analysis environment
DB
}

# ----------------------------------------------------------------------------
# Helpers
# ----------------------------------------------------------------------------
have()  { command -v "$1" >/dev/null 2>&1; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }
pause() { read -r -p "  Press Enter to continue..." _ || true; }

confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  local a; read -r -p "  $1 [y/N] " a || return 1
  case "$a" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

priv() {
  if [ "$(id -u)" -eq 0 ]; then "$@"
  elif have sudo; then sudo "$@"
  else echo "  Need root or sudo to run: $*"; return 1; fi
}

open_url() {
  if   have xdg-open;     then xdg-open "$1" >/dev/null 2>&1 &
  elif have open;         then open "$1"
  elif have wslview;      then wslview "$1"
  elif have explorer.exe; then explorer.exe "$1" >/dev/null 2>&1 &
  else echo "  Open this link: $1"; fi
}

load_db() {
  T_CAT=(); T_NAME=(); T_BIN=(); T_APT=(); T_BREW=(); T_ALT=(); T_URL=(); T_LVL=(); T_DESC=()
  local c n b a br al u l d
  while IFS='|' read -r c n b a br al u l d; do
    [ -z "$c" ] && continue
    T_CAT+=("$c"); T_NAME+=("$n"); T_BIN+=("$b"); T_APT+=("$a"); T_BREW+=("$br")
    T_ALT+=("$al"); T_URL+=("$u"); T_LVL+=("$l"); T_DESC+=("$d")
  done < <(tools_db)
  TOTAL=${#T_NAME[@]}
  CATS=()
  local line
  while IFS= read -r line; do CATS+=("$line"); done < <(tools_db | awk -F'|' '!s[$1]++ {print $1}')
}

cat_indices() { local i; for ((i=0; i<TOTAL; i++)); do [ "${T_CAT[$i]}" = "$1" ] && echo "$i"; done; }

# returns 0 = installed, 1 = missing, 2 = web resource
check_installed() {
  local spec="$1" b
  [ "$spec" = "web" ] && return 2
  local IFS=','
  for b in $spec; do
    case "$b" in
      py:*) python3 -c "import ${b#py:}" >/dev/null 2>&1 && return 0 ;;
      /*)   [ -e "$b" ] && return 0 ;;
      *)    have "$b" && return 0 ;;
    esac
  done
  return 1
}

status_tag() {
  check_installed "$1"
  case $? in
    0) printf '%s' "${G}[ok ]${N}" ;;
    2) printf '%s' "${C}[web]${N}" ;;
    *) printf '%s' "${R}[ no]${N}" ;;
  esac
}

level_tag() {
  case "$1" in
    Beginner)     printf '%s%-12s%s' "$G" "$1" "$N" ;;
    Intermediate) printf '%s%-12s%s' "$Y" "$1" "$N" ;;
    *)            printf '%s%-12s%s' "$R" "$1" "$N" ;;
  esac
}

find_idx() {
  local q i first; q=$(lower "$1")
  for ((i=0; i<TOTAL; i++)); do
    first="${T_BIN[$i]%%,*}"
    if [ "$(lower "${T_NAME[$i]}")" = "$q" ] || [ "$(lower "$first")" = "$q" ]; then echo "$i"; return 0; fi
  done
  return 1
}

install_hint() {
  local i=$1 out=""
  [ "${T_BIN[$i]}" = "web" ] && { echo "online resource - just open the website"; return; }
  [ "${T_APT[$i]}"  != "-" ] && out="apt: ${T_APT[$i]}   "
  [ "${T_BREW[$i]}" != "-" ] && out="${out}brew: ${T_BREW[$i]}   "
  [ "${T_ALT[$i]}"  != "-" ] && out="${out}other: ${T_ALT[$i]}"
  [ -z "$out" ] && out="manual install - see website"
  echo "$out"
}

install_tool() {
  local i=$1 name="${T_NAME[$i]}" a="${T_APT[$i]}" br="${T_BREW[$i]}" al="${T_ALT[$i]}" u="${T_URL[$i]}"
  if [ "${T_BIN[$i]}" = "web" ]; then open_url "$u"; return 0; fi
  if check_installed "${T_BIN[$i]}"; then echo "  $name is already installed."; return 0; fi

  if have apt-get && [ "$a" != "-" ]; then
    if [ "$APT_UPDATED" -eq 0 ]; then priv apt-get update; APT_UPDATED=1; fi
    echo "  >> apt-get install $a"
    priv apt-get install -y "$a" && return 0
  elif have brew && [ "$br" != "-" ]; then
    echo "  >> brew install $br"
    brew install "$br" && return 0
  fi

  if [ "$al" != "-" ]; then
    case "$al" in
      pipx\ *) have pipx || echo "  pipx is required: 'sudo apt install pipx' (or 'brew install pipx'), then 'pipx ensurepath'." ;;
      go\ *)   have go   || echo "  Go is required first: 'sudo apt install golang' (or 'brew install go')." ;;
      cargo\ *) have cargo || echo "  Rust is required first: https://rustup.rs" ;;
      gem\ *)  have gem  || echo "  Ruby is required first: 'sudo apt install ruby'." ;;
    esac
    echo "  >> $al"
    if eval "$al"; then
      echo "  If '$name' is not found, add to PATH: export PATH=\"\$PATH:\$HOME/.local/bin:\$HOME/go/bin:\$HOME/.cargo/bin\""
      return 0
    fi
  fi
  echo "  No automatic install available for $name on this system."
  echo "  Manual install / docs: $u"
  return 1
}

install_missing() {
  local missing=() i
  for i in "$@"; do
    [ "${T_BIN[$i]}" = "web" ] && continue
    check_installed "${T_BIN[$i]}" || missing+=("$i")
  done
  if [ ${#missing[@]} -eq 0 ]; then echo "  Nothing to install - everything here is ready."; return; fi
  echo "  Will try to install ${#missing[@]} tool(s):"
  for i in "${missing[@]}"; do echo "    - ${T_NAME[$i]}"; done
  confirm "Continue?" || return
  local ok=0 fail=0
  for i in "${missing[@]}"; do
    echo; echo "${B}== ${T_NAME[$i]}${N}"
    if install_tool "$i"; then ok=$((ok+1)); else fail=$((fail+1)); fi
  done
  echo; echo "  Done: $ok installed, $fail need manual attention."
}

run_tool() {
  local i=$1 spec="${T_BIN[$i]}" b found=""
  if [ "$spec" = "web" ]; then open_url "${T_URL[$i]}"; return; fi
  local IFS=','
  for b in $spec; do
    case "$b" in py:*|/*) ;; *) if have "$b"; then found="$b"; break; fi ;; esac
  done
  if [ -z "$found" ]; then echo "  Not installed (or nothing to launch). Press [i] to install, [o] for docs."; return; fi
  case " $GUI_TOOLS " in
    *" $found "*) echo "  Launching $found ..."; nohup "$found" >/dev/null 2>&1 & ;;
    *) echo "  Showing: $found --help   (use [m] for the full manual)"; echo
       "$found" --help 2>&1 | ${PAGER:-less} ;;
  esac
}

# ----------------------------------------------------------------------------
# UI
# ----------------------------------------------------------------------------
banner() {
  [ -t 1 ] && clear 2>/dev/null
  printf '%s%s\n' "$C" "$B"
  echo "  ============================================================"
  echo "   CYBERTOOLKIT v$VERSION  -  cybersecurity tools, noob to pro"
  echo "  ============================================================"
  printf '%s\n' "$N"
}

tool_menu() {
  local i=$1 ch
  while true; do
    banner
    printf '  %s%s%s   %s   %s\n\n' "$B" "${T_NAME[$i]}" "$N" "$(status_tag "${T_BIN[$i]}")" "$(level_tag "${T_LVL[$i]}")"
    echo "  Category : ${T_CAT[$i]}"
    echo "  About    : ${T_DESC[$i]}"
    echo "  Website  : ${T_URL[$i]}"
    echo "  Install  : $(install_hint "$i")"
    echo
    echo "  [i] install   [r] run / open   [m] man page   [o] open website   [b] back"
    read -r -p "  > " ch || return
    case "$ch" in
      i|I) install_tool "$i"; pause ;;
      r|R) run_tool "$i"; pause ;;
      m|M) local f="${T_BIN[$i]%%,*}"; if have man && man "$f" 2>/dev/null; then :; else echo "  No man page found."; pause; fi ;;
      o|O) open_url "${T_URL[$i]}"; pause ;;
      b|B|q|Q) return ;;
    esac
  done
}

tool_list_menu() {
  local title="$1"; shift
  local idxs=("$@") ch n i
  while true; do
    banner
    printf '  %s%s%s\n\n' "$B" "$title" "$N"
    n=1
    for i in "${idxs[@]}"; do
      printf '  %s%3d)%s %s %-30s %s %s\n' "$B" "$n" "$N" "$(status_tag "${T_BIN[$i]}")" "${T_NAME[$i]:0:30}" "$(level_tag "${T_LVL[$i]}")" "${T_DESC[$i]:0:58}"
      n=$((n+1))
    done
    echo
    echo "  [number] details   [i] install all missing in this list   [b] back"
    read -r -p "  > " ch || return
    case "$ch" in
      b|B|q|Q) return ;;
      i|I) install_missing "${idxs[@]}"; pause ;;
      ""|*[!0-9]*) ;;
      *) if [ "$ch" -ge 1 ] && [ "$ch" -le "${#idxs[@]}" ]; then tool_menu "${idxs[$((ch-1))]}"; fi ;;
    esac
  done
}

search_menu() {
  local term t hits=() i hay
  read -r -p "  Search (tool, keyword or category): " term || return
  [ -z "$term" ] && return
  t=$(lower "$term")
  for ((i=0; i<TOTAL; i++)); do
    hay=$(lower "${T_NAME[$i]} ${T_CAT[$i]} ${T_DESC[$i]}")
    case "$hay" in *"$t"*) hits+=("$i") ;; esac
  done
  if [ ${#hits[@]} -eq 0 ]; then echo "  No matches for '$term'."; pause
  else tool_list_menu "Search: '$term'  (${#hits[@]} found)" "${hits[@]}"; fi
}

show_path() {
  banner
  cat <<EOF
  ${B}LEARNING PATH${N}   (full details in docs/GUIDE.md)

   ${G}Stage 0${N}  Mindset, ethics, legal basics, build a home lab (Kali VM + targets)
   ${G}Stage 1${N}  Foundations: Linux CLI, networking (TCP/IP, DNS, HTTP, TLS), scripting
            tools: dig curl tcpdump wireshark nmap      labs: OverTheWire Bandit
   ${G}Stage 2${N}  Security fundamentals: crypto, auth, OWASP Top 10, CVE/CVSS, ATT&CK
   ${Y}Stage 3${N}  Offensive basics: recon > scan > enumerate > exploit > report
            tools: nmap burp sqlmap hydra metasploit    labs: TryHackMe, PortSwigger
   ${Y}Stage 4${N}  Defensive: logging, IDS, hardening, incident response, DFIR
            tools: suricata zeek wazuh lynis volatility labs: CyberDefenders, LetsDefend
   ${R}Stage 5${N}  Specialize: network/ISP, AppSec, cloud, malware RE, DFIR, GRC
   ${R}Stage 6${N}  Pro: research, CVEs, bug bounty, advanced certs, mentoring

EOF
  pause
}

system_check() {
  banner
  local i rc ok=0 miss=0 web=0
  for ((i=0; i<TOTAL; i++)); do
    check_installed "${T_BIN[$i]}"; rc=$?
    case $rc in 0) ok=$((ok+1));; 2) web=$((web+1));; *) miss=$((miss+1));; esac
  done
  echo "  ${B}System check${N}"
  echo "  OS            : $(uname -s) $(uname -m)"
  echo "  Package mgrs  : $(for p in apt-get brew pipx go cargo gem; do have $p && printf '%s ' "$p"; done)"
  echo "  Catalog       : $TOTAL entries ($web online resources)"
  echo "  Installed     : $ok"
  echo "  Missing       : $miss"
  echo
  echo "  Tip: use [p] on the main menu to install the beginner starter pack."
  pause
}

starter_pack() {
  local idxs=() n i
  for n in $STARTER_PACK; do i=$(find_idx "$n") && idxs+=("$i"); done
  echo "  Starter pack: $STARTER_PACK"
  install_missing "${idxs[@]}"
}

main_menu() {
  local ch i c idx tot ok rc
  while true; do
    banner
    echo "  ${B}Categories${N}"
    i=1
    for c in "${CATS[@]}"; do
      tot=0; ok=0
      for idx in $(cat_indices "$c"); do
        tot=$((tot+1)); check_installed "${T_BIN[$idx]}"; rc=$?
        [ $rc -ne 1 ] && ok=$((ok+1))
      done
      printf '  %s%3d)%s %-42s %s%2d tools, %2d ready%s\n' "$B" "$i" "$N" "$c" "$D" "$tot" "$ok" "$N"
      i=$((i+1))
    done
    echo
    echo "  ${B}s${N}) search   ${B}a${N}) all tools   ${B}p${N}) install starter pack   ${B}g${N}) learning path"
    echo "  ${B}c${N}) system check   ${B}h${N}) help   ${B}q${N}) quit"
    read -r -p "  > " ch || { echo; return; }
    case "$ch" in
      q|Q) echo "  Stay legal, stay curious."; return ;;
      s|S) search_menu ;;
      a|A) tool_list_menu "All tools ($TOTAL)" $(seq 0 $((TOTAL-1))) ;;
      p|P) starter_pack; pause ;;
      g|G) show_path ;;
      c|C) system_check ;;
      h|H) banner; usage; pause ;;
      ""|*[!0-9]*) ;;
      *) if [ "$ch" -ge 1 ] && [ "$ch" -le "${#CATS[@]}" ]; then
           c="${CATS[$((ch-1))]}"
           tool_list_menu "$c" $(cat_indices "$c")
         fi ;;
    esac
  done
}

# ----------------------------------------------------------------------------
# Non-interactive outputs
# ----------------------------------------------------------------------------
print_list() {
  local mode=$1 i rc st
  printf '%-40s %-34s %-13s %s\n' "CATEGORY" "TOOL" "LEVEL" "STATUS"
  for ((i=0; i<TOTAL; i++)); do
    check_installed "${T_BIN[$i]}"; rc=$?
    case $rc in 0) st=installed;; 2) st=web;; *) st=missing;; esac
    [ "$mode" = installed ] && [ $rc -ne 0 ] && continue
    [ "$mode" = missing ]   && [ $rc -ne 1 ] && continue
    printf '%-40s %-34s %-13s %s\n' "${T_CAT[$i]:0:40}" "${T_NAME[$i]:0:34}" "${T_LVL[$i]}" "$st"
  done
}

print_markdown() {
  local c i
  echo "# Tool Catalog"
  echo
  echo "_$TOTAL entries across ${#CATS[@]} categories. Generated by \`./run.sh --markdown\` - edit the database inside \`run.sh\`, not this file._"
  echo
  for c in "${CATS[@]}"; do
    echo "## $c"; echo
    echo "| Tool | Level | What it does | Link |"
    echo "|------|-------|--------------|------|"
    for i in $(cat_indices "$c"); do
      echo "| ${T_NAME[$i]} | ${T_LVL[$i]} | ${T_DESC[$i]} | [website](${T_URL[$i]}) |"
    done
    echo
  done
}

usage() {
  cat <<EOF
  CyberToolkit $VERSION

  Usage: ./run.sh [option]

    (no option)         interactive menu
    --list              list all tools with install status
    --installed         list only installed tools
    --missing           list tools that are not installed yet
    --install NAME      install one tool (name or command, e.g. --install nmap)
    --starter           install the beginner starter pack
    --markdown          print the catalog as Markdown (used for docs/TOOLS.md)
    -y, --yes           do not ask for confirmation
    -v, --version       print version
    -h, --help          this help

  Use only on systems you own or have written permission to test.
EOF
}

require_ack() {
  [ -f "$ACK_FILE" ] && return 0
  banner
  cat <<EOF
  ${B}Authorized use only${N}

  These tools can disrupt systems and break laws if misused. By continuing you
  confirm that you will only test systems you own or have explicit written
  permission to test, and that you accept full responsibility for your actions.

EOF
  if [ ! -t 0 ]; then echo "  Run ./run.sh once in a terminal to accept this notice."; exit 1; fi
  local a; read -r -p "  Type 'I AGREE' to continue: " a
  [ "$a" = "I AGREE" ] || { echo "  Exiting."; exit 1; }
  mkdir -p "$CONFIG_DIR" && date > "$ACK_FILE"
}

# ----------------------------------------------------------------------------
main() {
  load_db
  local action="menu" arg=""
  while [ $# -gt 0 ]; do
    case "$1" in
      -h|--help)    usage; exit 0 ;;
      -v|--version) echo "CyberToolkit $VERSION"; exit 0 ;;
      -y|--yes)     ASSUME_YES=1 ;;
      --list)       action=list ;;
      --installed)  action=installed ;;
      --missing)    action=missing ;;
      --markdown)   action=markdown ;;
      --starter)    action=starter ;;
      --install)    action=install; shift; arg="${1:-}" ;;
      *) echo "Unknown option: $1"; usage; exit 1 ;;
    esac
    shift
  done

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      echo "  Note: native Windows shell detected. Browsing works, but installs need WSL2 (wsl --install -d kali-linux)." ;;
  esac

  case "$action" in
    list)      print_list all ;;
    installed) print_list installed ;;
    missing)   print_list missing ;;
    markdown)  print_markdown ;;
    starter)   require_ack; starter_pack ;;
    install)
      require_ack
      [ -z "$arg" ] && { echo "Usage: ./run.sh --install NAME"; exit 1; }
      idx=$(find_idx "$arg") || { echo "Unknown tool '$arg'. Try: ./run.sh --list"; exit 1; }
      install_tool "$idx" ;;
    menu)      require_ack; main_menu ;;
  esac
}

main "$@"
