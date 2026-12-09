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

VERSION="2.0.0"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/cybertoolkit"
ACK_FILE="$CONFIG_DIR/accepted"
ASSUME_YES=0
APT_UPDATED=0
GUI_TOOLS="wireshark burpsuite zaproxy ghidra ghidraRun autopsy cutter maltego bloodhound veracrypt keepassxc torbrowser-launcher"
STARTER_PACK="nmap tshark tcpdump whois dig curl nikto gobuster sqlmap john hashcat gpg openssl lynis exiftool ufw"

# ----------------------------------------------------------------------------
# Colors & Styling (256-color cyber palette with 8-color & no-color fallback)
# ----------------------------------------------------------------------------
if [ -t 1 ] && command -v tput >/dev/null 2>&1; then
  COLORS=$(tput colors 2>/dev/null || echo 0)
  if [ "$COLORS" -ge 256 ]; then
    B=$(tput bold); D=$(tput dim); N=$(tput sgr0)
    C=$(tput setaf 51)      # Neon Cyan
    C2=$(tput setaf 39)     # Electric Blue
    G=$(tput setaf 48)      # Matrix Emerald
    Y=$(tput setaf 221)     # Cyber Amber
    R=$(tput setaf 203)     # Coral Crimson
    M=$(tput setaf 141)     # Soft Purple
    W=$(tput setaf 255)     # Crisp White
    GR=$(tput setaf 242)    # Muted Slate
    DARK=$(tput setaf 238)  # Subtle Line Gray
    ZEBRA=$(tput setab 235) # Subtle Alternating Row Tint
  elif [ "$COLORS" -ge 8 ]; then
    B=$(tput bold); D=$(tput dim); N=$(tput sgr0)
    C=$(tput setaf 6); C2=$(tput setaf 4); G=$(tput setaf 2)
    Y=$(tput setaf 3); R=$(tput setaf 1); M=$(tput setaf 5)
    W=$(tput setaf 7); GR=$(tput setaf 7); DARK=$(tput setaf 0); ZEBRA=""
  else
    B=""; D=""; N=""; C=""; C2=""; G=""; Y=""; R=""; M=""; W=""; GR=""; DARK=""; ZEBRA=""
  fi
else
  B=""; D=""; N=""; C=""; C2=""; G=""; Y=""; R=""; M=""; W=""; GR=""; DARK=""; ZEBRA=""
fi

# ----------------------------------------------------------------------------
# TOOL DATABASE
# Format (pipe separated, 9 fields):
#   category | name | command(s) | apt pkg | brew pkg | other install cmd | website | level | description
# ----------------------------------------------------------------------------
tools_db() { cat <<'DB'
Username & Social OSINT|Sherlock|sherlock|sherlock|sherlock|pipx install sherlock-project|https://github.com/sherlock-project/sherlock|Beginner|Find usernames across 400+ social networks
Username & Social OSINT|Maigret|maigret|-|-|pipx install maigret|https://github.com/soxoj/maigret|Beginner|Advanced Sherlock fork covering 3,000+ sites
Username & Social OSINT|Blackbird|blackbird|-|-|pipx install blackbird-osint|https://github.com/p1ngul1n0/blackbird|Intermediate|Fast username search across many platforms
Username & Social OSINT|Social Analyzer|social-analyzer|-|-|pipx install social-analyzer|https://github.com/qeeqbox/social-analyzer|Intermediate|API-based social media profiler
Username & Social OSINT|Snoop|snoop|-|-|pipx install snoop|https://github.com/snooppr/snoop|Intermediate|Username search tool (Russian & global focus)
Username & Social OSINT|UserRecon|userrecon|-|-|git clone https://github.com/wishihab/userrecon.git|https://github.com/wishihab/userrecon|Beginner|Bash-based username finder across social networks
Username & Social OSINT|NExfil|nexfil|-|-|pipx install nexfil|https://github.com/thewhiteh4t/nexfil|Beginner|Find profiles by username across sites
Username & Social OSINT|Socid-extractor|socid-extractor|-|-|pipx install socid-extractor|https://github.com/soxoj/socid-extractor|Intermediate|Extract user IDs and metadata from web pages
Username & Social OSINT|Gitrecon|gitrecon|-|-|pipx install gitrecon|https://github.com/GONZOsint/gitrecon|Intermediate|GitHub OSINT reconnaissance
Username & Social OSINT|GitFive|gitfive|-|-|git clone https://github.com/mxrch/GitFive|https://github.com/mxrch/GitFive|Intermediate|GitHub account OSINT — emails, SSH keys and activity
Username & Social OSINT|OSRFramework|osrf|-|-|pipx install osrframework|https://github.com/i3visio/osrframework|Intermediate|Suite of username, domain and DNS OSINT utilities
Username & Social OSINT|socialscan|socialscan|-|-|pipx install socialscan|https://github.com/iacobtudor/socialscan|Beginner|Check email/username availability across platforms without registering
Username & Social OSINT|Investigo|investigo|-|-|go install github.com/tdh8316/investigo@latest|https://github.com/tdh8316/investigo|Intermediate|Go-based username checker across social sites
Username & Social OSINT|tookie-osint|tookie-osint|-|-|git clone https://github.com/Alfredredbird/tookie-osint|https://github.com/Alfredredbird/tookie-osint|Intermediate|Map usernames to social accounts across many sites
Username & Social OSINT|Marple|marple|-|-|git clone https://github.com/soxoj/marple|https://github.com/soxoj/marple|Intermediate|Username search across search-engine results
Username & Social OSINT|yesitsme|yesitsme|-|-|git clone https://github.com/0x0be/yesitsme|https://github.com/0x0be/yesitsme|Intermediate|Find Instagram accounts by email or phone
Username & Social OSINT|Namechk|web|-|-|-|https://namechk.com|Beginner|Username and domain availability checker
Username & Social OSINT|WhatsMyName|web|-|-|-|https://whatsmyname.app|Beginner|Web-based username enumeration across hundreds of sites
Username & Social OSINT|OSINT Framework|web|-|-|-|https://osintframework.com|Beginner|Interactive visual map of all OSINT tools
Username & Social OSINT|CheckUserNames|web|-|-|-|https://checkusernames.com|Beginner|Check username availability across multiple platforms
Username & Social OSINT|CheckUser|web|-|-|-|https://checkuser.vercel.app|Beginner|Search username across multiple social networks
Username & Social OSINT|KnowEm|web|-|-|-|https://knowem.com|Beginner|Username search across 500+ sites
Username & Social OSINT|Instant Username Search|web|-|-|-|https://instantusername.com|Beginner|Real-time username checker
Username & Social OSINT|Usersearch.org|web|-|-|-|https://usersearch.org|Beginner|Free social network and forum username search
Username & Social OSINT|User-Searcher|web|-|-|-|https://user-searcher.com|Beginner|Search a username across 2,000+ websites
Username & Social OSINT|Lullar|web|-|-|-|https://com.lullar.com|Beginner|Free people search by email, username or name across 175+ sites
Username & Social OSINT|Digital Footprint Check|web|-|-|-|https://digitalfootprintcheck.com|Beginner|Free username check across hundreds of public sites
Username & Social OSINT|Name Checkr|web|-|-|-|https://namecheckr.com|Beginner|Check domain and username across many platforms
Username & Social OSINT|Name Checkup|web|-|-|-|https://namecheckup.com|Beginner|Check username availability across social media
Username & Social OSINT|NameKetchup|web|-|-|-|https://nameketchup.com|Beginner|Check domain and username on popular social media
Username & Social OSINT|Castrick|web|-|-|-|https://castrickclues.com|Beginner|Find social media accounts via email, username or phone
Username & Social OSINT|Predicta Search|web|-|-|-|https://predictasearch.com|Beginner|Search social accounts by email or phone
Username & Social OSINT|Trace|web|-|-|-|https://trace.manus.space|Intermediate|Search usernames, emails and phones across 600+ platforms with risk scoring
Email OSINT|h8mail|h8mail|-|-|pipx install h8mail|https://github.com/khast3x/h8mail|Intermediate|Email OSINT and breach hunting CLI
Email OSINT|Holehe|holehe|-|-|pipx install holehe|https://github.com/megadose/holehe|Beginner|Check if an email is registered on 120+ sites
Email OSINT|theHarvester|theHarvester,theharvester|theharvester|-|-|https://github.com/laramies/theHarvester|Beginner|Collect emails, subdomains and hosts from public sources
Email OSINT|EmailAnalyzer|emailanalyzer|-|-|git clone https://github.com/keraattin/EmailAnalyzer|https://github.com/keraattin/EmailAnalyzer|Intermediate|Analyze suspicious .eml files and headers
Email OSINT|Prowl|prowl|-|-|git clone https://github.com/nettitude/Prowl|https://github.com/nettitude/Prowl|Intermediate|Email and domain reconnaissance
Email OSINT|EmailHeader-Analyzer|emailheader-analyzer|-|-|git clone https://github.com/Giritharram/EmailHeader-Analyzer-CLI-Python|https://github.com/Giritharram/EmailHeader-Analyzer-CLI-Python|Beginner|CLI email header parser and OSINT tool
Email OSINT|MailHeaderDetective|mailheaderdetective|-|-|git clone https://github.com/akajhon/MailHeaderDetective|https://github.com/akajhon/MailHeaderDetective|Beginner|Email header forensics and hop tracing
Email OSINT|WhatMail|whatmail|-|-|git clone https://github.com/z0m31en7/WhatMail|https://github.com/z0m31en7/WhatMail|Beginner|Email header analysis CLI
Email OSINT|mailto_analyzer|mailto-analyzer|-|-|pipx install mailto-analyzer|https://pypi.org/project/mailto-analyzer/|Beginner|Email exposure analysis
Email OSINT|Infoga|infoga|-|-|git clone https://github.com/m4ll0k/Infoga|https://github.com/m4ll0k/Infoga|Intermediate|Email OSINT information gathering
Email OSINT|Mosint|mosint|-|-|go install github.com/alpkeskin/mosint/v3@latest|https://github.com/alpkeskin/mosint|Intermediate|Automated email OSINT: breaches, socials and DNS in one pass
Email OSINT|pwnedOrNot|pwnedornot|-|-|git clone https://github.com/thewhiteh4t/pwnedOrNot|https://github.com/thewhiteh4t/pwnedOrNot|Intermediate|Check email breaches and dump exposed passwords
Email OSINT|Mailcat|mailcat|-|-|pipx install mailcat|https://github.com/sharsil/mailcat|Beginner|Find registered accounts from an email address
Email OSINT|check-if-email-exists|check-if-email-exists|-|-|cargo install check-if-email-exists|https://github.com/reacherhq/check-if-email-exists|Intermediate|Verify email deliverability without sending a message
Email OSINT|Hunter.io|web|-|-|-|https://hunter.io|Beginner|Find and verify professional email address formats for a domain
Email OSINT|Phonebook.cz|web|-|-|-|https://phonebook.cz|Beginner|Search emails, domains and URLs linked to a target domain
Email OSINT|EmailRep|web|-|-|-|https://emailrep.io|Beginner|Check an email address's public reputation and exposure
Email OSINT|Epieos|web|-|-|-|https://epieos.com|Beginner|Reverse lookup info and Google profile data linked to an email
Email OSINT|GetNotify|web|-|-|-|https://getnotify.com|Beginner|Email open tracking and geolocation
Email OSINT|Snov.io|web|-|-|-|https://snov.io|Beginner|Email finder and verifier
Email OSINT|MXToolbox|web|-|-|-|https://mxtoolbox.com|Beginner|Email header analysis, DNS and blacklist checks
Email OSINT|SimpleLogin|web|-|-|-|https://simplelogin.io|Beginner|Email alias service for operational security
Email OSINT|Email-Checker|web|-|-|-|https://email-checker.net|Beginner|Online email address validation tool
Email OSINT|Voila Norbert|web|-|-|-|https://voilanorbert.com|Beginner|Corporate email finder
Email OSINT|EXPERTE Email Finder|web|-|-|-|https://www.experte.com/email-finder|Beginner|Free email permutation generator + SMTP validation
Email OSINT|Apollo.io|web|-|-|-|https://apollo.io|Beginner|B2B phone and email finder (1,200 free credits/yr)
Email OSINT|Clearbit Connect|web|-|-|-|https://connect.clearbit.com|Beginner|Email finder extension with company data
Email OSINT|ContactOut|web|-|-|-|https://contactout.com|Beginner|Find emails and phones for professionals
Email OSINT|RocketReach|web|-|-|-|https://rocketreach.co|Beginner|Find professional emails and phone numbers
Email OSINT|ZeroBounce|web|-|-|-|https://zerobounce.net|Beginner|Email validation and deliverability service
Phone Number OSINT|PhoneInfoga|phoneinfoga|-|-|go install github.com/sundowndev/phoneinfoga/v2@latest|https://github.com/sundowndev/phoneinfoga|Intermediate|Gather carrier, country and line-type info from a phone number
Phone Number OSINT|Ignorant|ignorant|-|-|pipx install ignorant|https://github.com/megadose/ignorant|Intermediate|Check which online services a phone number is registered on
Phone Number OSINT|email2phonenumber|email2phonenumber|-|-|git clone https://github.com/martinvigo/email2phonenumber|https://github.com/martinvigo/email2phonenumber|Intermediate|Deduce a phone number from an email via password-reset hints
Phone Number OSINT|GetContact|web|-|-|-|https://getcontact.com|Beginner|See how a phone number is saved in others' contacts
Phone Number OSINT|NumVerify|web|-|-|-|https://numverify.com|Beginner|Validate phone number format, carrier and line type via API
Phone Number OSINT|Truecaller|web|-|-|-|https://truecaller.com|Beginner|Caller ID and spam lookup
Phone Number OSINT|Sync.me|web|-|-|-|https://sync.me|Beginner|Reverse phone number lookup
Phone Number OSINT|CallerIDTest|web|-|-|-|https://calleridtest.com|Beginner|Reverse phone caller ID lookup
Phone Number OSINT|SpyDialer|web|-|-|-|https://spydialer.com|Beginner|Free US reverse phone lookup
Phone Number OSINT|National Cellular Directory|web|-|-|-|https://nationalcellulardirectory.com|Beginner|US phone owner lookup
Phone Number OSINT|TelPoisk|web|-|-|-|https://telpoisk.com|Beginner|Russian phone directory lookup
Phone Number OSINT|NumLookup|web|-|-|-|https://numlookup.com|Beginner|Free global reverse phone lookup
Phone Number OSINT|Hlr-Lookups|web|-|-|-|https://hlr-lookups.com|Intermediate|HLR live carrier and roaming phone number lookup
Domain, IP & Recon OSINT|whois|whois|whois|whois|-|https://www.iana.org/whois|Beginner|Look up domain and IP registration details
Domain, IP & Recon OSINT|dig|dig|dnsutils|bind|-|https://www.isc.org/bind/|Beginner|Query DNS records (A, MX, TXT, NS) and debug resolution
Domain, IP & Recon OSINT|dnsrecon|dnsrecon|dnsrecon|dnsrecon|-|https://github.com/darkoperator/dnsrecon|Intermediate|DNS enumeration, zone transfer checks and brute force
Domain, IP & Recon OSINT|Amass|amass|amass|amass|go install -v github.com/owasp-amass/amass/v4/...@master|https://github.com/owasp-amass/amass|Intermediate|In-depth attack surface mapping and subdomain discovery
Domain, IP & Recon OSINT|Subfinder|subfinder|subfinder|subfinder|go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest|https://github.com/projectdiscovery/subfinder|Beginner|Fast passive subdomain discovery
Domain, IP & Recon OSINT|Sublist3r|sublist3r|-|-|pipx install sublist3r|https://github.com/aboul3la/Sublist3r|Beginner|Fast passive subdomain enumeration
Domain, IP & Recon OSINT|recon-ng|recon-ng|recon-ng|-|-|https://github.com/lanmaster53/recon-ng|Intermediate|Modular web reconnaissance framework
Domain, IP & Recon OSINT|SpiderFoot|spiderfoot|spiderfoot|-|-|https://github.com/smicallef/spiderfoot|Intermediate|Automated OSINT collection with a web UI
Domain, IP & Recon OSINT|Shodan CLI|shodan|python3-shodan|-|pipx install shodan|https://cli.shodan.io|Intermediate|Search internet-exposed devices from the terminal
Domain, IP & Recon OSINT|Censys CLI|censys|-|-|pipx install censys|https://search.censys.io|Intermediate|Official Python wrapper and CLI for Censys
Domain, IP & Recon OSINT|ZoomEye CLI|zoomeye|-|-|pipx install zoomeye|https://www.zoomeye.hk|Intermediate|Command-line interface for ZoomEye internet asset search
Domain, IP & Recon OSINT|Maltego|maltego|maltego|-|-|https://www.maltego.com|Intermediate|Graph-based link analysis for OSINT investigations (GUI)
Domain, IP & Recon OSINT|dnsx|dnsx|-|-|go install github.com/projectdiscovery/dnsx/cmd/dnsx@latest|https://github.com/projectdiscovery/dnsx|Intermediate|Fast, multipurpose DNS toolkit for bulk resolution
Domain, IP & Recon OSINT|tlsx|tlsx|-|-|go install github.com/projectdiscovery/tlsx/cmd/tlsx@latest|https://github.com/projectdiscovery/tlsx|Intermediate|Collect and analyze TLS certificate data at scale
Domain, IP & Recon OSINT|shuffledns|shuffledns|-|-|go install github.com/projectdiscovery/shuffledns/cmd/shuffledns@latest|https://github.com/projectdiscovery/shuffledns|Intermediate|Wrapper around massdns for subdomain brute-forcing
Domain, IP & Recon OSINT|puredns|puredns|-|-|go install github.com/d3mondev/puredns/v2@latest|https://github.com/d3mondev/puredns|Intermediate|Fast and accurate DNS bruteforcing and resolving
Domain, IP & Recon OSINT|cloud_enum|cloud_enum|-|-|pipx install cloud-enum|https://github.com/initstring/cloud_enum|Intermediate|Enumerate public storage buckets and assets across AWS, Azure and GCP
Domain, IP & Recon OSINT|IPGeoLocation|ipgeolocation|-|-|-|https://github.com/maldevel/IPGeoLocation|Beginner|Gather geolocation and network info for an IP address
Domain, IP & Recon OSINT|crt.sh|web|-|-|-|https://crt.sh|Beginner|Search certificate transparency logs for subdomains
Domain, IP & Recon OSINT|CertKit Certificate Search|web|-|-|-|https://certkit.io|Beginner|Fast search for public SSL/TLS certificate records
Domain, IP & Recon OSINT|SecurityTrails|web|-|-|-|https://securitytrails.com|Intermediate|Historical and current DNS and domain intelligence
Domain, IP & Recon OSINT|DNS History|web|-|-|-|https://dnshistory.org|Beginner|Historical DNS records lookup
Domain, IP & Recon OSINT|Mnemonic Passive DNS|web|-|-|-|https://passivedns.mnemonic.no|Beginner|Free passive-DNS query tool
Domain, IP & Recon OSINT|PassiveTotal (RiskIQ)|web|-|-|-|https://community.riskiq.com|Intermediate|Passive DNS, WHOIS and SSL cert pivots
Domain, IP & Recon OSINT|ViewDNS.info|web|-|-|-|https://viewdns.info|Beginner|DNS, WHOIS, reverse-IP and other domain lookup utilities
Domain, IP & Recon OSINT|DNSDumpster|web|-|-|-|https://dnsdumpster.com|Beginner|Free DNS reconnaissance and network mapping
Domain, IP & Recon OSINT|Robtex|web|-|-|-|https://www.robtex.com|Beginner|DNS lookup and network relationship visualization
Domain, IP & Recon OSINT|WHOIS.com|web|-|-|-|https://www.whois.com|Beginner|Web WHOIS domain lookup
Domain, IP & Recon OSINT|Whoisology|web|-|-|-|https://whoisology.com|Intermediate|Reverse WHOIS — find domains by registrant
Domain, IP & Recon OSINT|Whoxy|web|-|-|-|https://whoxy.com|Intermediate|WHOIS lookup with reverse-WHOIS, history and bulk API
Domain, IP & Recon OSINT|DomainEye Reverse WHOIS|web|-|-|-|https://domaineye.com|Intermediate|Search domains by registrant data
Domain, IP & Recon OSINT|ARIN WHOIS|web|-|-|-|https://whois.arin.net|Beginner|American Registry for Internet Numbers IP allocation database
Domain, IP & Recon OSINT|BGP Toolkit (HE)|web|-|-|-|https://bgp.he.net|Beginner|Look up BGP routes, ASNs and IP allocations
Domain, IP & Recon OSINT|BGP.tools|web|-|-|-|https://bgp.tools|Beginner|Modern BGP toolkit for network reconnaissance
Domain, IP & Recon OSINT|Web-Check|web|-|-|-|https://web-check.xyz|Beginner|All-in-one website analysis: DNS, headers, certificates and more
Domain, IP & Recon OSINT|IPinfo|web|-|-|-|https://ipinfo.io|Beginner|IP address data, ASN and geolocation lookup
Domain, IP & Recon OSINT|DB-IP|web|-|-|-|https://db-ip.com|Beginner|IP geolocation and network information lookup
Domain, IP & Recon OSINT|LeakIX|web|-|-|-|https://leakix.net|Intermediate|Search engine for exposed services and open databases
Domain, IP & Recon OSINT|BinaryEdge|web|-|-|-|https://binaryedge.io|Intermediate|Cyber risk and attack-surface intelligence
Domain, IP & Recon OSINT|ODIN|web|-|-|-|https://search.odin.io|Intermediate|Search hosts, CVEs and exposed buckets
Domain, IP & Recon OSINT|Quake (360.cn)|web|-|-|-|https://quake.360.net|Intermediate|Chinese internet asset search engine
Domain, IP & Recon OSINT|Cloudflare Radar|web|-|-|-|https://radar.cloudflare.com|Beginner|Internet traffic patterns, attacks and technology trends
Domain, IP & Recon OSINT|GrayhatWarfare|web|-|-|-|https://grayhatwarfare.com|Intermediate|Index of open Amazon S3 buckets and exposed cloud files
Scanning & Enumeration|Nmap|nmap|nmap|nmap|-|https://nmap.org|Beginner|Port scanning, service detection and NSE scripts - learn this first
Scanning & Enumeration|Masscan|masscan|masscan|masscan|-|https://github.com/robertdavidgraham/masscan|Intermediate|Very fast TCP port scanner for large address ranges
Scanning & Enumeration|RustScan|rustscan|-|rustscan|cargo install rustscan|https://github.com/RustScan/RustScan|Intermediate|Fast port scanner that hands results to Nmap
Scanning & Enumeration|arp-scan|arp-scan|arp-scan|arp-scan|-|https://github.com/royhills/arp-scan|Beginner|Discover hosts on the local network using ARP
Scanning & Enumeration|netdiscover|netdiscover|netdiscover|-|-|https://github.com/netdiscover-scanner/netdiscover|Beginner|Active and passive ARP host discovery
Scanning & Enumeration|snmpwalk|snmpwalk|snmp|net-snmp|-|https://www.net-snmp.org|Intermediate|Walk SNMP trees on routers and switches
Scanning & Enumeration|enum4linux-ng|enum4linux-ng|enum4linux-ng|-|pipx install enum4linux-ng|https://github.com/cddmp/enum4linux-ng|Intermediate|Enumerate SMB/Windows hosts: shares, users, policies
Scanning & Enumeration|Gobuster|gobuster|gobuster|gobuster|go install github.com/OJ/gobuster/v3@latest|https://github.com/OJ/gobuster|Beginner|Brute-force directories, DNS subdomains and virtual hosts
Scanning & Enumeration|ffuf|ffuf|ffuf|ffuf|go install github.com/ffuf/ffuf/v2@latest|https://github.com/ffuf/ffuf|Intermediate|Fast web fuzzer for paths, parameters and headers
Scanning & Enumeration|WhatWeb|whatweb|whatweb|-|-|https://github.com/urbanadventurer/WhatWeb|Beginner|Fingerprint web technologies, CMS and server versions
Bug Bounty Recon Automation|assetfinder|assetfinder|-|-|go install github.com/tomnomnom/assetfinder@latest|https://github.com/tomnomnom/assetfinder|Beginner|Find domains and subdomains related to a given domain
Bug Bounty Recon Automation|Findomain|findomain|-|-|-|https://github.com/Findomain/Findomain|Intermediate|Cross-platform subdomain enumerator with monitoring
Bug Bounty Recon Automation|massdns|massdns|-|-|-|https://github.com/blechschmidt/massdns|Advanced|High-performance DNS resolver for bulk lookups
Bug Bounty Recon Automation|altdns|altdns|-|-|pipx install py-altdns|https://github.com/infosec-au/altdns|Intermediate|Generate subdomain permutations for discovery
Bug Bounty Recon Automation|gau (getallurls)|gau|-|-|go install github.com/lc/gau/v2/cmd/gau@latest|https://github.com/lc/gau|Beginner|Fetch known URLs from OTX, Wayback and Common Crawl
Bug Bounty Recon Automation|waybackurls|waybackurls|-|-|go install github.com/tomnomnom/waybackurls@latest|https://github.com/tomnomnom/waybackurls|Beginner|Fetch all URLs the Wayback Machine has archived for a domain
Bug Bounty Recon Automation|httprobe|httprobe|-|-|go install github.com/tomnomnom/httprobe@latest|https://github.com/tomnomnom/httprobe|Beginner|Probe a list of domains for working HTTP/HTTPS
Bug Bounty Recon Automation|hakrawler|hakrawler|-|-|go install github.com/hakluke/hakrawler@latest|https://github.com/hakluke/hakrawler|Intermediate|Fast web crawler for endpoint and asset discovery
Bug Bounty Recon Automation|GoSpider|gospider|-|-|go install github.com/jaeles-project/gospider@latest|https://github.com/jaeles-project/gospider|Intermediate|Fast Go-based web spider
Bug Bounty Recon Automation|gowitness|gowitness|-|-|go install github.com/sensepost/gowitness@latest|https://github.com/sensepost/gowitness|Intermediate|Web screenshot utility for large target lists
Bug Bounty Recon Automation|Aquatone|aquatone|-|-|go install github.com/michenriksen/aquatone@latest|https://github.com/michenriksen/aquatone|Intermediate|Visual inspection of websites across many hosts
Bug Bounty Recon Automation|EyeWitness|eyewitness|-|-|git clone https://github.com/RedSiege/EyeWitness|https://github.com/RedSiege/EyeWitness|Intermediate|Take screenshots of websites and gather server header info
Bug Bounty Recon Automation|dirsearch|dirsearch|-|-|pipx install dirsearch|https://github.com/maurosoria/dirsearch|Beginner|Advanced wordlist-based web path scanner
Bug Bounty Recon Automation|Knockpy|knockpy|-|-|pipx install knock-subdomains|https://github.com/guelfoweb/knock|Beginner|Subdomain enumeration with virtual-host discovery
Bug Bounty Recon Automation|JSFinder|jsfinder|-|-|git clone https://github.com/Threezh1/JSFinder|https://github.com/Threezh1/JSFinder|Intermediate|Find endpoints and URLs referenced in JavaScript files
Bug Bounty Recon Automation|uncover|uncover|-|-|go install github.com/projectdiscovery/uncover/cmd/uncover@latest|https://github.com/projectdiscovery/uncover|Intermediate|Quickly find exposed hosts via Shodan, Censys and Fofa
Bug Bounty Recon Automation|smap|smap|-|-|go install github.com/s0md3v/smap/cmd/smap@latest|https://github.com/s0md3v/smap|Intermediate|Drop-in Nmap replacement powered by Shodan data
Bug Bounty Recon Automation|Naabu|naabu|-|-|go install github.com/projectdiscovery/naabu/v2/cmd/naabu@latest|https://github.com/projectdiscovery/naabu|Intermediate|Fast port scanner from the ProjectDiscovery toolchain
Bug Bounty Recon Automation|AutoRecon|autorecon|-|-|pipx install git+https://github.com/Tib3rius/AutoRecon|https://github.com/Tib3rius/AutoRecon|Intermediate|Multi-threaded network reconnaissance and enumeration framework
Bug Bounty Recon Automation|reconFTW|reconftw|-|-|git clone https://github.com/six2dez/reconftw|https://github.com/six2dez/reconftw|Advanced|Full-pipeline domain recon: subdomains, ports and vulnerability scans
Bug Bounty Recon Automation|Axiom|axiom|-|-|git clone https://github.com/pry0cc/axiom|https://github.com/pry0cc/axiom|Advanced|Dynamic cloud infrastructure framework for parallel recon
Bug Bounty Recon Automation|git-hound|git-hound|-|-|go install github.com/tillson/git-hound@latest|https://github.com/tillson/git-hound|Intermediate|Find sensitive data exposed via GitHub code search
Bug Bounty Recon Automation|github_monitor|github_monitor|-|-|git clone https://github.com/misiektoja/github_monitor.git|https://github.com/misiektoja/github_monitor|Intermediate|Real-time tracking of GitHub user activity and repo changes
Bug Bounty Recon Automation|URLCrazy|urlcrazy|-|-|git clone https://github.com/urbanadventurer/urlcrazy|https://github.com/urbanadventurer/urlcrazy|Beginner|Generate and check domain typosquats
Bug Bounty Recon Automation|linkedin2username|linkedin2username|-|-|git clone https://github.com/initstring/linkedin2username|https://github.com/initstring/linkedin2username|Intermediate|Generate likely usernames from a target company's LinkedIn employee list
Bug Bounty Recon Automation|LinkedInDumper|linkedindumper|-|-|git clone https://github.com/l4rm4nd/LinkedInDumper.git|https://github.com/l4rm4nd/LinkedInDumper|Intermediate|Scrape company employees from LinkedIn API
Bug Bounty Recon Automation|CrossLinked|crosslinked|-|-|pipx install crosslinked|https://github.com/m8sec/CrossLinked|Intermediate|Enumerate employee names from LinkedIn for authorized AD testing
Bug Bounty Recon Automation|the-endorser|the-endorser|-|-|git clone https://github.com/eth0izzle/the-endorser.git|https://github.com/eth0izzle/the-endorser|Intermediate|Map LinkedIn endorsements to draw out person relationships
Bug Bounty Recon Automation|anew|anew|-|-|go install github.com/tomnomnom/anew@latest|https://github.com/tomnomnom/anew|Beginner|Append new lines from stdin to a file, skipping duplicates
Bug Bounty Recon Automation|gf|gf|-|-|go install github.com/tomnomnom/gf@latest|https://github.com/tomnomnom/gf|Beginner|Grep wrapper with saved patterns for bug-bounty triage
Bug Bounty Recon Automation|gron|gron|gron|gron|-|https://github.com/tomnomnom/gron|Beginner|Flatten JSON into greppable lines and back
Bug Bounty Recon Automation|meg|meg|-|-|go install github.com/tomnomnom/meg@latest|https://github.com/tomnomnom/meg|Beginner|Fetch many paths for many hosts without flooding targets
Bug Bounty Recon Automation|jq|jq|jq|jq|-|https://jqlang.github.io/jq/|Beginner|Command-line JSON processor for parsing API and tool output
Bug Bounty Recon Automation|ripgrep|rg|ripgrep|ripgrep|-|https://github.com/BurntSushi/ripgrep|Beginner|Extremely fast recursive text search
Bug Bounty Recon Automation|Interlace|interlace|-|-|git clone https://github.com/codingo/Interlace|https://github.com/codingo/Interlace|Intermediate|Run single-threaded CLI tools as parallel jobs
Geolocation & Maps OSINT|Google Earth Pro|web|-|-|-|https://earth.google.com|Beginner|Advanced satellite and 3D imagery viewer
Geolocation & Maps OSINT|Overpass Turbo|web|-|-|-|https://overpass-turbo.eu|Intermediate|Query OpenStreetMap data directly for mapping and investigation
Geolocation & Maps OSINT|OpenStreetMap|web|-|-|-|https://www.openstreetmap.org|Beginner|Free collaborative world map
Geolocation & Maps OSINT|Sentinel Hub|web|-|-|-|https://www.sentinel-hub.com|Intermediate|Access free Sentinel satellite imagery
Geolocation & Maps OSINT|NASA FIRMS|web|-|-|-|https://firms.modaps.eosdis.nasa.gov|Beginner|Near real-time satellite fire and thermal hotspot data
Geolocation & Maps OSINT|Maxar|web|-|-|-|https://www.maxar.com|Advanced|Commercial high-resolution satellite imagery
Geolocation & Maps OSINT|F4map|web|-|-|-|https://demo.f4map.com|Beginner|3D interactive world map
Geolocation & Maps OSINT|Mapillary|web|-|-|-|https://www.mapillary.com|Beginner|Crowdsourced street-level imagery
Geolocation & Maps OSINT|Zoom Earth|web|-|-|-|https://zoom.earth|Beginner|Real-time satellite imagery and weather tracking
Geolocation & Maps OSINT|KartaView|web|-|-|-|https://kartaview.org|Beginner|Crowdsourced street-level imagery (OpenStreetCam)
Geolocation & Maps OSINT|ShadowMap|web|-|-|-|https://shadowmap.org|Intermediate|Simulate shadows at a location and time to help verify photos
Geolocation & Maps OSINT|SunCalc|web|-|-|-|https://www.suncalc.org|Beginner|Estimate location and time of day from sun/shadow angle in a photo
Geolocation & Maps OSINT|Wikimapia|web|-|-|-|https://wikimapia.org|Beginner|User-annotated satellite map, useful for place identification
Geolocation & Maps OSINT|what3words|web|-|-|-|https://what3words.com|Beginner|Convert coordinates to and from 3-word addresses
Geolocation & Maps OSINT|GeoGuessr|web|-|-|-|https://www.geoguessr.com|Beginner|Geolocation training game
Geolocation & Maps OSINT|GeoHints|web|-|-|-|https://geohints.com|Beginner|Reference guide for geolocating images from satellite/street-view clues
Geolocation & Maps OSINT|Geocreepy|web|-|-|-|https://geocreepy.com|Intermediate|Pull geotagged posts across social networks
Geolocation & Maps OSINT|Flightradar24|web|-|-|-|https://www.flightradar24.com|Beginner|Live flight tracking
Geolocation & Maps OSINT|MarineTraffic|web|-|-|-|https://www.marinetraffic.com|Beginner|Live ship and vessel tracking
Geolocation & Maps OSINT|OpenRailwayMap|web|-|-|-|https://openrailwaymap.org|Beginner|Worldwide rail network map — rolling stock, infrastructure and signals
Geolocation & Maps OSINT|Transit Visualisation Client|web|-|-|-|https://tracker.geops.ch|Beginner|Real-time public transport across 700+ cities
Geolocation & Maps OSINT|Public Transport Maps|web|-|-|-|https://cipher387.github.io|Beginner|20+ online public transport maps by country
Geolocation & Maps OSINT|Mylnikov Geolocation|web|-|-|-|https://api.mylnikov.org|Advanced|Look up approximate coordinates for a Wi-Fi access point's BSSID
Geolocation & Maps OSINT|Crime Brasil|web|-|-|-|https://crimebrasil.com.br|Beginner|Brazil crime & accidents open data by neighborhood
Image & Video OSINT|ExifTool|exiftool|libimage-exiftool-perl|exiftool|-|https://exiftool.org|Beginner|Read and strip metadata from images, PDFs and documents
Image & Video OSINT|yt-dlp|yt-dlp|yt-dlp|yt-dlp|-|https://github.com/yt-dlp/yt-dlp|Beginner|Download video and audio from 1,000+ sites for offline analysis
Image & Video OSINT|FOCA|foca|-|-|git clone https://github.com/ElevenPaths/FOCA|https://github.com/ElevenPaths/FOCA|Intermediate|Extract metadata from documents found on a target's website
Image & Video OSINT|Depix|depix|-|-|git clone https://github.com/beurtschipper/Depix|https://github.com/beurtschipper/Depix|Advanced|Recover text hidden behind pixelation in screenshots
Image & Video OSINT|Sherloq|sherloq|-|-|git clone https://github.com/GuidoBartoli/sherloq|https://github.com/GuidoBartoli/sherloq|Intermediate|Open-source digital image forensics toolset
Image & Video OSINT|TinEye|web|-|-|-|https://tineye.com|Beginner|Reverse image search to find where a photo appears online
Image & Video OSINT|Google Reverse Image|web|-|-|-|https://images.google.com|Beginner|Reverse image search
Image & Video OSINT|Yandex Images|web|-|-|-|https://yandex.com/images|Beginner|Reverse image search, strongest for faces and locations
Image & Video OSINT|Open-Source Intelligence (Reverse Image)|web|-|-|-|https://oosint.com|Beginner|Yandex/Bing/TinEye combined reverse-image search
Image & Video OSINT|Flickr|web|-|-|-|https://www.flickr.com|Beginner|Photo-sharing with geosearch and camera EXIF intact
Image & Video OSINT|Imgur|web|-|-|-|https://imgur.com|Beginner|Image hosting — meme tracing and reverse search
Image & Video OSINT|Pinterest|web|-|-|-|https://pinterest.com|Beginner|Visual search engine — alternate reverse-image source
Image & Video OSINT|InVID-WeVerify|web|-|-|-|https://www.invid-project.eu|Intermediate|Video and image verification toolkit for OSINT
Image & Video OSINT|FotoForensics|web|-|-|-|https://fotoforensics.com|Beginner|Error-level-analysis image forensics to spot edits
Image & Video OSINT|Forensically|web|-|-|-|https://29a.ch/photo-forensics/|Beginner|Online image forensics suite: clone detection, noise and level analysis
Image & Video OSINT|Ghiro|web|-|-|-|https://www.getghiro.org|Intermediate|Automated digital image forensics platform
Image & Video OSINT|Get-Metadata.com|web|-|-|-|https://get-metadata.com|Beginner|Online EXIF extractor for images, DOCX and PDFs
Image & Video OSINT|Metadata2Go|web|-|-|-|https://metadata2go.com|Beginner|Free online metadata extractor for any file
Image & Video OSINT|Fake Image Detector|web|-|-|-|https://fakeimagedetector.com|Beginner|AI-based fake image detection
Image & Video OSINT|AI or Not|web|-|-|-|https://www.aiornot.com|Beginner|Check whether an image is likely AI-generated
Image & Video OSINT|Hive Moderation|web|-|-|-|https://hivemoderation.com|Intermediate|AI-generated and manipulated content detection
Image & Video OSINT|Illuminarty|web|-|-|-|https://illuminarty.ai|Beginner|AI image generation detection
Image & Video OSINT|Aletheia (image forensics)|web|-|-|-|https://aletheia.ai|Intermediate|Detect manipulated and AI-generated images
Facial Recognition & People Search|face_recognition|face_recognition|-|-|pipx install face_recognition|https://github.com/ageitgey/face_recognition|Intermediate|Python facial recognition library
Facial Recognition & People Search|DeepFace|deepface|-|-|pipx install deepface|https://github.com/serengil/deepface|Intermediate|AI face recognition and attribute analysis (age, gender, emotion)
Facial Recognition & People Search|FaceSeek|web|-|-|-|https://faceseek.online|Beginner|AI-powered reverse face search
Facial Recognition & People Search|FaceCheck.ID|web|-|-|-|https://facecheck.id|Beginner|Face recognition search engine
Facial Recognition & People Search|PimEyes|web|-|-|-|https://pimeyes.com|Intermediate|Reverse face search engine from photos
Facial Recognition & People Search|Search4faces|web|-|-|-|https://search4faces.com|Beginner|Face search across VK and OK social networks
Facial Recognition & People Search|ThatsThem|web|-|-|-|https://thatsthem.com|Beginner|Free people search (name, address, phone, email)
Facial Recognition & People Search|Pipl|web|-|-|-|https://pipl.com|Intermediate|Deep people search and identity resolution engine
Facial Recognition & People Search|BeenVerified|web|-|-|-|https://beenverified.com|Beginner|People search and background check
Facial Recognition & People Search|BackgroundChecks.com|web|-|-|-|https://backgroundchecks.com|Beginner|Background check aggregator
Facial Recognition & People Search|Spokeo|web|-|-|-|https://spokeo.com|Beginner|People search aggregator
Facial Recognition & People Search|FastPeopleSearch|web|-|-|-|https://fastpeoplesearch.com|Beginner|Free US people finder
Facial Recognition & People Search|WebMii|web|-|-|-|https://webmii.com|Beginner|People search engine and web visibility score
Facial Recognition & People Search|OSINT Industries|web|-|-|-|https://osint.industries|Intermediate|People search and linked social media lookup
Facial Recognition & People Search|IDCrawl|web|-|-|-|https://idcrawl.com|Beginner|Free people search engine
Facial Recognition & People Search|Clustrmaps|web|-|-|-|https://clustrmaps.com|Beginner|Find people, addresses and public property info
Facial Recognition & People Search|FamilyTreeNow|web|-|-|-|https://familytreenow.com|Beginner|Free genealogy search — addresses, phones and emails
Facial Recognition & People Search|FullContact|web|-|-|-|https://fullcontact.com|Intermediate|Identity-resolution API and person enrichment
Social Media Monitoring|Instaloader|instaloader|-|-|pipx install instaloader|https://github.com/instaloader/instaloader|Beginner|Download and archive public Instagram posts, stories and profile data
Social Media Monitoring|insta-dl|insta-dl|-|-|pipx install instagram-dl|https://pypi.org/project/instagram-dl/|Intermediate|Async Instagram downloader for posts, reels, stories and comments
Social Media Monitoring|insto|insto|-|-|pipx install insto|https://pypi.org/project/insto/|Intermediate|Interactive Instagram OSINT CLI with snapshots, diffs and Maltego exports
Social Media Monitoring|Osintgram|osintgram|-|-|git clone https://github.com/Datalux/Osintgram|https://github.com/Datalux/Osintgram|Intermediate|Analyze a public Instagram account's followers, posts and hashtags
Social Media Monitoring|instagram_monitor|instagram_monitor|-|-|git clone https://github.com/misiektoja/instagram_monitor.git|https://github.com/misiektoja/instagram_monitor|Intermediate|Real-time tracking of Instagram users with email alerts and CSV logs
Social Media Monitoring|Toutatis|toutatis|-|-|pipx install toutatis|https://github.com/megadose/toutatis|Intermediate|Extract Instagram account info from username/ID
Social Media Monitoring|snscrape|snscrape|-|-|pipx install snscrape|https://github.com/JustAnotherArchivist/snscrape|Beginner|Scrape public posts from Twitter/X, Reddit and other social platforms
Social Media Monitoring|Twint|twint|-|-|pipx install twint|https://github.com/twintproject/twint|Intermediate|Twitter/X OSINT scraper (legacy)
Social Media Monitoring|Twayback|twayback|-|-|pipx install twayback|https://github.com/humandecimal/twayback|Intermediate|Find deleted tweets via Wayback Machine
Social Media Monitoring|TikTok Scraper|tiktok-scraper|-|-|npm install -g tiktok-scraper|https://github.com/drawrowfly/tiktok-scraper|Intermediate|Extract public TikTok video and profile data
Social Media Monitoring|Arctic Shift|arctic_shift|-|-|git clone https://github.com/ArthurHeitmann/arctic_shift.git|https://github.com/ArthurHeitmann/arctic_shift|Intermediate|Access large dumps of Reddit data via API/web
Social Media Monitoring|SocialBlade|web|-|-|-|https://socialblade.com|Beginner|Public analytics and growth history for YouTube, Twitch and social accounts
Social Media Monitoring|Social Searcher|web|-|-|-|https://www.social-searcher.com|Beginner|Free real-time search across public social media mentions
Social Media Monitoring|Social Mention|web|-|-|-|http://socialmention.com|Beginner|Social media search and sentiment aggregator
Social Media Monitoring|Google Alerts|web|-|-|-|https://www.google.com/alerts|Beginner|Free email alerts when new content matches a search term
Social Media Monitoring|Who Posted What|web|-|-|-|https://whopostedwhat.com|Beginner|Search public Facebook posts by keyword and date range
Social Media Monitoring|Mention|web|-|-|-|https://mention.com|Intermediate|Brand and social media monitoring platform
Social Media Monitoring|Talkwalker|web|-|-|-|https://www.talkwalker.com|Advanced|Social listening and analytics platform
Social Media Monitoring|Brandwatch|web|-|-|-|https://www.brandwatch.com|Advanced|Enterprise social listening and analytics
Social Media Monitoring|Hootsuite|web|-|-|-|https://www.hootsuite.com|Beginner|Social media management and monitoring dashboard
Social Media Monitoring|Foller.me|web|-|-|-|https://foller.me|Beginner|Public Twitter/X profile analytics: bio, languages, hashtags
Social Media Monitoring|Twiteur|web|-|-|-|https://twiteur.com|Beginner|Twitter/X advanced search wrapper — geo, date, sentiment
Social Media Monitoring|TweetBinder|web|-|-|-|https://www.tweetbinder.com|Intermediate|Analytics dashboards for public Twitter/X hashtags and accounts
Social Media Monitoring|Trends24|web|-|-|-|https://trends24.in|Beginner|Historical Twitter/X trending topics by country
Social Media Monitoring|ExportData|web|-|-|-|https://exportdata.io|Beginner|Export historical tweet, follower and trend data
Social Media Monitoring|SubredditStats|web|-|-|-|https://subredditstats.com|Beginner|Growth, activity and overlap stats for public subreddits
Social Media Monitoring|RedditMetis|web|-|-|-|https://redditmetis.com|Beginner|Summarize a Reddit account's public post and comment history
Social Media Monitoring|Reddit Investigator|web|-|-|-|https://reddit-user-analyser.netlify.app|Beginner|Reddit user activity and post analysis
Social Media Monitoring|PullPush|web|-|-|-|https://pullpush.io|Beginner|Index/retrieval service for Reddit (including deleted content)
Social Media Monitoring|RedditSearch.io|web|-|-|-|https://redditsearch.io|Beginner|Search archived Reddit content
Social Media Monitoring|U-Find|web|-|-|-|https://u-find.com|Beginner|Aggregate a Reddit user's public comments and submissions
Social Media Monitoring|Discord Lookup|web|-|-|-|https://discordlookup.com|Beginner|Look up basic public info for a Discord user or server ID
Social Media Monitoring|DiscordHistory (Disboard)|web|-|-|-|https://disboard.org|Beginner|Search public Discord servers
Social Media Monitoring|TikTok Finder Country|web|-|-|-|https://tiktokfindercountry.xyz|Beginner|Free OSINT lookup for TikTok account country/language
Social Media Monitoring|Twitch Search|web|-|-|-|https://twitch.tv|Beginner|Search live streams by category, language and viewer count
Telegram OSINT|Telepathy|telepathy|-|-|pipx install telepathy|https://github.com/jordanwildon/Telepathy|Intermediate|Telegram OSINT analysis and archiving tool
Telegram OSINT|Telethon|py:telethon|-|-|pipx install telethon|https://github.com/LonamiWebs/Telethon|Intermediate|Python Telegram API library for custom OSINT scripts
Telegram OSINT|TeleGram-OSINTer|telegram-osinter|-|-|git clone https://github.com/Alb-310/TeleGram-OSINTer|https://github.com/Alb-310/TeleGram-OSINTer|Intermediate|Telegram profile investigation framework
Telegram OSINT|Telerecon|telerecon|-|-|git clone https://github.com/sockysec/Telerecon.git|https://github.com/sockysec/Telerecon|Intermediate|Reconnaissance framework for investigating Telegram
Telegram OSINT|TOsint|tosint|-|-|git clone https://github.com/drego85/tosint.git|https://github.com/drego85/tosint|Intermediate|Extract info from Telegram bots and channels
Telegram OSINT|Telegram Nearby Map|telegram-nearby-map|-|-|git clone https://github.com/tejado/telegram-nearby-map.git|https://github.com/tejado/telegram-nearby-map|Advanced|Find positions of nearby Telegram users via OSM
Telegram OSINT|Telemetr|web|-|-|-|https://telemetr.io|Intermediate|Public analytics for Telegram channels and groups
Telegram OSINT|TGStat|web|-|-|-|https://tgstat.com|Intermediate|Telegram channel analytics: post stats and audience overlap
Telegram OSINT|Teleteg|web|-|-|-|https://teleteg.com|Beginner|Telegram search engine
Telegram OSINT|Telegram Search (lyzem.com)|web|-|-|-|https://lyzem.com|Beginner|Search public Telegram messages and channels
Telegram OSINT|Telegago|web|-|-|-|https://cse.google.com|Beginner|Google CSE for finding public/private Telegram channels
Data Breach & Leak Search|Have I Been Pwned|web|-|-|-|https://haveibeenpwned.com|Beginner|Check whether an email or phone appeared in known breaches
Data Breach & Leak Search|DeHashed|web|-|-|-|https://dehashed.com|Intermediate|Paid breach search engine with deep credential lookup
Data Breach & Leak Search|LeakCheck|web|-|-|-|https://leakcheck.net|Beginner|Email, username and phone breach search
Data Breach & Leak Search|Intelligence X|web|-|-|-|https://intelx.io|Intermediate|Search breaches, darknet, paste sites and leaks
Data Breach & Leak Search|BreachDirectory|web|-|-|-|https://breachdirectory.org|Beginner|Free data breach search
Data Breach & Leak Search|LeakPeek|web|-|-|-|https://leakpeek.com|Beginner|Search leaked databases
Data Breach & Leak Search|Snusbase|web|-|-|-|https://snusbase.com|Intermediate|Breach data search engine and API
Data Breach & Leak Search|CheckLeaked|web|-|-|-|https://checkleaked.cc|Beginner|Leak search engine (15B+ accounts)
Data Breach & Leak Search|DataBreach.com|web|-|-|-|https://databreach.com|Beginner|Data breach lookup
Data Breach & Leak Search|Hudson Rock Cavalier|web|-|-|-|https://hudsonrock.com|Intermediate|Infostealer intelligence and compromise check
Data Breach & Leak Search|XposedOrNot|web|-|-|-|https://xposedornot.com|Beginner|Free breach exposure check
Data Breach & Leak Search|ScatteredSecrets|web|-|-|-|https://scatteredsecrets.com|Beginner|Breach notification service
Data Breach & Leak Search|The OSINT Rack|web|-|-|-|https://osintrack.com|Beginner|Ransomware and data leak monitoring
Data Breach & Leak Search|OsintCat|web|-|-|-|https://osintcat.net|Beginner|Email, username and phone breach lookup
Data Breach & Leak Search|Constella Intelligence|web|-|-|-|https://constellaintelligence.com|Advanced|Identity threat intel from breaches and dark web
Data Breach & Leak Search|CredenShow|web|-|-|-|https://credenshow.com|Beginner|Identify compromised credentials
Data Breach & Leak Search|haveibeenzuckered|web|-|-|-|https://haveibeenzuckered.com|Beginner|Check if a phone number is in the 533M Facebook breach
Data Breach & Leak Search|HIB Ransomed|web|-|-|-|https://haveibeenransom.com|Beginner|Check if data has been leaked by ransomware groups
Data Breach & Leak Search|IKnowYour.Dad|web|-|-|-|https://iknowyour.dad|Beginner|Data breach search engine
Data Breach & Leak Search|Revealer.cc|web|-|-|-|https://revealer.cc|Beginner|Account-checker and breach lookup
Data Breach & Leak Search|StealSeek|web|-|-|-|https://stealseek.io|Beginner|Search engine for finding and analyzing data breaches
Data Breach & Leak Search|Venacus|web|-|-|-|https://venacus.com|Beginner|Search for data breaches and get compromise alerts
Data Breach & Leak Search|Vigilante.pw|web|-|-|-|https://vigilante.pw|Beginner|Index of dumped databases (educational)
Data Breach & Leak Search|BreachForums Status|web|-|-|-|https://breachforums.cx|Beginner|Status tracking for rotating BreachForums mirrors
Transparency & Leak Archives|WikiLeaks|web|-|-|-|https://wikileaks.org|Beginner|Archive of leaked government and corporate documents
Transparency & Leak Archives|DDoSecrets|web|-|-|-|https://ddosecrets.com|Intermediate|Nonprofit library of leaked datasets for journalists and researchers
Transparency & Leak Archives|Cryptome|web|-|-|-|https://cryptome.org|Intermediate|Long-running archive of leaked and restricted documents since 1996
Transparency & Leak Archives|The Intercept|web|-|-|-|https://theintercept.com|Beginner|Investigative journalism and leaked document reporting
Transparency & Leak Archives|SecureDrop|web|-|-|-|https://securedrop.org|Beginner|Open-source whistleblower submission system used by newsrooms
Transparency & Leak Archives|DocumentCloud|web|-|-|-|https://www.documentcloud.org|Beginner|Upload, annotate and publish primary-source documents
Transparency & Leak Archives|Wayback Machine|web|-|-|-|https://web.archive.org|Beginner|The Internet Archive's web page history
Transparency & Leak Archives|Archive.today|web|-|-|-|https://archive.ph|Beginner|On-demand page archiving, even when robots.txt blocks Wayback
Transparency & Leak Archives|Memento Time Travel|web|-|-|-|https://timetravel.mementoweb.org|Beginner|Search across multiple web archives at once
Transparency & Leak Archives|CachedView|web|-|-|-|https://cachedview.com|Beginner|View Google/Bing/Yandex cached versions of any page
Transparency & Leak Archives|FBI Vault|web|-|-|-|https://vault.fbi.gov|Beginner|FBI's electronic reading room of declassified records
Transparency & Leak Archives|CIA Reading Room|web|-|-|-|https://www.cia.gov/readingroom/|Beginner|Declassified CIA documents
Transparency & Leak Archives|NSA Declassified|web|-|-|-|https://www.nsa.gov|Beginner|NSA declassified historical records
Transparency & Leak Archives|PACER|web|-|-|-|https://pacer.uscourts.gov|Beginner|US federal court electronic records
Transparency & Leak Archives|Epstein Exposed|web|-|-|-|https://epsteinexposed.com|Beginner|Searchable database of 2M+ DOJ case docs and network graphs
Transparency & Leak Archives|Scribd|web|-|-|-|https://scribd.com|Beginner|Search public documents, presentations and leaked files
Transparency & Leak Archives|SlideShare|web|-|-|-|https://slideshare.net|Beginner|Search public PowerPoint/PDF presentations
Transparency & Leak Archives|Yumpu|web|-|-|-|https://yumpu.com|Beginner|Document publishing archive
Dark Web & Onion Intelligence|Tor|tor|tor|tor|-|https://www.torproject.org|Beginner|Anonymity network client and Tor Browser
Dark Web & Onion Intelligence|I2P|i2p|-|-|-|https://geti2p.net|Advanced|Anonymous peer-to-peer overlay network
Dark Web & Onion Intelligence|OnionScan|onionscan|-|-|go install github.com/s-rah/onionscan@latest|https://github.com/s-rah/onionscan|Advanced|Scan and analyze .onion hidden services for operational leaks
Dark Web & Onion Intelligence|OSINT-SPY|osint-spy|-|-|git clone https://github.com/SharadKumar97/OSINT-SPY|https://github.com/SharadKumar97/OSINT-SPY|Intermediate|OSINT tool with Tor support
Dark Web & Onion Intelligence|Ahmia|web|-|-|-|https://ahmia.fi|Beginner|Clearnet search engine indexing .onion sites
Dark Web & Onion Intelligence|DarkSearch|web|-|-|-|https://darksearch.io|Beginner|Dark web search engine and API (clearnet)
Dark Web & Onion Intelligence|Dark.fail|web|-|-|-|https://dark.fail|Beginner|Verified PGP-signed dark web links directory
Dark Web & Onion Intelligence|OnionLand Search|web|-|-|-|https://onionlandsearchengine.com|Beginner|Search engine for dark-web content
Dark Web & Onion Intelligence|Aleph Open Search|web|-|-|-|https://open-search.aleph-networks.eu|Intermediate|Dark-web search engine by Aleph Networks
Dark Web & Onion Intelligence|The Hidden Wiki|web|-|-|-|https://thehiddenwiki.org|Beginner|Directory of dark-web sites
Dark Web & Onion Intelligence|Torch (Onion)|web|-|-|-|http://xmh57jrknzkhv6y3ls3ubitzfqnkrwxhopf5aygthi7d6rplyvk3noyd.onion|Intermediate|Oldest dark web search engine (requires Tor)
Dark Web & Onion Intelligence|Haystak (Onion)|web|-|-|-|http://haystak5njsmn2hqkewecpaxetahtwhsbsa64jom2k22z5afxhnpxfid.onion|Intermediate|Dark web search with filtering (requires Tor)
Dark Web & Onion Intelligence|DuckDuckGo Onion|web|-|-|-|https://duckduckgogg42xjoc72x3sjasowoarfbgcmvfimaftt6twagswzczad.onion|Beginner|Private search on Tor
Dark Web & Onion Intelligence|Phobos (Onion)|web|-|-|-|http://phobosxilamwcg75xt22id7aywkzol6q6rfl2flipcqoc4e4ahima5id.onion|Intermediate|Dark web search engine (requires Tor)
Vulnerability Assessment|Nuclei|nuclei|nuclei|nuclei|go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest|https://github.com/projectdiscovery/nuclei|Intermediate|Template-based scanner for known CVEs and misconfigurations
Vulnerability Assessment|OpenVAS / GVM|gvmd|gvm|-|-|https://greenbone.github.io/docs/|Intermediate|Full open-source vulnerability management suite (Greenbone)
Vulnerability Assessment|Nikto|nikto|nikto|nikto|-|https://github.com/sullo/nikto|Beginner|Classic web server scanner for dangerous files and old software
Vulnerability Assessment|testssl.sh|testssl.sh,testssl|testssl.sh|testssl|-|https://testssl.sh|Beginner|Test TLS/SSL ciphers, protocols and known flaws
Vulnerability Assessment|sslscan|sslscan|sslscan|sslscan|-|https://github.com/rbsec/sslscan|Beginner|Quick TLS cipher and certificate check
Vulnerability Assessment|WPScan|wpscan|wpscan|wpscan|gem install wpscan|https://wpscan.com|Beginner|WordPress vulnerability scanner
Web App Security|Burp Suite|burpsuite|burpsuite|-|-|https://portswigger.net/burp|Beginner|Industry-standard intercepting proxy and web testing suite (GUI)
Web App Security|OWASP ZAP|zaproxy|zaproxy|-|-|https://www.zaproxy.org|Beginner|Free intercepting proxy and web scanner (GUI)
Web App Security|sqlmap|sqlmap|sqlmap|sqlmap|-|https://sqlmap.org|Intermediate|Detect and test SQL injection flaws
Web App Security|Feroxbuster|feroxbuster|feroxbuster|feroxbuster|-|https://github.com/epi052/feroxbuster|Intermediate|Fast recursive content discovery for web apps
Web App Security|HTTPx|httpx|-|-|go install github.com/projectdiscovery/httpx/cmd/httpx@latest|https://github.com/projectdiscovery/httpx|Intermediate|Fast HTTP probing and fingerprinting toolkit
Web App Security|Katana|katana|-|-|go install github.com/projectdiscovery/katana/cmd/katana@latest|https://github.com/projectdiscovery/katana|Intermediate|Fast web crawler for endpoint discovery
Web App Security|kiterunner|kr|-|-|go install github.com/assetnote/kiterunner/cmd/kr@latest|https://github.com/assetnote/kiterunner|Intermediate|Contextual content discovery for modern API endpoints
Web App Security|LinkFinder|linkfinder|-|-|pipx install linkfinder|https://github.com/GerbenJavado/LinkFinder|Intermediate|Discover hidden endpoints referenced in JavaScript files
Web App Security|Photon|photon|-|-|pipx install photon|https://github.com/s0md3v/Photon|Intermediate|Fast web crawler built for OSINT data extraction
Web App Security|ParamSpider|paramspider|-|-|pipx install paramspider|https://github.com/devanshbatham/ParamSpider|Intermediate|Mine historical URLs to discover parameters worth fuzzing
Web App Security|Arjun|arjun|-|-|pipx install arjun|https://github.com/s0md3v/Arjun|Intermediate|Discover hidden HTTP request parameters
Web App Security|Dalfox|dalfox|-|-|go install github.com/hahwul/dalfox/v2@latest|https://github.com/hahwul/dalfox|Intermediate|Fast, intelligent XSS scanner
Web App Security|XSStrike|xsstrike|-|-|pipx install xsstrike|https://github.com/s0md3v/XSStrike|Advanced|Advanced XSS detection with crawling and payload generation
Web App Security|Ghauri|ghauri|-|-|pipx install ghauri|https://github.com/r0oth3x49/ghauri|Advanced|Detect and exploit SQL injection on authorized targets
Web App Security|Commix|commix|commix|-|-|https://github.com/commixproject/commix|Advanced|Detect and exploit command-injection vulnerabilities
Web App Security|NoSQLMap|nosqlmap|-|-|git clone https://github.com/codingo/NoSQLMap|https://github.com/codingo/NoSQLMap|Advanced|Automated NoSQL database enumeration and exploitation
Web App Security|SSRFmap|ssrfmap|-|-|git clone https://github.com/swisskyrepo/SSRFmap|https://github.com/swisskyrepo/SSRFmap|Advanced|Automated SSRF detection and exploitation framework
Web App Security|CRLFuzz|crlfuzz|-|-|go install github.com/dwisiswant0/crlfuzz/cmd/crlfuzz@latest|https://github.com/dwisiswant0/crlfuzz|Intermediate|Fast CRLF-injection scanner
Web App Security|Gxss|gxss|-|-|go install github.com/KathanP19/Gxss@latest|https://github.com/KathanP19/Gxss|Intermediate|Test parameters for cross-site scripting reflection
Web App Security|wfuzz|wfuzz|wfuzz|-|pipx install wfuzz|https://github.com/xmendez/wfuzz|Intermediate|Web application fuzzer
Web App Security|dirb|dirb|dirb|-|-|https://sourceforge.net/projects/dirb/|Beginner|Simple web content scanner
Web App Security|mitmproxy|mitmproxy|mitmproxy|mitmproxy|-|https://mitmproxy.org|Intermediate|Interactive HTTPS proxy to inspect and modify traffic
Web App Security|curl|curl|curl|curl|-|https://curl.se|Beginner|Swiss-army knife for crafting and debugging HTTP requests
Web App Security|WebHack|webhack|-|-|git clone https://github.com/yan4ikyt/webhack|https://github.com/yan4ikyt/webhack|Intermediate|Web hacking toolkit
Web App Security|PayloadsAllTheThings|payloadsallthethings|-|-|git clone https://github.com/swisskyrepo/PayloadsAllTheThings|https://github.com/swisskyrepo/PayloadsAllTheThings|Intermediate|Reference collection of web-app payloads and bypass techniques
Web App Security|Qualys SSL Labs|web|-|-|-|https://www.ssllabs.com/ssltest/|Beginner|Deep free analysis of a site's TLS/SSL configuration
Web App Security|ImmuniWeb Security Test|web|-|-|-|https://www.immuniweb.com/websec/|Beginner|Free web security and privacy compliance test
Web App Security|Pentest-Tools.com|web|-|-|-|https://pentest-tools.com|Beginner|Hosted vulnerability scanners for authorized web testing
Web App Security|HackTricks|web|-|-|-|https://book.hacktricks.xyz|Beginner|Community pentesting knowledge base and technique reference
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
Password & Crypto Auditing|CUPP|cupp|-|-|git clone https://github.com/Mebus/cupp|https://github.com/Mebus/cupp|Beginner|Profile-based custom password wordlist generator
Password & Crypto Auditing|hashID|hashid|hashid|-|pipx install hashid|https://github.com/psypanda/hashID|Beginner|Identify hash types
Password & Crypto Auditing|RainbowCrack|rcrack|-|-|-|https://project-rainbowcrack.com|Intermediate|Rainbow-table based password cracking
Password & Crypto Auditing|Ophcrack|ophcrack|ophcrack|-|-|https://ophcrack.sourceforge.io|Beginner|Windows password cracker using rainbow tables
Password & Crypto Auditing|Mimikatz|mimikatz|-|-|-|https://github.com/gentilkiwi/mimikatz|Advanced|Extract Windows credentials, tickets and hashes from memory
Password & Crypto Auditing|LaZagne|lazagne|-|-|pipx install lazagne|https://github.com/AlessandroZ/LaZagne|Advanced|Recover locally-stored credentials during authorized post-exploitation
Password & Crypto Auditing|Responder|responder|-|-|-|https://github.com/lgandx/Responder|Advanced|LLMNR/NBT-NS/mDNS poisoner for authorized internal network testing
Password & Crypto Auditing|SecLists|/usr/share/seclists,/opt/homebrew/share/seclists,/usr/local/share/seclists|seclists|seclists|-|https://github.com/danielmiessler/SecLists|Beginner|Huge collection of wordlists for fuzzing and auditing
Password & Crypto Auditing|Weakpass|web|-|-|-|https://weakpass.com|Beginner|Massive online wordlist collection
Wireless Security|Aircrack-ng|aircrack-ng|aircrack-ng|aircrack-ng|-|https://www.aircrack-ng.org|Intermediate|Wi-Fi security auditing suite (monitor, capture, test)
Wireless Security|Kismet|kismet|kismet|kismet|-|https://www.kismetwireless.net|Intermediate|Wireless network detector, sniffer and IDS
Wireless Security|wavemon|wavemon|wavemon|-|-|https://github.com/uoaerg/wavemon|Beginner|Live Wi-Fi signal and link monitor
Wireless Security|iw|iw|iw|-|-|https://wireless.docs.kernel.org/en/latest/en/users/documentation/iw.html|Beginner|Configure and inspect Linux wireless interfaces
Wireless Security|hcxtools|hcxpcapngtool|hcxtools|hcxtools|-|https://github.com/ZerBea/hcxtools|Advanced|Convert Wi-Fi captures for offline auditing
Wireless Security|Ettercap|ettercap|ettercap-common|-|-|https://www.ettercap-project.org|Intermediate|MITM attack suite for authorized local network testing
Wireless Security|Wifite|wifite|wifite|-|-|https://github.com/derv82/wifite2|Intermediate|Automates common Wi-Fi auditing attacks
Wireless Security|Reaver|reaver|reaver|-|-|https://github.com/t6x/reaver-wps-fork-t6x|Advanced|WPS PIN brute-force tool for Wi-Fi security testing
Wireless Security|Fern Wifi Cracker|fern-wifi-cracker|fern-wifi-cracker|-|-|https://github.com/savio-code/fern-wifi-cracker|Beginner|GUI front-end for Wi-Fi security auditing
Wireless Security|Fluxion|fluxion|-|-|git clone https://github.com/FluxionNetwork/fluxion|https://github.com/FluxionNetwork/fluxion|Advanced|Evil-twin framework for authorized Wi-Fi social-engineering tests
Red Team & Exploitation|Metasploit Framework|msfconsole|metasploit-framework|-|-|https://www.metasploit.com|Intermediate|The most widely used exploitation and validation framework
Red Team & Exploitation|searchsploit|searchsploit|exploitdb|exploitdb|-|https://www.exploit-db.com|Beginner|Offline search of the Exploit-DB archive
Red Team & Exploitation|Impacket|impacket-secretsdump,secretsdump.py,py:impacket|python3-impacket|-|pipx install impacket|https://github.com/fortra/impacket|Advanced|Python toolkit for Windows network protocols (SMB, Kerberos)
Red Team & Exploitation|NetExec (nxc)|nxc,netexec|netexec|netexec|pipx install git+https://github.com/Pennyw0rth/NetExec|https://github.com/Pennyw0rth/NetExec|Advanced|CrackMapExec successor — assess AD, SMB, WinRM and SSH at scale
Red Team & Exploitation|CrackMapExec|crackmapexec|-|-|pipx install crackmapexec|https://github.com/Porchetta-Industries/CrackMapExec|Advanced|Swiss-army knife for authorized Active Directory network testing
Red Team & Exploitation|Evil-WinRM|evil-winrm|evil-winrm|-|-|https://github.com/Hackplayers/evil-winrm|Advanced|WinRM shell for authorized Windows post-exploitation
Red Team & Exploitation|Kerbrute|kerbrute|-|-|go install github.com/ropnop/kerbrute@latest|https://github.com/ropnop/kerbrute|Advanced|Kerberos pre-authentication username enumeration and brute-forcing
Red Team & Exploitation|Rubeus|rubeus|-|-|git clone https://github.com/GhostPack/Rubeus|https://github.com/GhostPack/Rubeus|Advanced|C# toolset for Kerberos ticket abuse in authorized AD testing
Red Team & Exploitation|Certipy|certipy|-|-|pipx install certipy-ad|https://github.com/ly4k/Certipy|Advanced|Enumerate and abuse Active Directory Certificate Services
Red Team & Exploitation|BloodHound|bloodhound|bloodhound|-|-|https://github.com/SpecterOps/BloodHound|Advanced|Map Active Directory attack paths (GUI)
Red Team & Exploitation|SharpHound|sharphound|-|-|git clone https://github.com/BloodHoundAD/SharpHound|https://github.com/BloodHoundAD/SharpHound|Advanced|C# data collector that feeds BloodHound's attack-path graph
Red Team & Exploitation|BloodHound CE|web|-|-|-|https://github.com/SpecterOps/BloodHound|Advanced|Community Edition of BloodHound with a modernized stack
Red Team & Exploitation|Sliver|sliver-server,sliver-client|-|-|go install github.com/bishopfox/sliver/server@latest|https://github.com/BishopFox/sliver|Advanced|Open-source C2 framework (Cobalt Strike alternative)
Red Team & Exploitation|Havoc|havoc|-|-|git clone https://github.com/HavocFramework/Havoc.git|https://github.com/HavocFramework/Havoc|Advanced|Modern, malleable post-exploitation C2 framework
Red Team & Exploitation|Merlin|merlin|-|-|go install github.com/Ne0nd0g/merlin@latest|https://github.com/Ne0nd0g/merlin|Advanced|Cross-platform HTTP/2 C2 framework
Red Team & Exploitation|Mythic|web|-|-|-|https://github.com/its-a-feature/Mythic|Advanced|Cross-platform, multi-user C2 framework
Red Team & Exploitation|PowerShell Empire|empire|-|-|git clone https://github.com/BC-SECURITY/Empire|https://github.com/BC-SECURITY/Empire|Advanced|Post-exploitation framework with PowerShell and Python agents
Red Team & Exploitation|Villain|villain|-|-|git clone https://github.com/t3l3machus/Villain|https://github.com/t3l3machus/Villain|Advanced|C2 framework for handling multiple reverse-shell sessions
Red Team & Exploitation|PetitPotam|petitpotam|-|-|git clone https://github.com/topotam/PetitPotam|https://github.com/topotam/PetitPotam|Advanced|PoC tool to coerce Windows hosts to authenticate to attacker
Red Team & Exploitation|GoldenEye|goldeneye|-|-|git clone https://github.com/jseidl/GoldenEye|https://github.com/jseidl/GoldenEye|Intermediate|HTTP DoS tool for authorized load testing
Red Team & Exploitation|Darkmoon|darkmoon|-|-|git clone https://github.com/ASCIT31/Dark-Moon|https://github.com/ASCIT31/Dark-Moon|Advanced|Autonomous AI pentest engine with exploit execution
Red Team & Exploitation|Cobalt Strike|web|-|-|-|https://www.cobaltstrike.com|Advanced|Commercial adversary-simulation platform for red team engagements
Red Team & Exploitation|Brute Ratel C4|web|-|-|-|https://bruteratel.com|Advanced|Commercial red team C2 platform focused on evasion
Red Team & Exploitation|Nighthawk|web|-|-|-|https://mdsec.co.uk|Advanced|Commercial evasive C2 framework by MDSec
Social Engineering (Authorized)|Social-Engineer Toolkit (SET)|setoolkit|set|-|-|https://github.com/trustedsec/social-engineer-toolkit|Intermediate|Classic framework for authorized social-engineering scenarios
Social Engineering (Authorized)|GoPhish|gophish|-|-|-|https://getgophish.com|Intermediate|Open-source phishing-simulation framework for awareness training
Social Engineering (Authorized)|King Phisher|king-phisher|-|-|-|https://github.com/rsmusllp/king-phisher|Intermediate|Phishing campaign toolkit for authorized security testing
Social Engineering (Authorized)|Zphisher|zphisher|-|-|git clone https://github.com/htr-tech/zphisher|https://github.com/htr-tech/zphisher|Beginner|Automated phishing tool with 30+ templates (authorized lab use)
Social Engineering (Authorized)|NexPhisher|nexphisher|-|-|git clone https://github.com/htr-tech/nexphisher|https://github.com/htr-tech/nexphisher|Beginner|Multi-platform phishing simulation tool
Social Engineering (Authorized)|Evilginx2|evilginx2|-|-|go install github.com/kgretzky/evilginx2@latest|https://github.com/kgretzky/evilginx2|Advanced|Man-in-the-middle reverse proxy for 2FA testing
Social Engineering (Authorized)|Modlishka|modlishka|-|-|go install github.com/drk1wi/Modlishka@latest|https://github.com/drk1wi/Modlishka|Advanced|Reverse proxy phishing framework
Social Engineering (Authorized)|Storm-Breaker|storm-breaker|-|-|git clone https://github.com/ultrasecurity/Storm-Breaker|https://github.com/ultrasecurity/Storm-Breaker|Intermediate|Social engineering assessment toolkit
Social Engineering (Authorized)|SocialFish|socialfish|-|-|git clone https://github.com/UndeadSec/SocialFish|https://github.com/UndeadSec/SocialFish|Beginner|Social media phishing simulation framework
Social Engineering (Authorized)|AdvPhishing|advphishing|-|-|git clone https://github.com/Ignitetch/AdvPhishing|https://github.com/Ignitetch/AdvPhishing|Intermediate|OTP phishing simulation tool
Social Engineering (Authorized)|BlackEye|blackeye|-|-|git clone https://github.com/An0nUD4Y/blackeye.git|https://github.com/An0nUD4Y/blackeye|Beginner|32+ phishing template builder for credential capture (lab-only)
Social Engineering (Authorized)|Seeker|seeker|-|-|git clone https://github.com/thewhiteh4t/seeker.git|https://github.com/thewhiteh4t/seeker|Intermediate|Collect precise GPS via WebRTC for authorized SE tests
Social Engineering (Authorized)|URLCADIZ|urlcadiz|-|-|git clone https://github.com/PerezMascato/URLCADIZ|https://github.com/PerezMascato/URLCADIZ|Beginner|URL masking utility
Digital Forensics & IR|Autopsy|autopsy|autopsy|-|-|https://www.autopsy.com|Intermediate|GUI disk forensics platform built on The Sleuth Kit
Digital Forensics & IR|The Sleuth Kit|fls|sleuthkit|sleuthkit|-|https://www.sleuthkit.org|Intermediate|Command-line disk image and file system analysis
Digital Forensics & IR|Volatility 3|vol,vol.py,volatility3|volatility3|-|pipx install volatility3|https://github.com/volatilityfoundation/volatility3|Advanced|Memory forensics framework
Digital Forensics & IR|Rekall|rekall|-|-|pipx install rekall|https://github.com/google/rekall|Advanced|Memory forensics framework (legacy fork of Volatility)
Digital Forensics & IR|Dissect|dissect|-|-|pipx install dissect|https://github.com/fox-it/dissect|Advanced|Fox-IT framework for fast forensic image analysis
Digital Forensics & IR|Binwalk|binwalk|binwalk|binwalk|-|https://github.com/ReFirmLabs/binwalk|Intermediate|Firmware analysis and embedded file extraction
Digital Forensics & IR|Foremost|foremost|foremost|-|-|https://foremost.sourceforge.net|Beginner|Carve deleted files out of disk images
Digital Forensics & IR|Scalpel|scalpel|scalpel|-|-|https://github.com/sleuthkit/scalpel|Intermediate|File-carving tool for recovering data from disk images
Digital Forensics & IR|bulk_extractor|bulk_extractor|bulk-extractor|bulk_extractor|-|https://github.com/simsong/bulk_extractor|Intermediate|Extract emails, URLs and artifacts from disk images
Digital Forensics & IR|TestDisk / PhotoRec|testdisk|testdisk|testdisk|-|https://www.cgsecurity.org|Beginner|Recover partitions and deleted multimedia files
Digital Forensics & IR|GNU ddrescue|ddrescue|gddrescue|ddrescue|-|https://www.gnu.org/software/ddrescue/|Beginner|Image failing drives with minimal data loss
Digital Forensics & IR|Plaso (log2timeline)|log2timeline.py,log2timeline|plaso-tools|-|pipx install plaso|https://plaso.readthedocs.io|Advanced|Build super timelines from logs and forensic artifacts
Digital Forensics & IR|Chainsaw|chainsaw|-|-|git clone https://github.com/WithSecureLabs/chainsaw|https://github.com/WithSecureLabs/chainsaw|Intermediate|Fast hunting and triage of Windows event logs
Digital Forensics & IR|Hayabusa|hayabusa|-|-|git clone https://github.com/Yamato-Security/hayabusa|https://github.com/Yamato-Security/hayabusa|Intermediate|Fast Windows event-log forensic timeline generator
Digital Forensics & IR|RegRipper|regripper|-|-|git clone https://github.com/keydet89/RegRipper3.0|https://github.com/keydet89/RegRipper3.0|Intermediate|Parse and extract data from Windows registry hives
Digital Forensics & IR|Velociraptor|velociraptor|-|-|git clone https://github.com/Velocidex/velociraptor|https://github.com/Velocidex/velociraptor|Advanced|Query-driven endpoint visibility and DFIR collection platform
Digital Forensics & IR|Loki|loki|-|-|git clone https://github.com/Neo23x0/Loki|https://github.com/Neo23x0/Loki|Intermediate|Simple IOC and YARA scanner for compromise triage
Digital Forensics & IR|Metagoofil|metagoofil|-|-|pipx install metagoofil|https://github.com/opsdisk/metagoofil|Intermediate|Harvest metadata from public documents on a target's website
Digital Forensics & IR|rkhunter|rkhunter|rkhunter|rkhunter|-|https://rkhunter.sourceforge.net|Beginner|Scan Linux for rootkits and suspicious changes
Digital Forensics & IR|chkrootkit|chkrootkit|chkrootkit|-|-|http://www.chkrootkit.org|Beginner|Check Linux for known rootkits
Digital Forensics & IR|ClamAV|clamscan|clamav|clamav|-|https://www.clamav.net|Beginner|Open-source antivirus scanner
Digital Forensics & IR|Eric Zimmerman's Tools|web|-|-|-|https://ericzimmerman.github.io|Intermediate|Free suite of Windows DFIR parsing utilities
Digital Forensics & IR|KAPE|web|-|-|-|https://www.kroll.com/kape|Intermediate|Fast forensic artifact collection and triage tool
Digital Forensics & IR|FTK Imager|web|-|-|-|https://www.exterro.com/digital-forensics-software/ftk-imager|Beginner|Forensic disk-imaging tool
Reverse Engineering & Malware|Ghidra|ghidra,ghidraRun|ghidra|ghidra|-|https://ghidra-sre.org|Advanced|Open-source reverse engineering suite from the NSA (GUI)
Reverse Engineering & Malware|radare2|r2|radare2|radare2|-|https://rada.re|Advanced|Scriptable reverse engineering framework
Reverse Engineering & Malware|rizin|rizin|-|rizin|-|https://github.com/rizinorg/rizin|Advanced|Modern fork of radare2 with a cleaner API
Reverse Engineering & Malware|Cutter|cutter|cutter|-|-|https://cutter.re|Advanced|GUI front-end for radare2/Rizin
Reverse Engineering & Malware|GDB|gdb|gdb|gdb|-|https://www.sourceware.org/gdb/|Intermediate|The GNU debugger for native binaries
Reverse Engineering & Malware|binutils (strings, objdump)|objdump|binutils|binutils|-|https://www.gnu.org/software/binutils/|Beginner|strings, objdump, readelf: first look at any binary
Reverse Engineering & Malware|strace|strace|strace|-|-|https://strace.io|Intermediate|Trace the system calls a program makes
Reverse Engineering & Malware|YARA|yara|yara|yara|-|https://virustotal.github.io/yara/|Intermediate|Pattern matching to identify and classify malware
Reverse Engineering & Malware|capa|capa|-|capa|pipx install flare-capa|https://github.com/mandiant/capa|Advanced|Detect capabilities in executables
Reverse Engineering & Malware|UPX|upx|upx-ucl|upx|-|https://upx.github.io|Beginner|Pack and unpack executables - common in malware triage
Reverse Engineering & Malware|oletools|olevba|python3-oletools|-|pipx install oletools|https://github.com/decalage2/oletools|Intermediate|Analyze malicious Office documents and macros
Reverse Engineering & Malware|dnSpy (dnSpyEx)|dnspy|-|-|git clone https://github.com/dnSpyEx/dnSpy|https://github.com/dnSpyEx/dnSpy|Intermediate|.NET assembly debugger and editor
Reverse Engineering & Malware|Detect It Easy|die|-|-|git clone https://github.com/horsicq/Detect-It-Easy|https://github.com/horsicq/Detect-It-Easy|Beginner|Identify file types, packers and compilers
Reverse Engineering & Malware|Binary Ninja|web|-|-|-|https://binary.ninja|Advanced|Modern reverse-engineering platform with a scripting API
Reverse Engineering & Malware|IDA Free|web|-|-|-|https://hex-rays.com/ida-free|Advanced|Free edition of the industry-standard disassembler
Reverse Engineering & Malware|x64dbg|web|-|-|-|https://x64dbg.com|Advanced|Open-source user-mode debugger for Windows
Blue Team & Defense|Snort|snort|snort|snort|-|https://www.snort.org|Intermediate|Classic network IDS/IPS
Blue Team & Defense|Suricata|suricata|suricata|suricata|-|https://suricata.io|Intermediate|High-performance IDS/IPS and network security monitor
Blue Team & Defense|Zeek|zeek|zeek|zeek|-|https://zeek.org|Advanced|Network analysis framework that produces rich logs
Blue Team & Defense|Wazuh|wazuh|/var/ossec/bin/wazuh-control|-|-|https://wazuh.com|Intermediate|Open-source SIEM/XDR: host monitoring and log analysis
Blue Team & Defense|Fail2ban|fail2ban-client|fail2ban|fail2ban|-|https://github.com/fail2ban/fail2ban|Beginner|Ban IPs that show brute-force behavior
Blue Team & Defense|CrowdSec|crowdsec|-|crowdsec|-|https://www.crowdsec.net|Intermediate|Collaborative IPS using shared threat intelligence
Blue Team & Defense|osquery|osqueryi|-|-|-|https://osquery.io|Intermediate|Query endpoints with SQL for visibility and hunting
Blue Team & Defense|UFW|ufw|ufw|-|-|https://launchpad.net/ufw|Beginner|Simple firewall front-end for iptables/nftables
Blue Team & Defense|nftables|nft|nftables|-|-|https://netfilter.org/projects/nftables/|Intermediate|Modern Linux packet filtering framework
Blue Team & Defense|Sigma CLI|sigma|-|-|pipx install sigma-cli|https://sigmahq.io|Advanced|Convert generic Sigma detection rules into SIEM queries
Blue Team & Defense|Atomic Red Team|atomic-red-team|-|-|git clone https://github.com/redcanaryco/atomic-red-team|https://github.com/redcanaryco/atomic-red-team|Intermediate|Library of small tests mapped to MITRE ATT&CK
Blue Team & Defense|Falco|falco|-|-|-|https://falco.org|Advanced|Cloud-native runtime security monitoring
Blue Team & Defense|Tracee|tracee|-|-|-|https://github.com/aquasecurity/tracee|Advanced|eBPF-based runtime security and forensics
Blue Team & Defense|RITA|rita|-|-|git clone https://github.com/activecm/rita|https://github.com/activecm/rita|Advanced|Detect C2 beaconing and long connections from network logs
Blue Team & Defense|TheHive|web|-|-|-|https://github.com/TheHive-Project/TheHive|Advanced|Scalable open-source case-management platform for SOCs
Blue Team & Defense|Cortex|web|-|-|-|https://github.com/TheHive-Project/Cortex|Advanced|Observable analysis and active-response engine
Blue Team & Defense|Elastic Stack (ELK)|web|-|-|-|https://www.elastic.co/elastic-stack|Intermediate|Elasticsearch, Logstash and Kibana for log analytics
Blue Team & Defense|Graylog|web|-|-|-|https://graylog.org|Intermediate|Open-source log management and SIEM platform
Hardening & Compliance|Lynis|lynis|lynis|lynis|-|https://cisofy.com/lynis/|Beginner|Security audit and hardening scanner for Unix/Linux
Hardening & Compliance|OpenSCAP|oscap|openscap-scanner|-|-|https://www.open-scap.org|Intermediate|Scan systems against CIS/STIG compliance profiles
Hardening & Compliance|ssh-audit|ssh-audit|ssh-audit|ssh-audit|pipx install ssh-audit|https://github.com/jtesta/ssh-audit|Beginner|Audit SSH server and client configuration
Hardening & Compliance|AIDE|aide|aide|aide|-|https://aide.github.io|Intermediate|File integrity monitoring
Hardening & Compliance|auditd|auditctl|auditd|-|-|https://github.com/linux-audit/audit-userspace|Intermediate|Linux kernel audit logging
Cloud, Container & Code Sec|Trivy|trivy|-|trivy|-|https://trivy.dev|Beginner|Scan containers, IaC and dependencies for vulnerabilities
Cloud, Container & Code Sec|Grype|grype|-|grype|-|https://github.com/anchore/grype|Beginner|Vulnerability scanner for images and filesystems
Cloud, Container & Code Sec|Prowler|prowler|-|prowler|pipx install prowler|https://github.com/prowler-cloud/prowler|Intermediate|AWS/Azure/GCP security best-practice assessments
Cloud, Container & Code Sec|ScoutSuite|scout|-|-|pipx install scoutsuite|https://github.com/nccgroup/ScoutSuite|Intermediate|Multi-cloud security auditing
Cloud, Container & Code Sec|Checkov|checkov|-|checkov|pipx install checkov|https://www.checkov.io|Intermediate|Static analysis for Terraform, CloudFormation and Kubernetes
Cloud, Container & Code Sec|kube-bench|kube-bench|-|-|-|https://github.com/aquasecurity/kube-bench|Intermediate|Check Kubernetes against the CIS benchmark
Cloud, Container & Code Sec|Gitleaks|gitleaks|gitleaks|gitleaks|-|https://github.com/gitleaks/gitleaks|Beginner|Find secrets committed to git repositories
Cloud, Container & Code Sec|TruffleHog|trufflehog|-|trufflehog|-|https://github.com/trufflesecurity/trufflehog|Intermediate|Find and verify leaked credentials
Cloud, Container & Code Sec|Semgrep|semgrep|-|semgrep|pipx install semgrep|https://semgrep.dev|Intermediate|Fast static analysis with custom rules
Cloud, Container & Code Sec|Bandit|bandit|bandit|bandit|pipx install bandit|https://github.com/PyCQA/bandit|Beginner|Security linter for Python code
Cloud, Container & Code Sec|Portainer|web|-|-|docker pull portainer/portainer-ce|https://www.portainer.io|Beginner|Web UI for managing Docker containers
Crypto, Privacy & Anonymity|GnuPG|gpg|gnupg|gnupg|-|https://gnupg.org|Beginner|Encrypt, sign and verify files and email
Crypto, Privacy & Anonymity|OpenSSL|openssl|openssl|openssl|-|https://www.openssl.org|Beginner|Certificates, keys, TLS testing and hashing
Crypto, Privacy & Anonymity|age|age|age|age|-|https://age-encryption.org|Beginner|Simple modern file encryption
Crypto, Privacy & Anonymity|WireGuard|wg|wireguard-tools|wireguard-tools|-|https://www.wireguard.com|Intermediate|Fast, modern VPN
Crypto, Privacy & Anonymity|proxychains-ng|proxychains4,proxychains|proxychains4|proxychains-ng|-|https://github.com/rofl0r/proxychains-ng|Intermediate|Force programs through proxy chains
Crypto, Privacy & Anonymity|MAC Changer|macchanger|macchanger|-|-|https://github.com/alobbs/macchanger|Beginner|Spoof and randomize network interface MAC addresses
Crypto, Privacy & Anonymity|BleachBit|bleachbit|bleachbit|-|-|https://www.bleachbit.org|Beginner|Digital footprint and system cleaner
Crypto, Privacy & Anonymity|Anonsurf|anonsurf|-|-|git clone https://github.com/Und3rf10w/kali-anonsurf|https://github.com/Und3rf10w/kali-anonsurf|Intermediate|Anonymize entire OS traffic via Tor
Crypto, Privacy & Anonymity|TorghostNG|torghostng|-|-|git clone https://github.com/githacktools/TorghostNG.git|https://github.com/githacktools/TorghostNG|Intermediate|Route all Linux traffic through Tor
Crypto, Privacy & Anonymity|Anon-SMS|anon-sms|-|-|git clone https://github.com/HACK3RY2J/Anon-SMS.git|https://github.com/HACK3RY2J/Anon-SMS|Beginner|Anonymous SMS utility
Crypto, Privacy & Anonymity|VeraCrypt|veracrypt|-|-|-|https://veracrypt.fr|Beginner|Disk and container encryption (GUI)
Crypto, Privacy & Anonymity|KeePassXC|keepassxc|keepassxc|-|-|https://keepassxc.org|Beginner|Offline password manager
Crypto, Privacy & Anonymity|Vaultwarden|web|-|-|docker pull vaultwarden/server|https://github.com/dani-garcia/vaultwarden|Intermediate|Self-hosted Bitwarden-compatible password server
Crypto, Privacy & Anonymity|Cryptomator|web|-|-|-|https://cryptomator.org|Beginner|Client-side encryption for cloud-stored files
Crypto, Privacy & Anonymity|Syncthing|syncthing|syncthing|syncthing|-|https://syncthing.net|Beginner|Peer-to-peer file sync with no cloud middleman
Crypto, Privacy & Anonymity|OnionShare|onionshare|onionshare|onionshare|-|https://onionshare.org|Beginner|Anonymous file sharing and hosting via Tor
Crypto, Privacy & Anonymity|ProtonVPN|web|-|-|-|https://protonvpn.com|Beginner|Free encrypted VPN service
Crypto, Privacy & Anonymity|Mullvad VPN|web|-|-|-|https://mullvad.net|Beginner|Privacy-focused VPN (no email required)
Crypto, Privacy & Anonymity|ProtonMail|web|-|-|-|https://proton.me|Beginner|End-to-end encrypted email
Crypto, Privacy & Anonymity|Signal|web|-|-|-|https://signal.org|Beginner|End-to-end encrypted messaging
Crypto, Privacy & Anonymity|Brave Browser|web|-|-|-|https://brave.com|Beginner|Privacy-focused browser with built-in Tor/IPFS support
Steganography & CTF|xxd|xxd|xxd|-|-|https://github.com/vim/vim/tree/master/src/xxd|Beginner|Hex dump and reverse hex dump
Steganography & CTF|Steghide|steghide|steghide|-|-|https://steghide.sourceforge.net|Beginner|Hide and extract data in images and audio
Steganography & CTF|zsteg|zsteg|-|-|gem install zsteg|https://github.com/zed-0xff/zsteg|Intermediate|Detect hidden data in PNG and BMP files
Steganography & CTF|Stegseek|stegseek|stegseek|-|-|https://github.com/RickdeJager/stegseek|Intermediate|Fast steghide password cracker
Steganography & CTF|pwntools|py:pwn|python3-pwntools|-|python3 -m pip install --user --break-system-packages pwntools|https://docs.pwntools.com|Advanced|Python library for CTFs and exploit development
Mobile Application Security|MobSF|mobsf|-|-|docker pull opensecurity/mobile-security-framework-mobsf|https://github.com/MobSF/Mobile-Security-Framework-MobSF|Intermediate|Automated static/dynamic analysis of Android and iOS apps
Mobile Application Security|Frida|frida|-|-|pipx install frida-tools|https://frida.re|Advanced|Dynamic instrumentation toolkit for apps and native binaries
Mobile Application Security|objection|objection|-|-|pipx install objection|https://github.com/sensepost/objection|Advanced|Runtime mobile exploration built on Frida, no jailbreak/root needed
Mobile Application Security|apktool|apktool|apktool|apktool|-|https://apktool.org|Intermediate|Decode and rebuild Android APK resources
Mobile Application Security|jadx|jadx|jadx|jadx|-|https://github.com/skylot/jadx|Intermediate|Decompile Android APKs into readable Java source
Mobile Application Security|PhoneSploit|phonesploit|-|-|git clone https://github.com/aerosol-can/PhoneSploit|https://github.com/aerosol-can/PhoneSploit|Intermediate|ADB-based Android security assessment tool
Mobile Application Security|AhMyth Android RAT|ahmyth|-|-|git clone https://github.com/AhMyth/AhMyth-Android-RAT|https://github.com/AhMyth/AhMyth-Android-RAT|Advanced|Open-source Android remote administration assessment tool
Mobile Application Security|MSFPC|msfpc|-|-|git clone https://github.com/g0tmi1k/msfpc|https://github.com/g0tmi1k/msfpc|Beginner|MSFvenom payload creator wrapper
Mobile Application Security|BeVigil|web|-|-|-|https://bevigil.com|Beginner|Search subdomains, URLs and parameters extracted from mobile apps
Blockchain & Crypto Intel|Orbit|orbit|-|-|git clone https://github.com/s0md3v/Orbit|https://github.com/s0md3v/Orbit|Intermediate|Investigate a Bitcoin address's transaction history
Blockchain & Crypto Intel|etherscan-py|py:etherscan|-|-|pipx install etherscan-python|https://pypi.org/project/etherscan-python/|Intermediate|Python wrapper for Etherscan API
Blockchain & Crypto Intel|Blockchain.com Explorer|web|-|-|-|https://www.blockchain.com/explorer|Beginner|Browse Bitcoin blocks, addresses and transactions
Blockchain & Crypto Intel|Etherscan|web|-|-|-|https://etherscan.io|Beginner|Ethereum blockchain explorer
Blockchain & Crypto Intel|BscScan|web|-|-|-|https://bscscan.com|Beginner|Binance Smart Chain explorer
Blockchain & Crypto Intel|PolygonScan|web|-|-|-|https://polygonscan.com|Beginner|Polygon (MATIC) blockchain explorer
Blockchain & Crypto Intel|WalletExplorer|web|-|-|-|https://www.walletexplorer.com|Intermediate|Cluster Bitcoin addresses by likely owning entity
Blockchain & Crypto Intel|Breadcrumbs|web|-|-|-|https://www.breadcrumbs.app|Intermediate|Free visual tool for tracing cryptocurrency transaction flows
Blockchain & Crypto Intel|MetaSleuth|web|-|-|-|https://metasleuth.io|Intermediate|Trace and visualize cryptocurrency transactions
Blockchain & Crypto Intel|OXT|web|-|-|-|https://oxt.me|Intermediate|Bitcoin transaction graph explorer with address clustering
Blockchain & Crypto Intel|Arkham Intelligence|web|-|-|-|https://www.arkhamintelligence.com|Intermediate|On-chain entity labeling and historical fund-flow analysis
Blockchain & Crypto Intel|Dune Analytics|web|-|-|-|https://dune.com|Intermediate|Run SQL queries over indexed blockchain data
Blockchain & Crypto Intel|Bitquery|web|-|-|-|https://bitquery.io|Advanced|Blockchain data APIs for on-chain investigation
Blockchain & Crypto Intel|Chainabuse|web|-|-|-|https://www.chainabuse.com|Beginner|Public database of reported cryptocurrency scams
Blockchain & Crypto Intel|Elliptic|web|-|-|-|https://www.elliptic.co|Advanced|Commercial crypto financial-crime detection and investigation
Blockchain & Crypto Intel|Chainalysis Reactor|web|-|-|-|https://www.chainalysis.com|Advanced|Commercial blockchain investigation platform
Blockchain & Crypto Intel|TRM Labs|web|-|-|-|https://www.trmlabs.com|Advanced|Commercial crypto compliance and investigation platform
Blockchain & Crypto Intel|BinCheck|web|-|-|-|https://www.bincheck.io|Beginner|Look up a card issuer, bank and country from its BIN
Financial, Vehicle & Public Records|opencorporates-cli|opencorporates|-|-|pipx install opencorporates|https://opencorporates.com|Beginner|Command-line client for OpenCorporates API
Financial, Vehicle & Public Records|OpenCorporates|web|-|-|-|https://opencorporates.com|Beginner|Largest open database of registered companies worldwide
Financial, Vehicle & Public Records|SEC EDGAR|web|-|-|-|https://www.sec.gov/edgar|Beginner|Search US public company filings
Financial, Vehicle & Public Records|Companies House (UK)|web|-|-|-|https://find-and-update.company-information.service.gov.uk|Beginner|Search UK company registration records
Financial, Vehicle & Public Records|ICIJ Offshore Leaks Database|web|-|-|-|https://offshoreleaks.icij.org|Intermediate|Search entities named in Panama/Pandora Papers leaks
Financial, Vehicle & Public Records|GLEIF LEI Search|web|-|-|-|https://search.gleif.org|Beginner|Look up Legal Entity Identifiers for companies
Financial, Vehicle & Public Records|Aleph (OCCRP)|web|-|-|-|https://aleph.occrp.org|Intermediate|Search global corporate, leak and public-record data
Financial, Vehicle & Public Records|Crunchbase|web|-|-|-|https://www.crunchbase.com|Beginner|Company, funding and startup database
Financial, Vehicle & Public Records|OpenSanctions|web|-|-|-|https://www.opensanctions.org|Intermediate|Consolidated database of sanctioned entities from 200+ sources
Financial, Vehicle & Public Records|OpenCellID|web|-|-|-|https://www.opencellid.org|Intermediate|Largest open database of cell tower locations
Financial, Vehicle & Public Records|FAXVIN|web|-|-|-|https://faxvin.com|Beginner|Free VIN decoder for vehicle specifications
Financial, Vehicle & Public Records|AutoCheck|web|-|-|-|https://autocheck.com|Beginner|Vehicle history reports
Financial, Vehicle & Public Records|NICB VINCheck|web|-|-|-|https://www.nicb.org/vincheck|Beginner|Check whether a VIN is reported stolen or salvaged
Financial, Vehicle & Public Records|Vehicle Number Search Toolbox|web|-|-|-|https://cipher387.github.io|Beginner|Search 14 country license plates from one page
Financial, Vehicle & Public Records|WorldLicensePlates|web|-|-|-|https://worldlicenseplates.com|Beginner|Graphic index of license plates by country
Financial, Vehicle & Public Records|Zillow|web|-|-|-|https://www.zillow.com|Beginner|Public property listings, records and value estimates
Financial, Vehicle & Public Records|Who Owns What|web|-|-|-|https://whoownswhat.justfix.org|Beginner|Look up a NYC landlord's registered property portfolio
Financial, Vehicle & Public Records|FOIA.gov|web|-|-|-|https://www.foia.gov|Beginner|US Freedom of Information Act request portal
Financial, Vehicle & Public Records|CourtListener / RECAP|web|-|-|-|https://www.courtlistener.com|Beginner|Free search of US court opinions and PACER filings
Financial, Vehicle & Public Records|Black Book Online|web|-|-|-|https://blackbookonline.info|Beginner|Free nationwide directory of public-record lookups
Hardware & RF Hacking|Flipper Zero|web|-|-|-|https://flipperzero.one|Beginner|Portable multi-tool for RFID, sub-GHz, NFC and GPIO testing
Hardware & RF Hacking|HackRF One|web|-|-|-|https://greatscottgadgets.com/hackrf/|Advanced|Software-defined radio (1MHz–6GHz) for RF signal analysis
Hardware & RF Hacking|Proxmark3|web|-|-|-|https://proxmark.com|Advanced|RFID/NFC card research and testing hardware
Hardware & RF Hacking|WiFi Pineapple|web|-|-|-|https://shop.hak5.org/products/wifi-pineapple|Intermediate|Rogue-AP and Wi-Fi auditing platform for authorized testing
Hardware & RF Hacking|Bash Bunny|web|-|-|-|https://shop.hak5.org/products/bash-bunny|Advanced|Multi-function USB attack/automation platform
Hardware & RF Hacking|LAN Turtle|web|-|-|-|https://shop.hak5.org/products/lan-turtle|Advanced|Covert network-access and MITM implant
Hardware & RF Hacking|USB Rubber Ducky|web|-|-|-|https://hak5.org/products/usb-rubber-ducky|Intermediate|Keystroke-injection USB tool for physical security tests
Hardware & RF Hacking|RTL-SDR|web|-|-|-|https://www.rtl-sdr.com|Beginner|Budget software-defined radio dongle for RF signal research
Hardware & RF Hacking|Alfa AWUS036ACH|web|-|-|-|https://www.alfa.com.tw|Beginner|Long-range dual-band Wi-Fi adapter popular for wireless auditing
Hardware & RF Hacking|O.MG Cable|web|-|-|-|https://o.mg.lol|Advanced|USB cable with an embedded implant for red team tests
Hardware & RF Hacking|Bus Pirate|web|-|-|-|http://dangerousprototypes.com/docs/Bus_Pirate|Advanced|Universal serial interface tool for hardware debugging
AI-Powered OSINT & Assistants|OpenCV|py:cv2|-|-|pipx install opencv-python|https://opencv.org|Intermediate|Computer vision library for image/video analysis
AI-Powered OSINT & Assistants|ReconAIzer|reconaizer|-|-|git clone https://github.com/hisxo/ReconAIzer|https://github.com/hisxo/ReconAIzer|Intermediate|AI-enhanced Burp Suite extension
AI-Powered OSINT & Assistants|Claude-OSINT|claude-osint|-|-|git clone https://github.com/elementalsouls/Claude-OSINT|https://github.com/elementalsouls/Claude-OSINT|Intermediate|Paired Claude skills for OSINT recon (90+ modules)
AI-Powered OSINT & Assistants|GeoSpy|web|-|-|-|https://geospy.ai|Intermediate|AI-assisted geolocation of photos based on visual landmarks
AI-Powered OSINT & Assistants|HARPA AI|web|-|-|-|https://harpa.ai|Beginner|AI browser agent for web scraping and OSINT
AI-Powered OSINT & Assistants|Claude|web|-|-|-|https://claude.ai|Beginner|Anthropic AI assistant for deep reasoning and analysis
AI-Powered OSINT & Assistants|ChatGPT|web|-|-|-|https://chat.openai.com|Beginner|OpenAI conversational assistant
AI-Powered OSINT & Assistants|Perplexity AI|web|-|-|-|https://www.perplexity.ai|Beginner|AI search engine with cited sources for verification
AI-Powered OSINT & Assistants|Google Gemini|web|-|-|-|https://gemini.google.com|Beginner|Google AI assistant with live web search
AI-Powered OSINT & Assistants|DeepSeek|web|-|-|-|https://chat.deepseek.com|Beginner|Open-source reasoning AI model
AI-Powered OSINT & Assistants|Grok|web|-|-|-|https://x.com/grok|Beginner|Real-time X/Twitter data and AI assistant
AI-Powered OSINT & Assistants|Microsoft Copilot|web|-|-|-|https://copilot.microsoft.com|Beginner|AI assistant with Bing search integration
AI-Powered OSINT & Assistants|NotebookLM|web|-|-|-|https://notebooklm.google.com|Beginner|Google's source-grounded document analysis AI
AI-Powered OSINT & Assistants|Phind|web|-|-|-|https://www.phind.com|Beginner|AI search engine tailored for developers
AI-Powered OSINT & Assistants|HuggingChat|web|-|-|-|https://huggingface.co/chat|Beginner|Open-source AI chat interface
Google Dorking & Search Engines|dork-cli|dork-cli|-|-|git clone https://github.com/jgor/dork-cli.git|https://github.com/jgor/dork-cli|Beginner|Run Google dorks directly from the command line
Google Dorking & Search Engines|Pagodo|pagodo|-|-|git clone https://github.com/opsdisk/pagodo|https://github.com/opsdisk/pagodo|Intermediate|Automate Google Hacking Database scraping
Google Dorking & Search Engines|GooFuzz|goofuzz|-|-|git clone https://github.com/m3n0sd0n4ld/GooFuzz|https://github.com/m3n0sd0n4ld/GooFuzz|Beginner|Fuzz files, directories and parameters using Google dorks
Google Dorking & Search Engines|Google Hacking Database (GHDB)|web|-|-|-|https://www.exploit-db.com/google-hacking-database|Beginner|Curated search-engine queries revealing misconfigurations
Google Dorking & Search Engines|DorkSearch|web|-|-|-|https://dorksearch.com|Beginner|Fast Google dork builder and search helper
Google Dorking & Search Engines|DorkGenius|web|-|-|-|https://dorkgenius.com|Beginner|AI-powered search query generator for Google, Bing and DDG
Google Dorking & Search Engines|Dorky|web|-|-|-|https://dorky.io|Beginner|Online dork builder for Google/Bing/DuckDuckGo
Google Dorking & Search Engines|Commander Search|web|-|-|-|https://commandersearch.com|Beginner|Boolean search builder for OSINT investigators
Google Dorking & Search Engines|PublicWWW|web|-|-|-|https://publicwww.com|Intermediate|Search the web's source code (HTML/JS/CSS) for snippets and trackers
Google Dorking & Search Engines|NerdyData|web|-|-|-|https://nerdydata.com|Intermediate|Search engine for source code across the public web
Google Dorking & Search Engines|searchcode|web|-|-|-|https://searchcode.com|Beginner|Search 75+ billion lines of public source code
Google Dorking & Search Engines|SourceGraph|web|-|-|-|https://sourcegraph.com|Beginner|Search code across millions of open-source repositories
Google Dorking & Search Engines|Brave Search|web|-|-|-|https://search.brave.com|Beginner|Independent, ad-free search engine
Google Dorking & Search Engines|Startpage|web|-|-|-|https://startpage.com|Beginner|Privacy-focused search delivering Google results without tracking
Google Dorking & Search Engines|Kagi Search|web|-|-|-|https://kagi.com|Beginner|Premium ad-free, privacy-respecting search engine
Google Dorking & Search Engines|Mojeek|web|-|-|-|https://mojeek.com|Beginner|Independent crawler-based search engine
Google Dorking & Search Engines|Yandex|web|-|-|-|https://yandex.com|Beginner|Russian search engine — strong reverse-image and Cyrillic support
Google Dorking & Search Engines|Baidu|web|-|-|-|https://baidu.com|Beginner|Major Chinese search engine for China-focused OSINT
Google Dorking & Search Engines|Naver|web|-|-|-|https://naver.com|Beginner|South Korean search engine for local content
Google Dorking & Search Engines|Wikidata|web|-|-|-|https://wikidata.org|Beginner|Wikipedia's structured-data backbone — query via SPARQL
Google Dorking & Search Engines|DBpedia|web|-|-|-|https://dbpedia.org|Intermediate|Structured Wikipedia data with SPARQL endpoint
IP Tracking & Canary Tokens|Grabify|web|-|-|-|https://grabify.link|Beginner|IP grabber and URL shortener (authorized tracking only)
IP Tracking & Canary Tokens|IPLogger|web|-|-|-|https://iplogger.org|Beginner|IP logging URL shortener and analytics
IP Tracking & Canary Tokens|Canary Tokens|web|-|-|-|https://canarytokens.org|Beginner|Free tripwire tokens (URL, email, DNS, PDF, DOCX, AWS keys)
IP Tracking & Canary Tokens|IP-API|web|-|-|-|https://ip-api.com|Beginner|Fast IP geolocation JSON/CSV API
IP Tracking & Canary Tokens|MaxMind GeoIP|web|-|-|-|https://maxmind.com|Intermediate|Industry-standard IP geolocation database
IP Tracking & Canary Tokens|Peekalink|web|-|-|-|https://peekalink.io|Beginner|Preview any URL — title, description and screenshot via API
All-in-One Hacking Frameworks|fsociety|fsociety|-|-|git clone https://github.com/Manisso/fsociety|https://github.com/Manisso/fsociety|Beginner|Mr. Robot-inspired all-in-one penetration testing pack
All-in-One Hacking Frameworks|Hackingtool|hackingtool|-|-|git clone https://github.com/Z4nzu/hackingtool|https://github.com/Z4nzu/hackingtool|Beginner|All-in-one security tool launcher (100+ categories)
All-in-One Hacking Frameworks|Oblivion|oblivion|-|-|git clone https://github.com/loseys/Oblivion.git|https://github.com/loseys/Oblivion|Intermediate|Modular OSINT framework
All-in-One Hacking Frameworks|Lazy Script|lscript|-|-|git clone https://github.com/arismelachroinos/lscript|https://github.com/arismelachroinos/lscript|Beginner|Automated pentest helper script for Kali
All-in-One Hacking Frameworks|osmedeus|osmedeus|-|-|git clone https://github.com/j3ssie/osmedeus|https://github.com/j3ssie/osmedeus|Advanced|Full automated reconnaissance and vulnerability workflow engine
Threat Intel & Online Scanners|GreyNoise CLI|greynoise|-|-|pipx install greynoise|https://viz.greynoise.io|Intermediate|Command-line tool for GreyNoise mass-scanner intelligence
Threat Intel & Online Scanners|MITRE CALDERA|caldera|-|-|git clone https://github.com/mitre/caldera|https://github.com/mitre/caldera|Advanced|MITRE's automated adversary-emulation platform
Threat Intel & Online Scanners|CyberChef|web|-|-|-|https://gchq.github.io/CyberChef/|Beginner|Encode, decode, decrypt and analyze data in the browser
Threat Intel & Online Scanners|VirusTotal|web|-|-|-|https://www.virustotal.com|Beginner|Scan files, URLs and hashes with dozens of engines
Threat Intel & Online Scanners|MetaDefender Cloud|web|-|-|-|https://metadefender.com|Beginner|Multi-engine file, URL and IP scanning by OPSWAT
Threat Intel & Online Scanners|Shodan|web|-|-|-|https://www.shodan.io|Beginner|Search engine for internet-connected devices
Threat Intel & Online Scanners|Censys|web|-|-|-|https://search.censys.io|Intermediate|Internet-wide host and certificate search
Threat Intel & Online Scanners|Criminal IP|web|-|-|-|https://www.criminalip.io|Intermediate|AI-assisted internet asset and threat search engine
Threat Intel & Online Scanners|urlscan.io|web|-|-|-|https://urlscan.io|Beginner|Sandbox-scan and screenshot suspicious URLs
Threat Intel & Online Scanners|ANY.RUN|web|-|-|-|https://any.run|Intermediate|Interactive online malware sandbox
Threat Intel & Online Scanners|Hybrid Analysis|web|-|-|-|https://www.hybrid-analysis.com|Intermediate|Free automated malware analysis reports by CrowdStrike
Threat Intel & Online Scanners|Joe Sandbox|web|-|-|-|https://www.joesandbox.com|Advanced|Deep automated malware analysis with a free tier
Threat Intel & Online Scanners|Hatching Triage|web|-|-|-|https://tria.ge|Advanced|Modern malware sandbox with kernel-level monitoring
Threat Intel & Online Scanners|VMRay Analyzer|web|-|-|-|https://www.vmray.com|Advanced|Commercial malware sandbox analysis platform
Threat Intel & Online Scanners|AbuseIPDB|web|-|-|-|https://www.abuseipdb.com|Beginner|Check and report malicious IP addresses
Threat Intel & Online Scanners|GreyNoise Visualizer|web|-|-|-|https://viz.greynoise.io|Intermediate|Distinguish background internet scanning noise from targeted threats
Threat Intel & Online Scanners|Spamhaus|web|-|-|-|https://www.spamhaus.org|Intermediate|Blocklists and reputation data
Threat Intel & Online Scanners|OpenPhish|web|-|-|-|https://openphish.com|Beginner|Live feed of reported phishing URLs
Threat Intel & Online Scanners|PhishTank|web|-|-|-|https://phishtank.org|Beginner|Community-verified database of phishing URLs
Threat Intel & Online Scanners|PhishStats|web|-|-|-|https://phishstats.info|Beginner|Live phishing intelligence feed and search
Threat Intel & Online Scanners|URLhaus (abuse.ch)|web|-|-|-|https://urlhaus.abuse.ch|Beginner|Track and share malicious URLs
Threat Intel & Online Scanners|MalwareBazaar|web|-|-|-|https://bazaar.abuse.ch|Intermediate|Share and search malware samples
Threat Intel & Online Scanners|ThreatFox|web|-|-|-|https://threatfox.abuse.ch|Beginner|Free indicator-of-compromise database by abuse.ch
Threat Intel & Online Scanners|YARAify|web|-|-|-|https://yaraify.abuse.ch|Intermediate|Collaborative YARA-rule scanning engine
Threat Intel & Online Scanners|abuse.ch Hunting|web|-|-|-|https://hunting.abuse.ch|Intermediate|Hunt across all abuse.ch malware platforms with one query
Threat Intel & Online Scanners|Malpedia|web|-|-|-|https://malpedia.caad.fkie.fraunhofer.de|Intermediate|Reference database of malware families and threat actors
Threat Intel & Online Scanners|MalShare|web|-|-|-|https://malshare.com|Intermediate|Free malware sample repository for researchers
Threat Intel & Online Scanners|CIRCL Hashlookup|web|-|-|-|https://circl.lu|Beginner|Free public hashlookup for known software files
Threat Intel & Online Scanners|Filesec.io|web|-|-|-|https://filesec.io|Beginner|Catalog of malicious file extensions, risks and mitigations
Threat Intel & Online Scanners|Pulsedive|web|-|-|-|https://pulsedive.com|Beginner|Free threat intelligence search and enrichment
Threat Intel & Online Scanners|Maltiverse|web|-|-|-|https://maltiverse.com|Beginner|Free IOC search aggregating 100+ threat-intel sources
Threat Intel & Online Scanners|Validin|web|-|-|-|https://app.validin.com|Intermediate|DNS and infrastructure threat-intelligence search
Threat Intel & Online Scanners|Cisco Talos Intelligence|web|-|-|-|https://talosintelligence.com|Beginner|Free IP and domain reputation lookup
Threat Intel & Online Scanners|BrightCloud Threat Intel|web|-|-|-|https://brightcloud.com|Beginner|URL/IP reputation and threat category lookup
Threat Intel & Online Scanners|Netcraft Site Report|web|-|-|-|https://sitereport.netcraft.com|Beginner|Website technology, hosting history and risk report
Threat Intel & Online Scanners|ScamAdviser|web|-|-|-|https://www.scamadviser.com|Beginner|Check a website's trustworthiness score
Threat Intel & Online Scanners|Shadowserver Dashboard|web|-|-|-|https://dashboard.shadowserver.org|Beginner|Global statistics on scanning, botnets and exposed services
Threat Intel & Online Scanners|AlienVault OTX|web|-|-|-|https://otx.alienvault.com|Beginner|Open threat intelligence sharing platform
Threat Intel & Online Scanners|MISP|web|-|-|-|https://www.misp-project.org|Advanced|Open-source threat intelligence platform (self-hosted)
Threat Intel & Online Scanners|MISP Galaxy|web|-|-|-|https://misp-galaxy.org|Intermediate|Reference clusters for identifying threat-actor groups
Threat Intel & Online Scanners|OpenCTI|web|-|-|-|https://github.com/OpenCTI-Platform/opencti|Advanced|Open-source CTI platform structured around STIX2
Threat Intel & Online Scanners|Yeti|web|-|-|-|https://github.com/yeti-platform/yeti|Advanced|Open-source distributed threat intelligence platform
Threat Intel & Online Scanners|MITRE ATT&CK|web|-|-|-|https://attack.mitre.org|Beginner|Knowledge base of adversary tactics and techniques
Threat Intel & Online Scanners|MITRE D3FEND|web|-|-|-|https://d3fend.mitre.org|Intermediate|Knowledge graph of defensive cybersecurity countermeasures
Threat Intel & Online Scanners|ETDA APT Groups|web|-|-|-|https://apt.etda.or.th|Beginner|Search threat-actor groups and their tools
Threat Intel & Online Scanners|NVD|web|-|-|-|https://nvd.nist.gov|Beginner|National Vulnerability Database: CVE details and CVSS scores
Threat Intel & Online Scanners|GTFOBins|web|-|-|-|https://gtfobins.github.io|Intermediate|Unix binaries that can be abused for privilege escalation
Threat Intel & Online Scanners|OWASP Cheat Sheets|web|-|-|-|https://cheatsheetseries.owasp.org|Beginner|Practical secure-development and defense cheat sheets
Threat Intel & Online Scanners|Mandiant Advantage|web|-|-|-|https://www.mandiant.com|Advanced|Threat intelligence from Google's Mandiant team
Threat Intel & Online Scanners|CrowdStrike Falcon Intel|web|-|-|-|https://crowdstrike.com|Advanced|Commercial adversary intelligence from CrowdStrike
Threat Intel & Online Scanners|Recorded Future|web|-|-|-|https://www.recordedfuture.com|Advanced|Commercial real-time threat intelligence platform
Threat Intel & Online Scanners|Anomali ThreatStream|web|-|-|-|https://www.anomali.com|Advanced|Commercial enterprise threat-intelligence aggregation
Threat Intel & Online Scanners|Flashpoint|web|-|-|-|https://flashpoint.io|Advanced|Business-risk intelligence from criminal forums and dark web
Threat Intel & Online Scanners|SpyCloud|web|-|-|-|https://spycloud.com|Advanced|Account-takeover prevention and identity-exposure monitoring
Threat Intel & Online Scanners|KELA|web|-|-|-|https://www.kelacyber.com|Advanced|Cybercrime intelligence and dark-web monitoring
Threat Intel & Online Scanners|SOCRadar|web|-|-|-|https://socradar.io|Advanced|Extended threat intel — attack surface, dark web and brand
Threat Intel & Online Scanners|ThreatConnect|web|-|-|-|https://threatconnect.com|Advanced|Commercial threat-intelligence platform combining intel and SOAR
Threat Intel & Online Scanners|ThreatQ|web|-|-|-|https://threatq.com|Advanced|Threat intelligence platform for SOCs
Threat Intel & Online Scanners|Intel471|web|-|-|-|https://intel471.com|Advanced|Adversary intelligence and underground monitoring platform
Threat Intel & Online Scanners|EclecticIQ Intelligence Center|web|-|-|-|https://eclecticiq.com|Advanced|STIX/TAXII-native threat intelligence platform
Regional OSINT (RU / GE / Global)|FNS (Russian Tax Service)|web|-|-|-|https://service.nalog.ru|Intermediate|Get INN number and check tax records
Regional OSINT (RU / GE / Global)|regvk.com|web|-|-|-|https://regvk.com|Beginner|VKontakte registration date lookup
Regional OSINT (RU / GE / Global)|VK FOAF Data|web|-|-|-|https://vk.com/foaf.php|Beginner|Extract public FOAF XML metadata for a VK user ID
Regional OSINT (RU / GE / Global)|vk.watch|web|-|-|-|https://vk.watch|Beginner|VKontakte profile archive and history
Regional OSINT (RU / GE / Global)|nebaz.ru|web|-|-|-|https://nebaz.ru|Beginner|VKontakte activity tracking
Regional OSINT (RU / GE / Global)|220vk.com|web|-|-|-|https://220vk.com|Beginner|VKontakte analysis and mutual friend tools
Regional OSINT (RU / GE / Global)|Georgian OSINT Arsenal|web|-|-|-|https://github.com/rawfilejson/awesome-osint-arsenal|Beginner|500+ verified Georgian (Sakartvelo) registries, portals and OSINT tools
OSINT Operating Systems|Kali Linux|web|-|-|-|https://www.kali.org|Beginner|Penetration testing distribution with 600+ tools preinstalled
OSINT Operating Systems|Parrot Security OS|web|-|-|-|https://www.parrotsec.org|Beginner|Debian-based security, pentesting and privacy distribution
OSINT Operating Systems|Tails OS|web|-|-|-|https://tails.net|Beginner|Amnesic live operating system routed entirely through Tor
OSINT Operating Systems|Whonix|web|-|-|-|https://www.whonix.org|Intermediate|VM-based OS pair built for strong anonymity via Tor
OSINT Operating Systems|BlackArch Linux|web|-|-|-|https://blackarch.org|Advanced|Arch-based distro with 2,800+ security tools
OSINT Operating Systems|Security Onion|web|-|-|-|https://securityonionsolutions.com|Intermediate|Free network security monitoring, threat hunting and SOC platform
OSINT Operating Systems|REMnux|web|-|-|-|https://remnux.org|Advanced|Linux toolkit for malware reverse engineering
OSINT Operating Systems|FLARE VM|web|-|-|-|https://github.com/mandiant/flare-vm|Advanced|Windows malware analysis environment
OSINT Operating Systems|CommandoVM|web|-|-|-|https://github.com/mandiant/commando-vm|Advanced|Windows penetration testing VM distribution
OSINT Operating Systems|CSI Linux|web|-|-|-|https://csilinux.com|Intermediate|OSINT and digital forensics focused Linux distribution
OSINT Operating Systems|Trace Labs OSINT VM|web|-|-|-|https://www.tracelabs.org|Beginner|Specialized OSINT VM for missing-persons investigations
OSINT Operating Systems|SIFT Workstation|web|-|-|-|https://digital-forensics.sans.org|Intermediate|SANS digital forensics and incident response workstation
OSINT Operating Systems|Qubes OS|web|-|-|-|https://www.qubes-os.org|Advanced|Security-oriented OS via Xen compartmentalization
Browser Extensions for OSINT|Search by Image|web|-|-|-|https://github.com/dessant/search-by-image|Beginner|Multi-engine reverse image search extension (Chrome / Firefox)
Browser Extensions for OSINT|Wappalyzer|web|-|-|-|https://www.wappalyzer.com|Beginner|Fingerprint a website's technology stack in the browser
Browser Extensions for OSINT|Shodan Extension|web|-|-|-|https://www.shodan.io|Beginner|View server and open-port info on any visited website
Browser Extensions for OSINT|Wayback Machine Extension|web|-|-|-|https://web.archive.org|Beginner|View archived snapshots of pages instantly
Browser Extensions for OSINT|EXIF Viewer|web|-|-|-|https://exifviewer.org|Beginner|Inspect image metadata directly in the browser
Browser Extensions for OSINT|User-Agent Switcher|web|-|-|-|https://mybrowseraddon.com/useragent-switcher.html|Beginner|Spoof browser and device identity
Browser Extensions for OSINT|FoxyProxy|web|-|-|-|https://getfoxyproxy.org|Beginner|Fast proxy switching for Burp Suite, ZAP and Tor
Browser Extensions for OSINT|Hunchly|web|-|-|-|https://hunch.ly|Intermediate|Browser extension that captures and organizes OSINT evidence
Browser Extensions for OSINT|SingleFile|web|-|-|-|https://github.com/gildas-lormeau/SingleFile|Beginner|Save a complete web page as a single self-contained HTML file
Browser Extensions for OSINT|Mitaka|mitaka|-|-|git clone https://github.com/ninoseki/mitaka.git|https://github.com/ninoseki/mitaka|Beginner|Browser extension to extract and pivot on IoCs from highlighted text
OSINT APIs & Developer Tools|Shodan API|web|-|-|-|https://developer.shodan.io|Intermediate|Programmatic IoT and internet device search API
OSINT APIs & Developer Tools|VirusTotal API|web|-|-|-|https://developers.virustotal.com|Intermediate|Programmatic file, URL and hash analysis API
OSINT APIs & Developer Tools|Hunter.io API|web|-|-|-|https://hunter.io/api|Beginner|Programmatic email discovery and verification API
OSINT APIs & Developer Tools|Have I Been Pwned API|web|-|-|-|https://haveibeenpwned.com/API|Beginner|Programmatic breach check API
OSINT APIs & Developer Tools|IPinfo API|web|-|-|-|https://ipinfo.io/developers|Beginner|IP geolocation and ASN enrichment API
OSINT APIs & Developer Tools|Censys API|web|-|-|-|https://search.censys.io/api|Intermediate|Programmatic internet scanning search API
OSINT APIs & Developer Tools|GitHub API|web|-|-|-|https://api.github.com|Beginner|Repository, commit and user metadata API
OSINT APIs & Developer Tools|urlscan.io API|web|-|-|-|https://urlscan.io/docs/api|Beginner|Automated URL scanning and screenshot API
OSINT APIs & Developer Tools|AbuseIPDB API|web|-|-|-|https://www.abuseipdb.com/api|Beginner|Programmatic IP reputation check and reporting API
OSINT APIs & Developer Tools|WhoisXML API|web|-|-|-|https://whoisxmlapi.com|Intermediate|Domain, DNS and WHOIS intelligence API
Platforms, Labs & CTFs|DVWA|dvwa|-|-|git clone https://github.com/digininja/DVWA.git|https://github.com/digininja/DVWA|Beginner|Damn Vulnerable Web App for local practice
Platforms, Labs & CTFs|OWASP Juice Shop|web|-|-|docker pull bkimminich/juice-shop|https://owasp.org/www-project-juice-shop/|Beginner|Deliberately insecure modern web app covering OWASP Top 10
Platforms, Labs & CTFs|OWASP WebGoat|web|-|-|docker pull webgoat/webgoat|https://owasp.org/www-project-webgoat/|Beginner|Deliberately insecure Java web app for AppSec training
Platforms, Labs & CTFs|PwnedHub|pwnedhub|-|-|git clone https://github.com/practisec/pwnedhub.git|https://github.com/practisec/pwnedhub|Intermediate|Intentionally vulnerable web app for hands-on AppSec training
Platforms, Labs & CTFs|TryHackMe|web|-|-|-|https://tryhackme.com|Beginner|Guided browser-based labs - the best starting point
Platforms, Labs & CTFs|Hack The Box|web|-|-|-|https://www.hackthebox.com|Intermediate|Realistic machines, challenges and Academy paths
Platforms, Labs & CTFs|OverTheWire|web|-|-|-|https://overthewire.org/wargames/|Beginner|Linux command-line wargames (start with Bandit)
Platforms, Labs & CTFs|PortSwigger Academy|web|-|-|-|https://portswigger.net/web-security|Beginner|Free, best-in-class web security training with interactive labs
Platforms, Labs & CTFs|picoCTF|web|-|-|-|https://picoctf.org|Beginner|Beginner-friendly CTF platform built by CMU
Platforms, Labs & CTFs|pwn.college|web|-|-|-|https://pwn.college|Beginner|Free college-level cybersecurity education from ASU
Platforms, Labs & CTFs|Root-Me|web|-|-|-|https://www.root-me.org|Intermediate|500+ security challenges and 100+ virtual labs
Platforms, Labs & CTFs|VulnHub|web|-|-|-|https://www.vulnhub.com|Intermediate|Free downloadable vulnerable VMs for offline practice
Platforms, Labs & CTFs|VulnYX|web|-|-|-|https://vulnyx.com|Intermediate|Online platform with vulnerable boxes
Platforms, Labs & CTFs|OffSec Proving Grounds|web|-|-|-|https://www.offsec.com/labs/proving-grounds/|Intermediate|OSCP-style self-paced practice labs
Platforms, Labs & CTFs|Metasploitable|web|-|-|-|https://docs.rapid7.com/metasploit/metasploitable-2/|Beginner|Intentionally vulnerable Linux VM for Metasploit practice
Platforms, Labs & CTFs|LetsDefend|web|-|-|-|https://letsdefend.io|Beginner|SOC analyst simulation and alert triage practice
Platforms, Labs & CTFs|CyberDefenders|web|-|-|-|https://cyberdefenders.org|Intermediate|Blue-team labs: DFIR, SOC and threat hunting
Platforms, Labs & CTFs|Immersive Labs|web|-|-|-|https://www.immersivelabs.com|Intermediate|Hands-on cyber skills platform with labs
Platforms, Labs & CTFs|Cybrary|web|-|-|-|https://www.cybrary.it|Beginner|Free and paid cybersecurity courses
Platforms, Labs & CTFs|Hacker101|web|-|-|-|https://www.hacker101.com|Beginner|Free HackerOne course library and companion CTF
Platforms, Labs & CTFs|PentesterLab|web|-|-|-|https://pentesterlab.com|Intermediate|Hands-on web-application pentesting training
Platforms, Labs & CTFs|BugBountyHunter|web|-|-|-|https://bugbountyhunter.com|Intermediate|Web hacking training and labs
Platforms, Labs & CTFs|CTFtime|web|-|-|-|https://ctftime.org|Beginner|Calendar and rankings for Capture The Flag competitions
Platforms, Labs & CTFs|Trace Labs|web|-|-|-|https://www.tracelabs.org|Intermediate|OSINT capture-the-flag events in support of missing-persons cases
Bug Bounty Platforms|HackerOne|web|-|-|-|https://hackerone.com|Intermediate|Largest bug-bounty platform — public and private programs
Bug Bounty Platforms|Bugcrowd|web|-|-|-|https://www.bugcrowd.com|Intermediate|Crowdsourced security and bug-bounty platform
Bug Bounty Platforms|Intigriti|web|-|-|-|https://www.intigriti.com|Intermediate|European bug-bounty platform with fast triage
Bug Bounty Platforms|YesWeHack|web|-|-|-|https://www.yeswehack.com|Intermediate|European bug-bounty and VDP platform
Bug Bounty Platforms|Bugbase|web|-|-|-|https://www.bugbase.ai|Intermediate|Indian-origin bug-bounty and vulnerability disclosure platform
Bug Bounty Platforms|Immunefi|web|-|-|-|https://immunefi.com|Intermediate|Web3 and crypto-focused bug bounty platform
Bug Bounty Platforms|HackTrophy|web|-|-|-|https://hacktrophy.com|Intermediate|European bug-bounty platform
Bug Bounty Platforms|Open Bug Bounty|web|-|-|-|https://www.openbugbounty.org|Beginner|Free coordinated-disclosure platform
Bug Bounty Platforms|Disclose.io|web|-|-|-|https://disclose.io|Beginner|Standardized vulnerability-disclosure terms and resources
Bug Bounty Platforms|Chaos (ProjectDiscovery)|web|-|-|-|https://chaos.projectdiscovery.io|Beginner|Free public bug-bounty program asset list
Bug Bounty Platforms|Synack|web|-|-|-|https://www.synack.com|Advanced|Crowdsourced, vetted-researcher pentesting platform
Bug Bounty Platforms|Zerodium|web|-|-|-|https://zerodium.com|Advanced|Commercial zero-day acquisition platform
Learning Resources & Repos|Linux for OSINT (cipher387)|linux-for-osint|-|-|git clone https://github.com/cipher387/linux-for-OSINT-21-days.git|https://github.com/cipher387/linux-for-OSINT-21-days|Beginner|Free 21-day course on using Linux for OSINT work
Learning Resources & Repos|Python for OSINT (cipher387)|python-for-osint|-|-|git clone https://github.com/cipher387/python-for-OSINT-21-days.git|https://github.com/cipher387/python-for-OSINT-21-days|Beginner|Free 21-day course on using Python for OSINT work
Learning Resources & Repos|IppSec.rocks|web|-|-|-|https://ippsec.rocks|Beginner|Searchable index of Hack The Box walkthrough videos
Learning Resources & Repos|0xdf hacks stuff|web|-|-|-|https://0xdf.gitlab.io|Intermediate|Detailed HTB and pentesting writeups
Learning Resources & Repos|Netlas Cookbook|web|-|-|-|https://academy.netlas.io|Beginner|Free OSINT automation cookbook
Learning Resources & Repos|IntelTechniques|web|-|-|-|https://inteltechniques.com|Intermediate|Michael Bazzell's OSINT tools, books and podcast
Learning Resources & Repos|Bellingcat Investigation Toolkit|web|-|-|-|https://github.com/bellingcat/toolkit|Beginner|Curated open-source investigation tools and guides
Learning Resources & Repos|OSINT Curious Project|web|-|-|-|https://osintcurio.us|Beginner|OSINT community blog, podcast and training resources
Learning Resources & Repos|Sector035 Week in OSINT|web|-|-|-|https://sector035.nl|Beginner|Weekly newsletter rounding up new OSINT tools
Learning Resources & Repos|OSINT Dojo|web|-|-|-|https://osintdojo.com|Beginner|OSINT training platform and challenges
Learning Resources & Repos|GIJN|web|-|-|-|https://gijn.org|Beginner|Global Investigative Journalism Network resources
Learning Resources & Repos|redteam.to|web|-|-|-|https://redteam.to|Intermediate|Searchable directory of 4,500+ offensive-security tools
Learning Resources & Repos|Awesome OSINT (jivoi)|web|-|-|-|https://github.com/jivoi/awesome-osint|Beginner|Community-curated list of OSINT tools and resources
Learning Resources & Repos|Awesome Pentest (enaqx)|web|-|-|-|https://github.com/enaqx/awesome-pentest|Beginner|Curated list of penetration-testing resources
Learning Resources & Repos|Awesome Malware Analysis|web|-|-|-|https://github.com/rshipp/awesome-malware-analysis|Intermediate|Curated list of malware-analysis tools and resources
Learning Resources & Repos|Awesome Incident Response|web|-|-|-|https://github.com/meirwah/awesome-incident-response|Intermediate|Curated list of incident-response tools and resources
Learning Resources & Repos|osint_stuff_tool_collection|web|-|-|-|https://github.com/cipher387/osint_stuff_tool_collection|Beginner|Large curated collection of niche OSINT tools and links
Learning Resources & Repos|Awesome-OSINT-For-Everything|web|-|-|-|https://github.com/Astrosp/Awesome-OSINT-For-Everything|Beginner|Curated OSINT resource list covering many domains
Learning Resources & Repos|sinwindie/OSINT|web|-|-|-|https://github.com/sinwindie/OSINT|Beginner|Curated list of OSINT tools organized by category
Learning Resources & Repos|dark-web-osint-tools|web|-|-|-|https://github.com/apurvsinghgautam/dark-web-osint-tools|Intermediate|Curated list of dark-web OSINT tools and resources
DB
}

# ----------------------------------------------------------------------------
# Helpers & UI Primitives
# ----------------------------------------------------------------------------
have()  { command -v "$1" >/dev/null 2>&1; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

term_width() {
  local w
  w=$(tput cols 2>/dev/null || echo 100)
  [ "$w" -lt 80 ] && w=80
  [ "$w" -gt 120 ] && w=120
  echo "$w"
}

hr() {
  local w=$(( $(term_width) - 4 ))
  printf '  %s' "$DARK"
  printf '─%.0s' $(seq 1 "$w")
  printf '%s\n' "$N"
}

pause() {
  echo
  printf '  %sPress [Enter] to continue...%s' "$GR" "$N"
  read -r _ || true
}

confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  local a
  printf '  %s?%s %s %s[y/N]%s ' "$C" "$N" "$1" "$GR" "$N"
  read -r a || return 1
  case "$a" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

priv() {
  if [ "$(id -u)" -eq 0 ]; then "$@"
  elif have sudo; then sudo "$@"
  else printf '  %s✘ Need root or sudo to run: %s%s\n' "$R" "$*" "$N"; return 1; fi
}

open_url() {
  if   have xdg-open;     then xdg-open "$1" >/dev/null 2>&1 &
  elif have open;         then open "$1"
  elif have wslview;      then wslview "$1"
  elif have explorer.exe; then explorer.exe "$1" >/dev/null 2>&1 &
  else printf '  %s↗ Open this link:%s %s\n' "$C" "$N" "$1"; fi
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

cat_icon() {
  case "$1" in
    *"Username"*)     printf '👤' ;;
    *"Email"*)        printf '📧' ;;
    *"Phone"*)        printf '📱' ;;
    *"Domain"*)       printf '🌐' ;;
    *"Scanning"*)     printf '📡' ;;
    *"Bug Bounty"*)   printf '🐞' ;;
    *"Geolocation"*)  printf '🗺️' ;;
    *"Image"*)        printf '🖼️' ;;
    *"Facial"*)       printf '👁️' ;;
    *"Social Media"*) printf '💬' ;;
    *"Telegram"*)     printf '✈️' ;;
    *"Breach"*)       printf '💥' ;;
    *"Transparency"*) printf '📂' ;;
    *"Dark Web"*)     printf '🕶️' ;;
    *"Vulnerability"*)printf '🛡️' ;;
    *"Web App"*)      printf '🕸️' ;;
    *"Network"*)      printf '🔌' ;;
    *"Password"*)     printf '🔑' ;;
    *"Wireless"*)     printf '📶' ;;
    *"Red Team"*)     printf '⚔️' ;;
    *"Social Eng"*)   printf '🎭' ;;
    *"Forensics"*)    printf '🔬' ;;
    *"Reverse"*)      printf '🧬' ;;
    *"Blue Team"*)    printf '🏰' ;;
    *"Hardening"*)    printf '🔒' ;;
    *"Cloud"*)        printf '☁️' ;;
    *"Crypto"*)       printf '🔐' ;;
    *"Steganography"*)printf '🧩' ;;
    *"Mobile"*)       printf '📲' ;;
    *"Blockchain"*)   printf '⛓️' ;;
    *"Financial"*)    printf '💰' ;;
    *"Hardware"*)     printf '🔧' ;;
    *"AI-Powered"*)   printf '🤖' ;;
    *"Google Dork"*)  printf '🔍' ;;
    *"IP Tracking"*)  printf '📍' ;;
    *"Frameworks"*)   printf '🧰' ;;
    *"Threat Intel"*) printf '🛰️' ;;
    *"Regional"*)     printf '🌍' ;;
    *"Operating"*)    printf '🖥️' ;;
    *"Browser"*)      printf '🧩' ;;
    *"APIs"*)         printf '🔌' ;;
    *"Platforms"*)    printf '🎓' ;;
    *"Bounty Plat"*)  printf '🎯' ;;
    *"Learning"*)     printf '📚' ;;
    *)                printf '⚡' ;;
  esac
}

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

status_badge() {
  check_installed "$1"
  case $? in
    0) printf '%s● READY%s' "$G$B" "$N" ;;
    2) printf '%s◆ WEB  %s' "$M$B" "$N" ;;
    *) printf '%s○ MISS %s' "$R$B" "$N" ;;
  esac
}

status_dot() {
  check_installed "$1"
  case $? in
    0) printf '%s●%s' "$G" "$N" ;;
    2) printf '%s◆%s' "$M" "$N" ;;
    *) printf '%s○%s' "$DARK" "$N" ;;
  esac
}

level_badge() {
  case "$1" in
    Beginner)     printf '%s%-12s%s' "$G" "Beginner" "$N" ;;
    Intermediate) printf '%s%-12s%s' "$Y" "Intermediate" "$N" ;;
    *)            printf '%s%-12s%s' "$R" "Advanced" "$N" ;;
  esac
}

progress_bar() {
  local ok=$1 tot=$2 width=10 filled empty pct col
  [ "$tot" -eq 0 ] && tot=1
  filled=$(( ok * width / tot ))
  empty=$(( width - filled ))
  pct=$(( ok * 100 / tot ))

  if [ "$pct" -ge 75 ]; then col="$G"
  elif [ "$pct" -ge 30 ]; then col="$C"
  elif [ "$pct" -gt 0 ]; then col="$Y"
  else col="$DARK"; fi

  printf '%s' "$col"
  [ "$filled" -gt 0 ] && printf '▰%.0s' $(seq 1 "$filled")
  printf '%s' "$DARK"
  [ "$empty" -gt 0 ] && printf '▱%.0s' $(seq 1 "$empty")
  printf '%s' "$N"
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
  [ "${T_BIN[$i]}" = "web" ] && { echo "Online resource (opens in browser)"; return; }
  [ "${T_APT[$i]}"  != "-" ] && out="apt: ${T_APT[$i]}   "
  [ "${T_BREW[$i]}" != "-" ] && out="${out}brew: ${T_BREW[$i]}   "
  [ "${T_ALT[$i]}"  != "-" ] && out="${out}alt: ${T_ALT[$i]}"
  [ -z "$out" ] && out="Manual install (see website)"
  echo "$out"
}

install_tool() {
  local i=$1 name="${T_NAME[$i]}" a="${T_APT[$i]}" br="${T_BREW[$i]}" al="${T_ALT[$i]}" u="${T_URL[$i]}"
  if [ "${T_BIN[$i]}" = "web" ]; then open_url "$u"; return 0; fi
  if check_installed "${T_BIN[$i]}"; then
    printf '  %s✔ %s is already installed.%s\n' "$G" "$name" "$N"
    return 0
  fi

  if have apt-get && [ "$a" != "-" ]; then
    if [ "$APT_UPDATED" -eq 0 ]; then
      printf '  %s↻ Updating apt package index...%s\n' "$C" "$N"
      priv apt-get update && APT_UPDATED=1
    fi
    printf '  %s➜ apt-get install -y %s%s\n' "$C" "$a" "$N"
    priv apt-get install -y "$a" && return 0
  elif have brew && [ "$br" != "-" ]; then
    printf '  %s➜ brew install %s%s\n' "$C" "$br" "$N"
    brew install "$br" && return 0
  fi

  if [ "$al" != "-" ]; then
    case "$al" in
      pipx\ *)  have pipx  || printf '  %s! pipx required:%s sudo apt install pipx && pipx ensurepath\n' "$Y" "$N" ;;
      go\ *)    have go    || printf '  %s! Go required:%s sudo apt install golang\n' "$Y" "$N" ;;
      cargo\ *) have cargo || printf '  %s! Rust required:%s https://rustup.rs\n' "$Y" "$N" ;;
      gem\ *)   have gem   || printf '  %s! Ruby required:%s sudo apt install ruby\n' "$Y" "$N" ;;
    esac
    printf '  %s➜ %s%s\n' "$C" "$al" "$N"
    if eval "$al"; then
      printf '  %sℹ Ensure ~/.local/bin, ~/go/bin, and ~/.cargo/bin are in your PATH.%s\n' "$GR" "$N"
      return 0
    fi
  fi
  printf '  %s✘ No automatic installer available for %s on this OS.%s\n' "$R" "$name" "$N"
  printf '  %s↗ Docs / Manual install:%s %s\n' "$C" "$N" "$u"
  return 1
}

install_missing() {
  local missing=() i
  for i in "$@"; do
    [ "${T_BIN[$i]}" = "web" ] && continue
    check_installed "${T_BIN[$i]}" || missing+=("$i")
  done
  if [ ${#missing[@]} -eq 0 ]; then
    printf '  %s✔ Nothing to install — everything in this list is ready.%s\n' "$G" "$N"
    return
  fi
  printf '\n  %sBatch Install Queue (%d tools):%s\n' "$B" "${#missing[@]}" "$N"
  for i in "${missing[@]}"; do
    printf '    %s•%s %s\n' "$C" "$N" "${T_NAME[$i]}"
  done
  echo
  confirm "Proceed with installation?" || return
  local ok=0 fail=0
  for i in "${missing[@]}"; do
    echo
    printf '  %s━━ Installing %s ━━%s\n' "$C" "${T_NAME[$i]}" "$N"
    if install_tool "$i"; then ok=$((ok+1)); else fail=$((fail+1)); fi
  done
  echo
  printf '  %sSummary:%s %s%d installed%s, %s%d manual/failed%s\n' "$B" "$N" "$G" "$ok" "$N" "$Y" "$fail" "$N"
}

run_tool() {
  local i=$1 spec="${T_BIN[$i]}" b found=""
  if [ "$spec" = "web" ]; then
    printf '  %s↗ Opening %s in browser...%s\n' "$M" "${T_URL[$i]}" "$N"
    open_url "${T_URL[$i]}"
    return
  fi
  local IFS=','
  for b in $spec; do
    case "$b" in py:*|/*) ;; *) if have "$b"; then found="$b"; break; fi ;; esac
  done
  if [ -z "$found" ]; then
    printf '  %s✘ Not installed locally. Press [i] to install or [o] to open website.%s\n' "$R" "$N"
    return
  fi
  case " $GUI_TOOLS " in
    *" $found "*)
      printf '  %s🚀 Launching %s...%s\n' "$G" "$found" "$N"
      nohup "$found" >/dev/null 2>&1 &
      ;;
    *)
      printf '  %sShowing: %s --help  (press q to exit pager)%s\n\n' "$GR" "$found" "$N"
      "$found" --help 2>&1 | ${PAGER:-less}
      ;;
  esac
}

# ----------------------------------------------------------------------------
# UI Views
# ----------------------------------------------------------------------------
banner() {
  [ -t 1 ] && clear 2>/dev/null
  printf '\n'
  printf '  %s▄█████╗ ██╗   ██╗██████╗ ███████╗██████╗ %s████████╗ ██████╗  ██████╗ ██╗     ██╗  ██╗██╗████████╗%s\n' "$C$B" "$W$B" "$N"
  printf '  %s██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗%s╚══██╔══╝██╔═══██╗██╔═══██╗██║     ██║ ██╔╝██║╚══██╔══╝%s\n' "$C$B" "$W$B" "$N"
  printf '  %s██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝%s   ██║   ██║   ██║██║   ██║██║     █████╔╝ ██║   ██║   %s\n' "$C2$B" "$W$B" "$N"
  printf '  %s╚█████╗   ╚██╔╝  ██████╔╝███████╗██║  ██║%s   ██║   ╚██████╔╝╚██████╔╝███████╗██║  ██╗██║   ██║   %s\n' "$C2$B" "$GR" "$N"
  printf '  %s ╚════╝    ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝%s   ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═╝   ╚═╝   %s\n' "$DARK" "$DARK" "$N"
  printf '  %s───────────────────────────────────────────────────────────────────────────────────────────────%s\n' "$DARK" "$N"
  printf '  %s  v%s  %s•%s  Security & OSINT Command Center  %s•%s  %s%d%s Tools  %s•%s  %s%d%s Categories\n\n' \
    "$C$B" "$VERSION" "$DARK" "$N" "$DARK" "$N" "$W$B" "$TOTAL" "$N" "$DARK" "$N" "$W$B" "${#CATS[@]}" "$N"
}

prompt_bar() {
  local items="$1"
  hr
  printf '  %s\n\n' "$items"
  printf '  %s❯%s ' "$C$B" "$N"
}

key_hint() {
  printf '%s[%s]%s %s' "$C$B" "$1" "$N" "$2"
}

tool_menu() {
  local i=$1 ch
  while true; do
    banner
    local w=$(( $(term_width) - 4 ))

    printf '  %s╭' "$C2"; printf '─%.0s' $(seq 1 "$w"); printf '╮%s\n' "$N"
    printf '  %s│%s  %s%-38s%s   %s   %s\n' \
      "$C2" "$N" "$B$W" "${T_NAME[$i]:0:38}" "$N" "$(status_badge "${T_BIN[$i]}")" "$(level_badge "${T_LVL[$i]}")"
    printf '  %s├' "$C2"; printf '─%.0s' $(seq 1 "$w"); printf '┤%s\n' "$N"

    printf '  %s│%s  %sCategory :%s %s %s\n' "$C2" "$N" "$C" "$N" "$(cat_icon "${T_CAT[$i]}")" "${T_CAT[$i]}"
    printf '  %s│%s  %sCommand  :%s %s%s%s\n' "$C2" "$N" "$C" "$N" "$W" "${T_BIN[$i]}" "$N"
    printf '  %s│%s  %sSummary  :%s %s\n' "$C2" "$N" "$C" "$N" "${T_DESC[$i]}"
    printf '  %s│%s  %sWebsite  :%s %s%s%s\n' "$C2" "$N" "$C" "$N" "$C2" "${T_URL[$i]}" "$N"
    printf '  %s│%s  %sInstall  :%s %s%s%s\n' "$C2" "$N" "$C" "$N" "$GR" "$(install_hint "$i")" "$N"
    printf '  %s╰' "$C2"; printf '─%.0s' $(seq 1 "$w"); printf '╯%s\n\n' "$N"

    prompt_bar "$(key_hint i Install)   $(key_hint r "Run / Open")   $(key_hint m "Man Page")   $(key_hint o Website)   $(key_hint b Back)"
    read -r ch || return
    case "$ch" in
      i|I) install_tool "$i"; pause ;;
      r|R) run_tool "$i"; pause ;;
      m|M)
        local f="${T_BIN[$i]%%,*}"
        if have man && man "$f" 2>/dev/null; then :
        else printf '  %sNo manual entry found for %s.%s\n' "$Y" "$f" "$N"; pause; fi
        ;;
      o|O) open_url "${T_URL[$i]}"; pause ;;
      b|B|q|Q) return ;;
    esac
  done
}

tool_list_menu() {
  local title="$1"; shift
  local idxs=("$@")
  local total_items=${#idxs[@]}
  local page=0
  local per_page=18
  local ch

  while true; do
    banner
    local w=$(term_width)
    local desc_w=$(( w - 62 ))
    [ "$desc_w" -lt 20 ] && desc_w=20

    local total_pages=$(( (total_items + per_page - 1) / per_page ))
    [ "$total_pages" -eq 0 ] && total_pages=1
    local start=$(( page * per_page ))
    local end=$(( start + per_page ))
    [ "$end" -gt "$total_items" ] && end=$total_items

    printf '  %s%s%s  %s(%d–%d of %d)%s     %s●%s Ready  %s◆%s Web  %s○%s Missing\n\n' \
      "$B$W" "$title" "$N" "$GR" "$((start + 1))" "$end" "$total_items" "$N" \
      "$G" "$N" "$M" "$N" "$DARK" "$N"

    printf '  %s  #    ST  %-26s %-12s %s%s\n' "$GR" "TOOL" "LEVEL" "DESCRIPTION" "$N"
    hr

    local idx_pos i num row_bg
    for ((idx_pos=start; idx_pos<end; idx_pos++)); do
      i=${idxs[$idx_pos]}
      num=$((idx_pos + 1))
      if (( idx_pos % 2 == 1 )); then row_bg="$ZEBRA"; else row_bg=""; fi

      printf '  %s%s%3d%s%s  %s  %s%s%-26s%s %s%s %s%s%s%s\n' \
        "$row_bg" "$C$B" "$num" "$N" "$row_bg" \
        "$(status_dot "${T_BIN[$i]}")" \
        "$row_bg" "$W" "${T_NAME[$i]:0:26}" "$N" \
        "$row_bg" "$(level_badge "${T_LVL[$i]}")" \
        "$row_bg" "$GR" "${T_DESC[$i]:0:$desc_w}" "$N"
    done
    echo

    local nav="$(key_hint "#" Details)   $(key_hint i "Install Missing")"
    [ "$total_pages" -gt 1 ] && nav="$nav   $(key_hint n "Next Page")   $(key_hint p "Prev Page")"
    nav="$nav   $(key_hint b Back)"

    prompt_bar "$nav"
    read -r ch || return
    case "$ch" in
      b|B|q|Q) return ;;
      i|I) install_missing "${idxs[@]}"; pause ;;
      n|N) [ $((page + 1)) -lt "$total_pages" ] && page=$((page + 1)) ;;
      p|P) [ "$page" -gt 0 ] && page=$((page - 1)) ;;
      ""|*[!0-9]*) ;;
      *)
        if [ "$ch" -ge 1 ] && [ "$ch" -le "$total_items" ]; then
          tool_menu "${idxs[$((ch - 1))]}"
        fi
        ;;
    esac
  done
}

search_menu() {
  if have gum && [ -t 0 ] && [ -t 1 ]; then
    local choice idx
    choice=$(
      for ((idx=0; idx<TOTAL; idx++)); do
        printf '%3d | %-26s | %-28s | %s\n' "$idx" "${T_NAME[$idx]}" "${T_CAT[$idx]}" "${T_DESC[$idx]}"
      done | gum filter --placeholder "Type to fuzzy-search $TOTAL tools..." --height 20
    ) || return
    idx=$(printf '%s' "$choice" | awk -F'|' '{gsub(/ /,"",$1); print $1}')
    [ -n "$idx" ] && tool_menu "$idx"
    return
  fi

  local term t hits=() i hay
  printf '  %s🔎 Search tool, keyword, or category:%s ' "$C" "$N"
  read -r term || return
  [ -z "$term" ] && return
  t=$(lower "$term")
  for ((i=0; i<TOTAL; i++)); do
    hay=$(lower "${T_NAME[$i]} ${T_CAT[$i]} ${T_DESC[$i]}")
    case "$hay" in *"$t"*) hits+=("$i") ;; esac
  done
  if [ ${#hits[@]} -eq 0 ]; then
    printf '  %sNo matches found for "%s".%s\n' "$Y" "$term" "$N"
    pause
  else
    tool_list_menu "Search Results: '$term'" "${hits[@]}"
  fi
}

show_path() {
  banner
  printf '  %s%sCYBERSECURITY LEARNING ROADMAP%s  %s(Full guide in docs/GUIDE.md)%s\n\n' "$B" "$W" "$N" "$GR" "$N"

  local stages=(
    "$G|Stage 0|Foundations & Lab|Mindset, ethics, legal rules, home lab setup (Kali VM + vulnerable targets)"
    "$G|Stage 1|Core Networking|Linux CLI, TCP/IP, DNS, HTTP, TLS, Bash/Python  •  dig, curl, nmap, wireshark"
    "$C|Stage 2|Security Basics|Cryptography, auth flows, OWASP Top 10, CVE/CVSS scoring, MITRE ATT&CK"
    "$Y|Stage 3|Offensive Ops  |Recon -> Scan -> Enumerate -> Exploit -> Report  •  burp, sqlmap, hydra, msf"
    "$Y|Stage 4|Defensive / SOC|Log analysis, IDS/IPS, hardening, incident response  •  suricata, zeek, lynis"
    "$R|Stage 5|Specialization |AppSec, Cloud Security, Malware RE, DFIR, or GRC"
    "$M|Stage 6|Mastery & Pro  |Vulnerability research, CVEs, bug bounties, advanced certs, mentoring"
  )

  local s col stg name desc
  for s in "${stages[@]}"; do
    IFS='|' read -r col stg name desc <<< "$s"
    printf '  %s╭─ %s%s%s %s(%s)%s\n' "$DARK" "$col$B" "$stg" "$N" "$W$B" "$name" "$N"
    printf '  %s╰─%s %s\n\n' "$DARK" "$N" "$desc"
  done
  pause
}

system_check() {
  banner
  local i rc ok=0 miss=0 web=0
  for ((i=0; i<TOTAL; i++)); do
    check_installed "${T_BIN[$i]}"; rc=$?
    case $rc in 0) ok=$((ok+1));; 2) web=$((web+1));; *) miss=$((miss+1));; esac
  done
  local local_tot=$((ok + miss))
  local pkg_mgrs
  pkg_mgrs=$(for p in apt-get brew pipx go cargo gem docker; do have "$p" && printf '%s ' "$p"; done)
  [ -z "$pkg_mgrs" ] && pkg_mgrs="none detected"

  printf '  %s%sENVIRONMENT & READINESS DIAGNOSTICS%s\n\n' "$B" "$W" "$N"
  printf '  %sPlatform        :%s %s (%s)\n' "$C" "$N" "$(uname -s)" "$(uname -m)"
  printf '  %sPackage Helpers :%s %s\n' "$C" "$N" "$pkg_mgrs"
  printf '  %sLocal Coverage  :%s %s  %s%d / %d installed%s\n' \
    "$C" "$N" "$(progress_bar "$ok" "$local_tot")" "$G" "$ok" "$local_tot" "$N"
  printf '  %sWeb Resources   :%s %s%d browser tools%s\n' "$C" "$N" "$M" "$web" "$N"
  printf '  %sMissing Local   :%s %s%d tools available to install%s\n\n' "$C" "$N" "$Y" "$miss" "$N"
  printf '  %s💡 Tip: Press [p] on the main menu to install the 15-tool beginner starter pack.%s\n' "$GR" "$N"
  pause
}

starter_pack() {
  local idxs=() n i
  for n in $STARTER_PACK; do i=$(find_idx "$n") && idxs+=("$i"); done
  printf '\n  %sEssential Starter Pack:%s %s\n' "$C$B" "$N" "$STARTER_PACK"
  install_missing "${idxs[@]}"
}

main_menu() {
  local ch i c idx tot ok rc
  local cat_tot=() cat_ok=()
  local page=0
  local per_page=22

  # Pre-compute counts once at startup
  local global_ok=0 global_local=0 global_web=0
  for c in "${CATS[@]}"; do
    tot=0; ok=0
    for idx in $(cat_indices "$c"); do
      tot=$((tot+1))
      check_installed "${T_BIN[$idx]}"; rc=$?
      if [ "$rc" -eq 0 ]; then
        ok=$((ok+1)); global_ok=$((global_ok+1)); global_local=$((global_local+1))
      elif [ "$rc" -eq 2 ]; then
        ok=$((ok+1)); global_web=$((global_web+1))
      else
        global_local=$((global_local+1))
      fi
    done
    cat_tot+=("$tot")
    cat_ok+=("$ok")
  done

  while true; do
    banner

    local num_cats=${#CATS[@]}
    local total_pages=$(( (num_cats + per_page - 1) / per_page ))
    local start=$(( page * per_page ))
    local end=$(( start + per_page ))
    [ "$end" -gt "$num_cats" ] && end=$num_cats

    # Status Pill Bar
    printf '  %s● LOCAL READY:%s %s%d/%d%s   %s◆ WEB INTEL:%s %s%d%s   %s○ MISSING:%s %s%d%s   %s│   Page %d/%d%s\n\n' \
      "$G" "$N" "$W$B" "$global_ok" "$global_local" "$N" \
      "$M" "$N" "$W$B" "$global_web" "$N" \
      "$R" "$N" "$W$B" "$((global_local - global_ok))" "$N" \
      "$GR" "$((page + 1))" "$total_pages" "$N"

    # Table Header
    printf '  %s    #   CATEGORY                                     READINESS        READY%s\n' "$GR" "$N"
    hr

    # Clean Single-Column List with Tree Connectors
    local branch icon pct
    for ((i=start; i<end; i++)); do
      c="${CATS[$i]}"
      icon=$(cat_icon "$c")
      pct=$(( cat_ok[i] * 100 / (cat_tot[i] > 0 ? cat_tot[i] : 1) ))

      if [ "$i" -eq $((end - 1)) ]; then
        branch="└─"
      else
        branch="├─"
      fi

      printf '  %s%s%s %s%2d)%s %s  %-40s %s  %s%2d/%-2d%s %s(%3d%%)%s\n' \
        "$DARK" "$branch" "$N" \
        "$C$B" "$((i + 1))" "$N" \
        "$icon" \
        "${c:0:40}" \
        "$(progress_bar "${cat_ok[$i]}" "${cat_tot[$i]}")" \
        "$W" "${cat_ok[$i]}" "${cat_tot[$i]}" "$N" \
        "$GR" "$pct" "$N"
    done
    echo

    local nav="$(key_hint "1-$num_cats" Open)  $(key_hint s Search)  $(key_hint a "All Tools")  $(key_hint p "Starter Pack")"
    [ "$total_pages" -gt 1 ] && nav="$nav  $(key_hint n Next)  $(key_hint b Prev)"
    nav="$nav  $(key_hint g Path)  $(key_hint c Check)  $(key_hint q Quit)"

    prompt_bar "$nav"
    read -r ch || { echo; return; }
    case "$ch" in
      q|Q) printf '\n  %sStay legal, stay curious.%s\n\n' "$C" "$N"; return ;;
      s|S) search_menu ;;
      a|A) tool_list_menu "All Catalog Tools" $(seq 0 $((TOTAL - 1))) ;;
      p|P) starter_pack; pause ;;
      g|G) show_path ;;
      c|C) system_check ;;
      n|N) [ $((page + 1)) -lt "$total_pages" ] && page=$((page + 1)) ;;
      b|B) [ "$page" -gt 0 ] && page=$((page - 1)) ;;
      h|H) banner; usage; pause ;;
      ""|*[!0-9]*) ;;
      *)
        if [ "$ch" -ge 1 ] && [ "$ch" -le "$num_cats" ]; then
          c="${CATS[$((ch - 1))]}"
          tool_list_menu "$c" $(cat_indices "$c")
        fi
        ;;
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
  ${B}${W}CyberToolkit $VERSION${N}

  ${C}Usage:${N} ./run.sh [option]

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

  ${GR}Use only on systems you own or have written permission to test.${N}
EOF
}

require_ack() {
  [ -f "$ACK_FILE" ] && return 0
  banner
  local w=$(( $(term_width) - 4 ))
  printf '  %s╭' "$Y"; printf '─%.0s' $(seq 1 "$w"); printf '╮%s\n' "$N"
  printf '  %s│%s  %s⚠️  AUTHORIZED USE ONLY%s\n' "$Y" "$N" "$Y$B" "$N"
  printf '  %s├' "$Y"; printf '─%.0s' $(seq 1 "$w"); printf '┤%s\n' "$N"
  printf '  %s│%s  These tools can disrupt systems and break laws if misused.\n' "$Y" "$N"
  printf '  %s│%s  By continuing, you confirm you will only test systems you own\n' "$Y" "$N"
  printf '  %s│%s  or have explicit written permission to test.\n' "$Y" "$N"
  printf '  %s╰' "$Y"; printf '─%.0s' $(seq 1 "$w"); printf '╯%s\n\n' "$N"

  if [ ! -t 0 ]; then echo "  Run ./run.sh once in a terminal to accept this notice."; exit 1; fi
  local a
  printf '  Type %sI AGREE%s to continue: ' "$W$B" "$N"
  read -r a
  [ "$a" = "I AGREE" ] || { printf '  %sExiting.%s\n' "$R" "$N"; exit 1; }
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
      printf '  %sℹ Windows shell detected: browsing works, installs require WSL2.%s\n' "$Y" "$N" ;;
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