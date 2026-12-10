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

VERSION="1.1.0"

# Sleek 5-row block-art heading: CYBERTOOLKIT (69 columns wide)
LOGO_WIDTH=69
LOGO=(
'▄███▄ █   █ ████▄ █████ ████▄ █████ ▄███▄ ▄███▄ █     █   █ ███ █████'
'█   ▀ ▀█ █▀ █   █ █     █   █   █   █   █ █   █ █     █ ▄█▀  █    █  '
'█      ▀█▀  ████  ████  ████▀   █   █   █ █   █ █     ███    █    █  '
'█   ▄   █   █   █ █     █  █▄   █   █   █ █   █ █     █ ▀█▄  █    █  '
'▀███▀   █   ████▀ █████ █   █   █   ▀███▀ ▀███▀ █████ █   █ ███   █  '
)

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/cybertoolkit"
ACK_FILE="$CONFIG_DIR/accepted"
ASSUME_YES=0
APT_UPDATED=0
GUI_TOOLS="wireshark burpsuite zaproxy ghidra ghidraRun autopsy cutter maltego bloodhound veracrypt keepassxc onionshare bleachbit"
STARTER_PACK="nmap tshark tcpdump whois dig curl nikto gobuster sqlmap john hashcat gpg openssl lynis exiftool ufw"

# ----------------------------------------------------------------------------
# Theme & Colors (256-color cyber palette with 8-color / no-color fallbacks)
# ----------------------------------------------------------------------------
TERM_COLORS=0
if [ -t 1 ] && command -v tput >/dev/null 2>&1; then
  TERM_COLORS=$(tput colors 2>/dev/null || echo 0)
fi

if [ "$TERM_COLORS" -ge 256 ]; then
  B=$'\033[1m';          D=$'\033[2m';          N=$'\033[0m'
  U=$'\033[4m'
  R=$'\033[38;5;203m'    # coral red
  G=$'\033[38;5;84m'     # neon mint
  Y=$'\033[38;5;221m'    # warm amber
  C=$'\033[38;5;51m'     # electric cyan
  M=$'\033[38;5;177m'    # neon lavender
  W=$'\033[38;5;255m'    # bright white
  S=$'\033[38;5;242m'    # slate gray (borders / dividers)
  K=$'\033[38;5;236m'    # subtle muted dark
  LOGO_GRAD=($'\033[38;5;51m' $'\033[38;5;45m' $'\033[38;5;39m' $'\033[38;5;75m' $'\033[38;5;141m')
elif [ "$TERM_COLORS" -ge 8 ]; then
  B=$'\033[1m';          D=$'\033[2m';          N=$'\033[0m'
  U=$'\033[4m'
  R=$'\033[31m';         G=$'\033[32m';         Y=$'\033[33m'
  C=$'\033[36m';         M=$'\033[35m';         W=$'\033[97m'
  S=$'\033[90m';         K=$'\033[90m'
  LOGO_GRAD=("$C" "$C" "$C" "$M" "$M")
else
  B=""; D=""; N=""; U=""; R=""; G=""; Y=""; C=""; M=""; W=""; S=""; K=""
  LOGO_GRAD=("" "" "" "" "")
fi

# ----------------------------------------------------------------------------
# TOOL DATABASE (Combined & Deduplicated)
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
Recon & OSINT|Hunter.io|web|-|-|-|https://hunter.io|Beginner|Find and verify professional email address formats for a domain
Recon & OSINT|EmailRep|web|-|-|-|https://emailrep.io|Beginner|Check an email address's public reputation and exposure
Recon & OSINT|holehe|holehe|-|-|pipx install holehe|https://github.com/megadose/holehe|Intermediate|Check which online services an email address is registered on
Recon & OSINT|crt.sh|web|-|-|-|https://crt.sh|Beginner|Search certificate transparency logs to find a domain's subdomains
Recon & OSINT|WhatsMyName|web|-|-|-|https://whatsmyname.app|Beginner|Check username usage across hundreds of sites at once
Recon & OSINT|ViewDNS.info|web|-|-|-|https://viewdns.info|Beginner|DNS, WHOIS, reverse-IP and other domain lookup utilities
Recon & OSINT|Maigret|maigret|-|-|pipx install maigret|https://github.com/soxoj/maigret|Beginner|Sherlock-style username search across 3,000+ sites
Recon & OSINT|Blackbird|blackbird|-|-|pipx install blackbird-osint|https://github.com/p1ngul1n0/blackbird|Intermediate|Fast username search across many platforms
Recon & OSINT|Social Analyzer|social-analyzer|-|-|pipx install social-analyzer|https://github.com/qeeqbox/social-analyzer|Intermediate|API-based profiler that checks username presence across platforms
Recon & OSINT|OSRFramework|osrf|-|-|pipx install osrframework|https://github.com/i3visio/osrframework|Intermediate|Suite of username, domain and DNS OSINT utilities
Recon & OSINT|socialscan|socialscan|-|-|pipx install socialscan|https://github.com/iacobtudor/socialscan|Beginner|Check email/username availability across platforms without registering
Recon & OSINT|Namechk|web|-|-|-|https://namechk.com|Beginner|Check username and domain availability across many sites at once
Recon & OSINT|OSINT Framework|web|-|-|-|https://osintframework.com|Beginner|Interactive map linking out to hundreds of OSINT tools by category
Recon & OSINT|Phonebook.cz|web|-|-|-|https://phonebook.cz|Beginner|Search emails, domains and URLs linked to a target domain
Recon & OSINT|Mosint|mosint|-|-|go install github.com/alpkeskin/mosint/v3@latest|https://github.com/alpkeskin/mosint|Intermediate|Automated email OSINT: breaches, socials and DNS in one pass
Recon & OSINT|Mailcat|mailcat|-|-|pipx install mailcat|https://github.com/sharsil/mailcat|Beginner|Check which services an email address is registered on
Recon & OSINT|check-if-email-exists|check-if-email-exists|-|-|cargo install check-if-email-exists|https://github.com/reacherhq/check-if-email-exists|Intermediate|Verify email deliverability without actually sending a message
Recon & OSINT|EXPERTE Email Finder|web|-|-|-|https://www.experte.com/email-finder|Beginner|Generate likely email address permutations for a person at a company
Recon & OSINT|PhoneInfoga|phoneinfoga|-|-|go install github.com/sundowndev/phoneinfoga/v2@latest|https://github.com/sundowndev/phoneinfoga|Intermediate|Gather carrier, country and line-type information from a phone number
Recon & OSINT|Ignorant|ignorant|-|-|pipx install ignorant|https://github.com/megadose/ignorant|Intermediate|Check which online services a phone number is registered on
Recon & OSINT|NumVerify|web|-|-|-|https://numverify.com|Beginner|Validate phone number format, carrier and line type via API
Recon & OSINT|Sublist3r|sublist3r|-|-|pipx install sublist3r|https://github.com/aboul3la/Sublist3r|Beginner|Fast passive subdomain enumeration
Recon & OSINT|SecurityTrails|web|-|-|-|https://securitytrails.com|Intermediate|Historical and current DNS and domain intelligence
Recon & OSINT|Criminal IP|web|-|-|-|https://www.criminalip.io|Intermediate|AI-assisted internet asset and threat search engine
Recon & OSINT|DNSDumpster|web|-|-|-|https://dnsdumpster.com|Beginner|Free DNS reconnaissance and network mapping
Recon & OSINT|Robtex|web|-|-|-|https://www.robtex.com|Beginner|DNS lookup and network relationship visualization
Recon & OSINT|ARIN WHOIS|web|-|-|-|https://whois.arin.net|Beginner|Search the American Registry for Internet Numbers' IP allocation database
Recon & OSINT|BGP Toolkit|web|-|-|-|https://bgp.he.net|Beginner|Look up BGP routes, ASNs and IP allocations
Recon & OSINT|Web-Check|web|-|-|-|https://web-check.xyz|Beginner|All-in-one website analysis: DNS, headers, certificates and more
Recon & OSINT|DB-IP|web|-|-|-|https://db-ip.com|Beginner|IP geolocation and network information lookup
Recon & OSINT|dnsx|dnsx|-|-|go install github.com/projectdiscovery/dnsx/cmd/dnsx@latest|https://github.com/projectdiscovery/dnsx|Intermediate|Fast, multipurpose DNS toolkit for bulk resolution and record queries
Recon & OSINT|tlsx|tlsx|-|-|go install github.com/projectdiscovery/tlsx/cmd/tlsx@latest|https://github.com/projectdiscovery/tlsx|Intermediate|Collect and analyze TLS certificate data at scale
Recon & OSINT|shuffledns|shuffledns|-|-|go install github.com/projectdiscovery/shuffledns/cmd/shuffledns@latest|https://github.com/projectdiscovery/shuffledns|Intermediate|Wrapper around massdns for subdomain brute-forcing and resolution
Recon & OSINT|puredns|puredns|-|-|go install github.com/d3mondev/puredns/v2@latest|https://github.com/d3mondev/puredns|Intermediate|Fast and accurate DNS bruteforcing and resolving
Recon & OSINT|cloud_enum|cloud_enum|-|-|pipx install cloud-enum|https://github.com/initstring/cloud_enum|Intermediate|Enumerate public storage buckets and assets across AWS, Azure and GCP
Recon & OSINT|IPGeoLocation|ipgeolocation|-|-|git clone https://github.com/maldevel/IPGeoLocation|https://github.com/maldevel/IPGeoLocation|Beginner|Gather geolocation and network info for an IP address
Recon & OSINT|Metagoofil|metagoofil|-|-|pipx install metagoofil|https://github.com/opsdisk/metagoofil|Intermediate|Harvest metadata from public documents found on a target's website
Recon & OSINT|Hunchly|web|-|-|-|https://hunch.ly|Intermediate|Browser extension that captures and organizes OSINT investigation evidence
Recon & OSINT|SingleFile|web|-|-|-|https://github.com/gildas-lormeau/SingleFile|Beginner|Browser extension that saves a complete web page as one file
Recon & OSINT|Snoop|snoop|-|-|pipx install snoop|https://github.com/snooppr/snoop|Intermediate|Username search across sites with strong CIS/Russian coverage
Recon & OSINT|UserRecon|userrecon|-|-|git clone https://github.com/wishihab/userrecon.git|https://github.com/wishihab/userrecon|Beginner|Bash-based username finder across social networks
Recon & OSINT|NExfil|nexfil|-|-|pipx install nexfil|https://github.com/thewhiteh4t/nexfil|Beginner|Find social media profiles by username
Recon & OSINT|Socid-extractor|socid-extractor|-|-|pipx install socid-extractor|https://github.com/soxoj/socid-extractor|Intermediate|Extract user metadata and IDs from profile web pages
Recon & OSINT|Gitrecon|gitrecon|-|-|pipx install gitrecon|https://github.com/GONZOsint/gitrecon|Intermediate|GitHub OSINT reconnaissance for users and repositories
Recon & OSINT|Investigo|investigo|-|-|go install github.com/tdh8316/investigo@latest|https://github.com/tdh8316/investigo|Intermediate|Fast Go-based username investigator
Recon & OSINT|CheckUserNames|web|-|-|-|https://checkusernames.com|Beginner|Check username availability across multiple social platforms
Recon & OSINT|KnowEm|web|-|-|-|https://knowem.com|Beginner|Search username availability across 500+ social sites
Recon & OSINT|Instant Username Search|web|-|-|-|https://instantusername.com|Beginner|Real-time username availability checker
Recon & OSINT|Usersearch.org|web|-|-|-|https://usersearch.org|Beginner|Free social network username and people search
Recon & OSINT|Lullar|web|-|-|-|https://com.lullar.com|Beginner|Free people search by email, username or name across 175+ sites
Recon & OSINT|tookie-osint|tookie-osint|-|-|git clone https://github.com/Alfredredbird/tookie-osint|https://github.com/Alfredredbird/tookie-osint|Beginner|Map a username to social accounts across many sites
Recon & OSINT|GitFive|gitfive|-|-|git clone https://github.com/mxrch/GitFive|https://github.com/mxrch/GitFive|Intermediate|GitHub account OSINT: emails, SSH keys and activity
Recon & OSINT|Marple|marple|-|-|git clone https://github.com/soxoj/marple|https://github.com/soxoj/marple|Intermediate|Search for usernames across search-engine results
Recon & OSINT|yesitsme|yesitsme|-|-|git clone https://github.com/0x0be/yesitsme|https://github.com/0x0be/yesitsme|Intermediate|Find Instagram accounts associated with an email or phone
Recon & OSINT|EmailAnalyzer|emailanalyzer|-|-|git clone https://github.com/keraattin/EmailAnalyzer|https://github.com/keraattin/EmailAnalyzer|Intermediate|Analyze suspicious .eml files, headers and attachments
Recon & OSINT|Prowl|prowl|-|-|git clone https://github.com/nettitude/Prowl|https://github.com/nettitude/Prowl|Intermediate|Email and domain reconnaissance utility
Recon & OSINT|EmailHeader-Analyzer|emailheader-analyzer|-|-|git clone https://github.com/Giritharram/EmailHeader-Analyzer-CLI-Python|https://github.com/Giritharram/EmailHeader-Analyzer-CLI-Python|Beginner|CLI email header parser with OSINT enrichment
Recon & OSINT|MailHeaderDetective|mailheaderdetective|-|-|git clone https://github.com/akajhon/MailHeaderDetective|https://github.com/akajhon/MailHeaderDetective|Beginner|Email header forensics and hop analysis
Recon & OSINT|WhatMail|whatmail|-|-|git clone https://github.com/z0m31en7/WhatMail|https://github.com/z0m31en7/WhatMail|Beginner|CLI email header analysis tool
Recon & OSINT|mailto_analyzer|mailto_analyzer|-|-|pipx install mailto-analyzer|https://pypi.org/project/mailto-analyzer/|Beginner|Email exposure analysis utility
Recon & OSINT|Infoga|infoga|-|-|git clone https://github.com/m4ll0k/Infoga|https://github.com/m4ll0k/Infoga|Beginner|Gather email accounts from public sources for a domain
Recon & OSINT|Epieos|web|-|-|-|https://epieos.com|Beginner|Reverse lookup Google and online accounts linked to email or phone
Recon & OSINT|GetNotify|web|-|-|-|https://getnotify.com|Beginner|Email open tracking with IP and geolocation notifications
Recon & OSINT|Snov.io|web|-|-|-|https://snov.io|Beginner|Professional email finder and verifier
Recon & OSINT|SimpleLogin|web|-|-|-|https://simplelogin.io|Beginner|Privacy email alias service useful for OSINT investigations
Recon & OSINT|Email-Checker|web|-|-|-|https://email-checker.net|Beginner|Online email address validation tool
Recon & OSINT|Voila Norbert|web|-|-|-|https://www.voilanorbert.com|Beginner|Corporate email finder and verifier
Recon & OSINT|pwnedOrNot|pwnedornot|-|-|git clone https://github.com/thewhiteh4t/pwnedOrNot|https://github.com/thewhiteh4t/pwnedOrNot|Intermediate|Check email breaches and search exposed paste dumps
Recon & OSINT|GetContact|web|-|-|-|https://www.getcontact.com|Beginner|See how a phone number is tagged/saved by others
Recon & OSINT|Truecaller|web|-|-|-|https://www.truecaller.com|Beginner|Caller ID, phone lookup and spam identification
Recon & OSINT|Sync.me|web|-|-|-|https://sync.me|Beginner|Reverse phone number lookup and caller ID
Recon & OSINT|CallerIDTest|web|-|-|-|https://calleridtest.com|Beginner|Reverse CNAM and caller ID phone lookup
Recon & OSINT|SpyDialer|web|-|-|-|https://www.spydialer.com|Beginner|Free US reverse phone, email and address lookup
Recon & OSINT|National Cellular Directory|web|-|-|-|https://www.nationalcellulardirectory.com|Beginner|US mobile and landline owner lookup
Recon & OSINT|NumLookup|web|-|-|-|https://www.numlookup.com|Beginner|Free reverse phone number lookup
Recon & OSINT|Hlr-Lookups|web|-|-|-|https://www.hlr-lookups.com|Intermediate|HLR live carrier and roaming status phone lookup
Recon & OSINT|email2phonenumber|email2phonenumber|-|-|git clone https://github.com/martinvigo/email2phonenumber|https://github.com/martinvigo/email2phonenumber|Intermediate|Deduce a phone number from an email via password-reset hints
Recon & OSINT|WHOIS.com|web|-|-|-|https://www.whois.com|Beginner|Web WHOIS domain and registrar lookup
Recon & OSINT|IPinfo|web|-|-|-|https://ipinfo.io|Beginner|IP address geolocation, ASN and carrier intelligence
Recon & OSINT|LeakIX|web|-|-|-|https://leakix.net|Intermediate|Search engine for exposed services, open databases and leaks
Recon & OSINT|DorkSearch|web|-|-|-|https://dorksearch.com|Beginner|Fast interactive Google Dork query builder
Recon & OSINT|Pagodo|pagodo|-|-|git clone https://github.com/opsdisk/pagodo|https://github.com/opsdisk/pagodo|Intermediate|Automate Google Hacking Database (GHDB) dork scanning
Recon & OSINT|GooFuzz|goofuzz|-|-|git clone https://github.com/m3n0sd0n4ld/GooFuzz|https://github.com/m3n0sd0n4ld/GooFuzz|Intermediate|Fuzz directories, files and subdomains via Google dorks
Recon & OSINT|Grabify|web|-|-|-|https://grabify.link|Beginner|IP logging and URL shortener for authorized tests
Recon & OSINT|IPLogger|web|-|-|-|https://iplogger.org|Beginner|URL shortener and IP/header analytics logger
Recon & OSINT|Canary Tokens|web|-|-|-|https://canarytokens.org|Beginner|Free tripwire tokens (URL, DNS, PDF, AWS) for intrusion detection
Recon & OSINT|IP-API|web|-|-|-|https://ip-api.com|Beginner|Fast IP geolocation lookup API and web tool
Recon & OSINT|MaxMind GeoIP|web|-|-|-|https://www.maxmind.com|Intermediate|Industry-standard IP geolocation and GeoLite2 databases
Recon & OSINT|Apollo.io|web|-|-|-|https://www.apollo.io|Beginner|B2B professional email and phone finder
Recon & OSINT|Baidu|web|-|-|-|https://www.baidu.com|Beginner|Major Chinese search engine essential for China-focused OSINT
Recon & OSINT|BeVigil|web|-|-|-|https://bevigil.com|Intermediate|Search subdomains, URLs and endpoints extracted from mobile apps
Recon & OSINT|BGP.tools|web|-|-|-|https://bgp.tools|Beginner|Modern BGP, ASN and IP routing reconnaissance portal
Recon & OSINT|BinaryEdge|web|-|-|-|https://www.binaryedge.io|Intermediate|Internet scanning, cyber risk and attack-surface intelligence
Recon & OSINT|Brave Search|web|-|-|-|https://search.brave.com|Beginner|Independent ad-free search engine with its own web index
Recon & OSINT|CachedView|web|-|-|-|https://cachedview.com|Beginner|View cached web snapshots across multiple archive engines
Recon & OSINT|Castrick|web|-|-|-|https://castrickclues.com|Beginner|Find social media accounts via email, username or phone
Recon & OSINT|Censys CLI|censys|-|-|pipx install censys|https://github.com/censys/censys-python|Intermediate|Official Python CLI and library for Censys internet scans
Recon & OSINT|CertKit Certificate Search|web|-|-|-|https://www.certkit.io|Beginner|Fast public SSL/TLS certificate transparency search
Recon & OSINT|CheckUser|web|-|-|-|https://checkuser.vercel.app|Beginner|Search username availability across social networks
Recon & OSINT|Clearbit Connect|web|-|-|-|https://connect.clearbit.com|Beginner|Email finder and company enrichment browser tool
Recon & OSINT|Cloudflare Radar|web|-|-|-|https://radar.cloudflare.com|Beginner|Global internet traffic patterns, outages and attack trends
Recon & OSINT|Commander Search|web|-|-|-|https://commandersearch.com|Beginner|Boolean search query builder for OSINT investigators
Recon & OSINT|ContactOut|web|-|-|-|https://contactout.com|Beginner|Professional email and phone lookup across 300M+ profiles
Recon & OSINT|DBpedia|web|-|-|-|https://www.dbpedia.org|Intermediate|Structured Wikipedia knowledge graph with SPARQL queries
Recon & OSINT|DNS History|web|-|-|-|https://dnshistory.org|Beginner|Historical DNS A, MX, NS and TXT record lookup
Recon & OSINT|DomainEye Reverse WHOIS|web|-|-|-|https://domaineye.com|Intermediate|Reverse WHOIS lookup by registrant name or email
Recon & OSINT|dork-cli|dork-cli|-|-|git clone https://github.com/jgor/dork-cli.git|https://github.com/jgor/dork-cli|Beginner|Run Google dork queries from the command line
Recon & OSINT|DorkGenius|web|-|-|-|https://dorkgenius.com|Beginner|AI-powered search dork generator for Google, Bing and DDG
Recon & OSINT|Dorky|web|-|-|-|https://dorky.io|Beginner|Interactive online dork builder for search engines
Recon & OSINT|github_monitor|github_monitor|-|-|git clone https://github.com/misiektoja/github_monitor.git|https://github.com/misiektoja/github_monitor|Intermediate|Real-time tracking of GitHub user activity and repo changes
Recon & OSINT|Google Guide Operators|web|-|-|-|https://www.googleguide.com/advanced_operators_reference.html|Beginner|Comprehensive reference for Google advanced search operators
Recon & OSINT|GrayhatWarfare|web|-|-|-|https://grayhatwarfare.com|Intermediate|Searchable index of publicly exposed S3/Azure/GCP storage buckets
Recon & OSINT|Kagi Search|web|-|-|-|https://kagi.com|Beginner|Privacy-respecting ad-free search engine with custom lenses
Recon & OSINT|LinkedInDumper|linkedindumper|-|-|git clone https://github.com/l4rm4nd/LinkedInDumper.git|https://github.com/l4rm4nd/LinkedInDumper|Intermediate|Enumerate company employees from LinkedIn for authorized OSINT
Recon & OSINT|Mnemonic Passive DNS|web|-|-|-|https://passivedns.mnemonic.no|Intermediate|Free passive DNS lookup service for threat investigations
Recon & OSINT|Mojeek|web|-|-|-|https://www.mojeek.com|Beginner|Independent no-tracking search engine with its own crawler
Recon & OSINT|Name Checkr|web|-|-|-|https://www.namecheckr.com|Beginner|Check domain and username availability across social platforms
Recon & OSINT|Name Checkup|web|-|-|-|https://namecheckup.com|Beginner|Check username availability across social networks
Recon & OSINT|NameKetchup|web|-|-|-|https://nameketchup.com|Beginner|Check domain and username availability on popular sites
Recon & OSINT|Naver|web|-|-|-|https://www.naver.com|Beginner|South Korean search engine for regional Korean OSINT
Recon & OSINT|NerdyData|web|-|-|-|https://www.nerdydata.com|Intermediate|Search public web source code for tech stacks and snippets
Recon & OSINT|Oblivion|oblivion|-|-|git clone https://github.com/loseys/Oblivion.git|https://github.com/loseys/Oblivion|Intermediate|Automated OSINT credential and exposure framework
Recon & OSINT|ODIN|web|-|-|-|https://search.odin.io|Intermediate|Search internet hosts, CVEs and exposed cloud buckets
Recon & OSINT|PassiveTotal (Microsoft TI)|web|-|-|-|https://community.riskiq.com|Intermediate|Passive DNS, WHOIS and SSL certificate pivoting platform
Recon & OSINT|Peekalink|web|-|-|-|https://www.peekalink.io|Beginner|Preview URL metadata, titles and screenshots via API
Recon & OSINT|Predicta Search|web|-|-|-|https://www.predictasearch.com|Beginner|Search social media accounts linked to an email or phone
Recon & OSINT|PublicWWW|web|-|-|-|https://publicwww.com|Intermediate|Search web HTML/JS/CSS source code for analytics IDs and snippets
Recon & OSINT|Quake (360.cn)|web|-|-|-|https://quake.360.net|Intermediate|Chinese cyberspace asset and banner search engine
Recon & OSINT|RocketReach|web|-|-|-|https://rocketreach.co|Beginner|Find corporate emails and phone numbers across 700M+ profiles
Recon & OSINT|Scribd|web|-|-|-|https://www.scribd.com|Beginner|Search leaked or public PDFs, manuals and slide decks
Recon & OSINT|searchcode|web|-|-|-|https://searchcode.com|Beginner|Search 75+ billion lines of public open-source code
Recon & OSINT|SlideShare|web|-|-|-|https://www.slideshare.net|Beginner|Search public corporate slide decks and technical presentations
Recon & OSINT|Sourcegraph|web|-|-|-|https://sourcegraph.com|Beginner|Fast code search across millions of public repositories
Recon & OSINT|Startpage|web|-|-|-|https://www.startpage.com|Beginner|Privacy-respecting proxy for Google search results
Recon & OSINT|the-endorser|the-endorser|-|-|git clone https://github.com/eth0izzle/the-endorser.git|https://github.com/eth0izzle/the-endorser|Intermediate|Map LinkedIn endorsements and skills to uncover relationships
Recon & OSINT|Trace (OSINT)|web|-|-|-|https://trace.manus.space|Beginner|Search usernames, emails and phones across 600+ platforms
Recon & OSINT|User-Searcher|web|-|-|-|https://user-searcher.com|Beginner|Check username presence across 2,000+ websites
Recon & OSINT|Whoisology|web|-|-|-|https://whoisology.com|Intermediate|Reverse WHOIS search to find domains by registrant
Recon & OSINT|Whoxy|web|-|-|-|https://www.whoxy.com|Intermediate|WHOIS history, reverse WHOIS and bulk domain lookup API
Recon & OSINT|Wikidata|web|-|-|-|https://www.wikidata.org|Intermediate|Structured knowledge base queryable via SPARQL
Recon & OSINT|Wikipedia|web|-|-|-|https://en.wikipedia.org|Beginner|Open encyclopedia baseline for people, orgs and locations
Recon & OSINT|XeuleDoc|xeuledoc|-|-|pipx install xeuledoc|https://github.com/Malfrats/xeuledoc|Intermediate|Extract public owner/editor metadata from Google Docs/Sheets URLs
Recon & OSINT|Yandex Search|web|-|-|-|https://yandex.com|Beginner|Russian search engine with strong Cyrillic and regional coverage
Recon & OSINT|Yumpu|web|-|-|-|https://www.yumpu.com|Beginner|Digital magazine/document host useful for document OSINT
Recon & OSINT|ZeroBounce|web|-|-|-|https://www.zerobounce.net|Beginner|Email validation, deliverability and scoring service
Recon & OSINT|ZoomEye CLI|zoomeye|-|-|pipx install zoomeye|https://github.com/knownsec/ZoomEye-python|Intermediate|CLI for ZoomEye internet-wide cyberspace asset search
Recon & OSINT|dnstwist|dnstwist|dnstwist|dnstwist|pipx install dnstwist|https://github.com/elceef/dnstwist|Beginner|Domain permutation engine for phishing and typosquatting detection
Recon & OSINT|waybackpy|waybackpy|-|-|pipx install waybackpy|https://github.com/akamhy/waybackpy|Beginner|Python CLI and library for Wayback Machine archive queries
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
Vulnerability Assessment|Nuclei Templates|nuclei-templates|-|-|git clone https://github.com/projectdiscovery/nuclei-templates.git|https://github.com/projectdiscovery/nuclei-templates|Beginner|Community-curated vulnerability scanning templates for Nuclei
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
Web App Security|Wappalyzer|web|-|-|-|https://www.wappalyzer.com|Beginner|Browser extension that fingerprints a website's technology stack
Web App Security|Feroxbuster|feroxbuster|feroxbuster|feroxbuster|-|https://github.com/epi052/feroxbuster|Intermediate|Fast recursive content discovery for web apps
Web App Security|HTTPx|httpx|-|-|go install github.com/projectdiscovery/httpx/cmd/httpx@latest|https://github.com/projectdiscovery/httpx|Intermediate|Fast HTTP probing and fingerprinting toolkit
Web App Security|Katana|katana|-|-|go install github.com/projectdiscovery/katana/cmd/katana@latest|https://github.com/projectdiscovery/katana|Intermediate|Fast web crawler for endpoint discovery
Web App Security|LinkFinder|linkfinder|-|-|pipx install linkfinder|https://github.com/GerbenJavado/LinkFinder|Intermediate|Discover hidden endpoints referenced in JavaScript files
Web App Security|Photon|photon|-|-|pipx install photon|https://github.com/s0md3v/Photon|Intermediate|Fast web crawler built for OSINT data extraction
Web App Security|ParamSpider|paramspider|-|-|pipx install paramspider|https://github.com/devanshbatham/ParamSpider|Intermediate|Mine historical URLs to discover parameters worth fuzzing
Web App Security|Pentest-Tools.com|web|-|-|-|https://pentest-tools.com|Beginner|Hosted vulnerability scanners for authorized web testing
Web App Security|Arjun|arjun|-|-|pipx install arjun|https://github.com/s0md3v/Arjun|Intermediate|Discover hidden HTTP request parameters
Web App Security|Dalfox|dalfox|-|-|go install github.com/hahwul/dalfox/v2@latest|https://github.com/hahwul/dalfox|Intermediate|Fast, intelligent XSS scanner
Web App Security|XSStrike|xsstrike|-|-|pipx install xsstrike|https://github.com/s0md3v/XSStrike|Advanced|Advanced XSS detection with crawling and payload generation
Web App Security|Ghauri|ghauri|-|-|pipx install ghauri|https://github.com/r0oth3x49/ghauri|Advanced|Detect and exploit SQL injection on authorized targets
Web App Security|Commix|commix|commix|-|-|https://github.com/commixproject/commix|Advanced|Detect and exploit command-injection vulnerabilities
Web App Security|NoSQLMap|nosqlmap|-|-|git clone https://github.com/codingo/NoSQLMap|https://github.com/codingo/NoSQLMap|Advanced|Automated NoSQL database enumeration and exploitation
Web App Security|SSRFmap|ssrfmap|-|-|git clone https://github.com/swisskyrepo/SSRFmap|https://github.com/swisskyrepo/SSRFmap|Advanced|Automated SSRF detection and exploitation framework
Web App Security|CRLFuzz|crlfuzz|-|-|go install github.com/dwisiswant0/crlfuzz/cmd/crlfuzz@latest|https://github.com/dwisiswant0/crlfuzz|Intermediate|Fast CRLF-injection scanner
Web App Security|Gxss|gxss|-|-|go install github.com/KathanP19/Gxss@latest|https://github.com/KathanP19/Gxss|Intermediate|Test parameters for cross-site scripting reflection
Web App Security|PayloadsAllTheThings|payloadsallthethings|-|-|git clone https://github.com/swisskyrepo/PayloadsAllTheThings|https://github.com/swisskyrepo/PayloadsAllTheThings|Intermediate|Reference collection of web-app payloads and bypass techniques
Web App Security|HackTricks|web|-|-|-|https://book.hacktricks.xyz|Beginner|Community pentesting knowledge base and technique reference
Web App Security|WebHack|webhack|-|-|git clone https://github.com/yan4ikyt/webhack|https://github.com/yan4ikyt/webhack|Intermediate|Web reconnaissance and security testing toolkit
Web App Security|ImmuniWeb Security Test|web|-|-|-|https://www.immuniweb.com/websec/|Beginner|Free web application security, header and SSL/TLS test
Web App Security|kiterunner|kr|-|-|go install github.com/assetnote/kiterunner/cmd/kr@latest|https://github.com/assetnote/kiterunner|Intermediate|Contextual content discovery for modern REST/GraphQL API endpoints
Web App Security|ParamMiner|param-miner|-|-|git clone https://github.com/PortSwigger/param-miner.git|https://github.com/PortSwigger/param-miner|Intermediate|Burp Suite extension to discover hidden unlinked HTTP parameters
Web App Security|GoldenEye|goldeneye|-|-|git clone https://github.com/jseidl/GoldenEye|https://github.com/jseidl/GoldenEye|Intermediate|HTTP DoS stress-testing tool for authorized load testing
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
Password & Crypto Auditing|RainbowCrack|rcrack|-|-|-|https://project-rainbowcrack.com|Intermediate|Rainbow-table based password cracking
Password & Crypto Auditing|Ophcrack|ophcrack|ophcrack|-|-|https://ophcrack.sourceforge.io|Beginner|Windows password cracker using rainbow tables
Password & Crypto Auditing|Mimikatz|mimikatz|-|-|-|https://github.com/gentilkiwi/mimikatz|Advanced|Extract Windows credentials, tickets and hashes from memory (authorized AD testing)
Password & Crypto Auditing|LaZagne|lazagne|-|-|pipx install lazagne|https://github.com/AlessandroZ/LaZagne|Advanced|Recover locally-stored credentials during authorized post-exploitation
Password & Crypto Auditing|Responder|responder|-|-|-|https://github.com/lgandx/Responder|Advanced|LLMNR/NBT-NS/mDNS poisoner for authorized internal network testing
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
Exploitation & Post-Exploitation|Metasploit Framework|msfconsole|metasploit-framework|-|-|https://www.metasploit.com|Intermediate|The most widely used exploitation and validation framework
Exploitation & Post-Exploitation|searchsploit|searchsploit|exploitdb|exploitdb|-|https://www.exploit-db.com|Beginner|Offline search of the Exploit-DB archive
Exploitation & Post-Exploitation|Impacket|impacket-secretsdump,secretsdump.py,py:impacket|python3-impacket|-|pipx install impacket|https://github.com/fortra/impacket|Advanced|Python toolkit for Windows network protocols (SMB, Kerberos)
Exploitation & Post-Exploitation|NetExec|nxc,netexec|netexec|netexec|pipx install git+https://github.com/Pennyw0rth/NetExec|https://github.com/Pennyw0rth/NetExec|Advanced|Assess Active Directory, SMB, WinRM and SSH at scale
Exploitation & Post-Exploitation|BloodHound|bloodhound|bloodhound|-|-|https://github.com/SpecterOps/BloodHound|Advanced|Map Active Directory attack paths (GUI)
Exploitation & Post-Exploitation|Sliver|sliver-server,sliver-client|-|-|-|https://github.com/BishopFox/sliver|Advanced|Open-source C2 framework for authorized red team operations
Exploitation & Post-Exploitation|Covenant|web|-|-|-|https://github.com/cobbr/Covenant|Advanced|.NET C2 framework for authorized red team operations
Exploitation & Post-Exploitation|CUPP|cupp|-|-|git clone https://github.com/Mebus/cupp|https://github.com/Mebus/cupp|Beginner|Build custom password-guessing wordlists for authorized audits
Exploitation & Post-Exploitation|GoPhish|gophish|-|-|-|https://getgophish.com|Intermediate|Open-source phishing-simulation framework for authorized security-awareness training
Exploitation & Post-Exploitation|CrackMapExec|crackmapexec|-|-|pipx install crackmapexec|https://github.com/Porchetta-Industries/CrackMapExec|Advanced|Swiss-army knife for authorized Active Directory network testing
Exploitation & Post-Exploitation|Evil-WinRM|evil-winrm|evil-winrm|-|-|https://github.com/Hackplayers/evil-winrm|Advanced|WinRM shell for authorized Windows post-exploitation
Exploitation & Post-Exploitation|Kerbrute|kerbrute|-|-|go install github.com/ropnop/kerbrute@latest|https://github.com/ropnop/kerbrute|Advanced|Kerberos pre-authentication username enumeration and brute-forcing
Exploitation & Post-Exploitation|Rubeus|rubeus|-|-|git clone https://github.com/GhostPack/Rubeus|https://github.com/GhostPack/Rubeus|Advanced|C# toolset for Kerberos ticket abuse in authorized AD testing
Exploitation & Post-Exploitation|Certipy|certipy|-|-|pipx install certipy-ad|https://github.com/ly4k/Certipy|Advanced|Enumerate and abuse Active Directory Certificate Services
Exploitation & Post-Exploitation|SharpHound|sharphound|-|-|git clone https://github.com/BloodHoundAD/SharpHound|https://github.com/BloodHoundAD/SharpHound|Advanced|Data collector that feeds BloodHound's attack-path graph
Exploitation & Post-Exploitation|BloodHound CE|web|-|-|-|https://github.com/SpecterOps/BloodHound|Advanced|Community Edition of BloodHound with a modernized stack
Exploitation & Post-Exploitation|Merlin|merlin|-|-|go install github.com/Ne0nd0g/merlin@latest|https://github.com/Ne0nd0g/merlin|Advanced|Cross-platform HTTP/2 C2 framework for authorized red team use
Exploitation & Post-Exploitation|Mythic|web|-|-|-|https://github.com/its-a-feature/Mythic|Advanced|Cross-platform, multi-user C2 framework for authorized red team use
Exploitation & Post-Exploitation|PowerShell Empire|empire|-|-|git clone https://github.com/BC-SECURITY/Empire|https://github.com/BC-SECURITY/Empire|Advanced|Post-exploitation framework with PowerShell and Python agents
Exploitation & Post-Exploitation|Villain|villain|-|-|git clone https://github.com/t3l3machus/Villain|https://github.com/t3l3machus/Villain|Advanced|C2 framework for handling multiple reverse-shell sessions
Exploitation & Post-Exploitation|PetitPotam|petitpotam|-|-|git clone https://github.com/topotam/PetitPotam|https://github.com/topotam/PetitPotam|Advanced|Proof-of-concept for a patched Windows authentication-coercion flaw
Exploitation & Post-Exploitation|Cobalt Strike|web|-|-|-|https://www.cobaltstrike.com|Advanced|Commercial adversary-simulation platform widely used in licensed red team engagements
Exploitation & Post-Exploitation|Brute Ratel C4|web|-|-|-|https://bruteratel.com|Advanced|Commercial red team C2 platform focused on detection evasion
Exploitation & Post-Exploitation|Havoc|havoc|-|-|git clone https://github.com/HavocFramework/Havoc.git|https://github.com/HavocFramework/Havoc|Advanced|Modern malleable post-exploitation C2 framework
Exploitation & Post-Exploitation|Nighthawk|web|-|-|-|https://nighthawkc2.io|Advanced|Commercial evasive C2 framework by MDSec
Exploitation & Post-Exploitation|AD Attack & Defense|ad-attack-defense|-|-|git clone https://github.com/infosecn1nja/AD-Attack-Defense.git|https://github.com/infosecn1nja/AD-Attack-Defense|Advanced|Comprehensive Active Directory attack and defense reference
Exploitation & Post-Exploitation|Darkmoon|darkmoon|-|-|git clone https://github.com/ASCIT31/Dark-Moon|https://github.com/ASCIT31/Dark-Moon|Advanced|Autonomous AI pentest engine for authorized testing
Exploitation & Post-Exploitation|MSFPC|msfpc|msfpc|-|git clone https://github.com/g0tmi1k/msfpc|https://github.com/g0tmi1k/msfpc|Intermediate|MSFvenom Payload Creator wrapper for faster authorized testing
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
Digital Forensics & Incident Response|Scalpel|scalpel|scalpel|-|-|https://github.com/sleuthkit/scalpel|Intermediate|File-carving tool for recovering data from disk images
Digital Forensics & Incident Response|Eric Zimmerman's Tools|web|-|-|-|https://ericzimmerman.github.io|Intermediate|Free suite of Windows DFIR parsing utilities
Digital Forensics & Incident Response|KAPE|web|-|-|-|https://www.kroll.com/kape|Intermediate|Fast forensic artifact collection and triage tool
Digital Forensics & Incident Response|FTK Imager|web|-|-|-|https://www.exterro.com/digital-forensics-software/ftk-imager|Beginner|Forensic disk-imaging tool
Digital Forensics & Incident Response|RegRipper|regripper|-|-|git clone https://github.com/keydet89/RegRipper3.0|https://github.com/keydet89/RegRipper3.0|Intermediate|Parse and extract data from Windows registry hives
Digital Forensics & Incident Response|Rekall|rekall|-|-|pipx install rekall|https://github.com/google/rekall|Advanced|Memory-forensics framework (legacy fork of Volatility)
Digital Forensics & Incident Response|Dissect|dissect|-|-|pipx install dissect|https://github.com/fox-it/dissect|Advanced|Framework for fast forensic disk-image analysis
Digital Forensics & Incident Response|Chainsaw|chainsaw|-|-|git clone https://github.com/WithSecureLabs/chainsaw|https://github.com/WithSecureLabs/chainsaw|Intermediate|Fast hunting and triage of Windows event logs
Digital Forensics & Incident Response|Hayabusa|hayabusa|-|-|git clone https://github.com/Yamato-Security/hayabusa|https://github.com/Yamato-Security/hayabusa|Intermediate|Fast Windows event-log forensic timeline generator
Digital Forensics & Incident Response|Velociraptor|velociraptor|-|-|git clone https://github.com/Velocidex/velociraptor|https://github.com/Velocidex/velociraptor|Advanced|Query-driven endpoint visibility and DFIR collection platform
Digital Forensics & Incident Response|Loki|loki|-|-|git clone https://github.com/Neo23x0/Loki|https://github.com/Neo23x0/Loki|Intermediate|Simple IOC and YARA scanner for compromise triage
Reverse Engineering & Malware Analysis|Ghidra|ghidra,ghidraRun|ghidra|ghidra|-|https://ghidra-sre.org|Advanced|Open-source reverse engineering suite from the NSA (GUI)
Reverse Engineering & Malware Analysis|radare2|r2|radare2|radare2|-|https://rada.re|Advanced|Scriptable reverse engineering framework
Reverse Engineering & Malware Analysis|Cutter|cutter|cutter|-|-|https://cutter.re|Advanced|GUI front-end for radare2/Rizin
Reverse Engineering & Malware Analysis|GDB|gdb|gdb|gdb|-|https://www.sourceware.org/gdb/|Intermediate|The GNU debugger for native binaries
Reverse Engineering & Malware Analysis|binutils (strings, objdump)|objdump|binutils|binutils|-|https://www.gnu.org/software/binutils/|Beginner|strings, objdump, readelf: first look at any binary
Reverse Engineering & Malware Analysis|strace|strace|strace|-|-|https://strace.io|Intermediate|Trace the system calls a program makes
Reverse Engineering & Malware Analysis|YARA|yara|yara|yara|-|https://virustotal.github.io/yara/|Intermediate|Pattern matching to identify and classify malware
Reverse Engineering & Malware Analysis|capa|capa|-|capa|pipx install flare-capa|https://github.com/mandiant/capa|Advanced|Detect capabilities in executables
Reverse Engineering & Malware Analysis|UPX|upx|upx-ucl|upx|-|https://upx.github.io|Beginner|Pack and unpack executables - common in malware triage
Reverse Engineering & Malware Analysis|oletools|olevba|python3-oletools|-|pipx install oletools|https://github.com/decalage2/oletools|Intermediate|Analyze malicious Office documents and macros
Reverse Engineering & Malware Analysis|IDA Free|web|-|-|-|https://hex-rays.com/ida-free|Advanced|Free edition of the industry-standard disassembler
Reverse Engineering & Malware Analysis|x64dbg|web|-|-|-|https://x64dbg.com|Advanced|Open-source user-mode debugger for Windows
Reverse Engineering & Malware Analysis|Binary Ninja|web|-|-|-|https://binary.ninja|Advanced|Modern reverse-engineering platform with a scripting API
Reverse Engineering & Malware Analysis|dnSpy (dnSpyEx)|dnspy|-|-|git clone https://github.com/dnSpyEx/dnSpy|https://github.com/dnSpyEx/dnSpy|Intermediate|.NET assembly debugger and editor
Reverse Engineering & Malware Analysis|Detect It Easy|die|-|-|git clone https://github.com/horsicq/Detect-It-Easy|https://github.com/horsicq/Detect-It-Easy|Beginner|Identify file types, packers and compilers
Reverse Engineering & Malware Analysis|rizin|rizin|-|rizin|-|https://github.com/rizinorg/rizin|Advanced|Modern fork of radare2 with a cleaner API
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
Blue Team: Detection & Defense|Sigma Rules|sigma-rules|-|-|git clone https://github.com/SigmaHQ/sigma.git|https://github.com/SigmaHQ/sigma|Intermediate|Generic open-source detection signature repository for SIEMs
Blue Team: Detection & Defense|Atomic Red Team|atomic-red-team|-|-|git clone https://github.com/redcanaryco/atomic-red-team|https://github.com/redcanaryco/atomic-red-team|Intermediate|Library of small tests mapped to MITRE ATT&CK for validating detections
Blue Team: Detection & Defense|TheHive|web|-|-|-|https://github.com/TheHive-Project/TheHive|Advanced|Scalable open-source case-management platform for SOCs
Blue Team: Detection & Defense|Cortex|web|-|-|-|https://github.com/TheHive-Project/Cortex|Advanced|Observable analysis and active-response engine, pairs with TheHive
Blue Team: Detection & Defense|Elastic Stack (ELK)|web|-|-|-|https://www.elastic.co/elastic-stack|Intermediate|Elasticsearch, Logstash and Kibana for log analytics
Blue Team: Detection & Defense|Graylog|web|-|-|-|https://graylog.org|Intermediate|Open-source log management and SIEM platform
Blue Team: Detection & Defense|Falco|falco|-|-|-|https://falco.org|Advanced|Cloud-native runtime security monitoring
Blue Team: Detection & Defense|Tracee|tracee|-|-|-|https://github.com/aquasecurity/tracee|Advanced|eBPF-based runtime security and forensics
Blue Team: Detection & Defense|RITA|rita|-|-|git clone https://github.com/activecm/rita|https://github.com/activecm/rita|Advanced|Detect C2 beaconing and long connections from network logs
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
Cloud, Container & Code Security|Portainer|portainer|-|-|docker pull portainer/portainer-ce|https://www.portainer.io|Beginner|Web UI for managing local Docker security lab containers
Crypto, Privacy & Secure Comms|GnuPG|gpg|gnupg|gnupg|-|https://gnupg.org|Beginner|Encrypt, sign and verify files and email
Crypto, Privacy & Secure Comms|OpenSSL|openssl|openssl|openssl|-|https://www.openssl.org|Beginner|Certificates, keys, TLS testing and hashing
Crypto, Privacy & Secure Comms|age|age|age|age|-|https://age-encryption.org|Beginner|Simple modern file encryption
Crypto, Privacy & Secure Comms|VeraCrypt|veracrypt|-|-|-|https://veracrypt.fr|Beginner|Disk and container encryption (GUI)
Crypto, Privacy & Secure Comms|KeePassXC|keepassxc|keepassxc|-|-|https://keepassxc.org|Beginner|Offline password manager
Crypto, Privacy & Secure Comms|Tor|tor|tor|tor|-|https://www.torproject.org|Beginner|Anonymity network client
Crypto, Privacy & Secure Comms|Tor Browser|web|-|-|-|https://www.torproject.org/download/|Beginner|Hardened browser routed over the Tor anonymity network
Crypto, Privacy & Secure Comms|WireGuard|wg|wireguard-tools|wireguard-tools|-|https://www.wireguard.com|Intermediate|Fast, modern VPN
Crypto, Privacy & Secure Comms|proxychains-ng|proxychains4,proxychains|proxychains4|proxychains-ng|-|https://github.com/rofl0r/proxychains-ng|Intermediate|Force programs through proxy chains
Crypto, Privacy & Secure Comms|Tails OS|web|-|-|-|https://tails.net|Beginner|Amnesic live operating system routed entirely through Tor
Crypto, Privacy & Secure Comms|Whonix|web|-|-|-|https://www.whonix.org|Intermediate|VM-based OS pair built for strong anonymity via Tor
Crypto, Privacy & Secure Comms|I2P|i2p|-|-|-|https://geti2p.net|Advanced|Anonymous peer-to-peer overlay network
Crypto, Privacy & Secure Comms|ProtonVPN|web|-|-|-|https://protonvpn.com|Beginner|Privacy-focused encrypted VPN with a free tier
Crypto, Privacy & Secure Comms|ProtonMail|web|-|-|-|https://proton.me|Beginner|End-to-end encrypted email service
Crypto, Privacy & Secure Comms|Signal|web|-|-|-|https://signal.org|Beginner|Open-source end-to-end encrypted messaging app
Crypto, Privacy & Secure Comms|OnionShare|onionshare|onionshare|onionshare|-|https://onionshare.org|Beginner|Share files and host sites anonymously over Tor
Crypto, Privacy & Secure Comms|Anonsurf|anonsurf|-|-|git clone https://github.com/Und3rf10w/kali-anonsurf|https://github.com/Und3rf10w/kali-anonsurf|Intermediate|Route entire Linux system traffic through Tor
Crypto, Privacy & Secure Comms|TorghostNG|torghostng|-|-|git clone https://github.com/githacktools/TorghostNG.git|https://github.com/githacktools/TorghostNG|Intermediate|Route all Linux system traffic through Tor
Crypto, Privacy & Secure Comms|MAC Changer|macchanger|macchanger|-|-|https://github.com/alobbs/macchanger|Beginner|View and spoof network interface MAC addresses
Crypto, Privacy & Secure Comms|BleachBit|bleachbit|bleachbit|-|-|https://www.bleachbit.org|Beginner|Wipe browser histories, caches and temporary disk traces
Crypto, Privacy & Secure Comms|Mullvad VPN|web|-|-|-|https://mullvad.net|Beginner|No-email privacy VPN accepting anonymous payment
Crypto, Privacy & Secure Comms|Anon-SMS|anon-sms|-|-|git clone https://github.com/HACK3RY2J/Anon-SMS.git|https://github.com/HACK3RY2J/Anon-SMS|Intermediate|Anonymous SMS utility (authorized testing only)
Crypto, Privacy & Secure Comms|Cryptomator|web|-|-|-|https://cryptomator.org|Beginner|Open-source client-side encryption for cloud storage
Crypto, Privacy & Secure Comms|Vaultwarden|vaultwarden|-|-|docker pull vaultwarden/server|https://github.com/dani-garcia/vaultwarden|Intermediate|Self-hosted Bitwarden-compatible password server
Crypto, Privacy & Secure Comms|Syncthing|syncthing|syncthing|syncthing|-|https://syncthing.net|Beginner|Encrypted peer-to-peer file sync with no cloud middleman
Crypto, Privacy & Secure Comms|Brave Browser|web|-|-|-|https://brave.com|Beginner|Privacy-focused browser with tracker blocking and Tor windows
Dark Web & Tor OSINT|Ahmia|web|-|-|-|https://ahmia.fi|Intermediate|Search engine indexing legitimate .onion sites for research
Dark Web & Tor OSINT|Torch (Onion)|web|-|-|-|http://xmh57jrknzkhv6y3ls3ubitzfqnkrwxhopf5aygthi7d6rplyvk3noyd.onion|Intermediate|Long-running dark web .onion search engine (requires Tor)
Dark Web & Tor OSINT|Haystak (Onion)|web|-|-|-|http://haystak5njsmn2hqkewecpaxetahtwhsbsa64jom2k22z5afxhnpxfid.onion|Intermediate|Dark web search engine with advanced filtering (requires Tor)
Dark Web & Tor OSINT|DuckDuckGo Onion|web|-|-|-|https://duckduckgogg42xjoc72x3sjasowoarfbgcmvfimaftt6twagswzczad.onion|Beginner|Privacy-preserving DuckDuckGo search over Tor
Dark Web & Tor OSINT|Phobos (Onion)|web|-|-|-|http://phobosxilamwcg75xt22id7aywkzol6q6rfl2flipcqoc4e4ahima5id.onion|Intermediate|Dark web .onion search engine (requires Tor)
Dark Web & Tor OSINT|DarkSearch|web|-|-|-|https://darksearch.io|Beginner|Clearnet dark web search engine and API
Dark Web & Tor OSINT|OnionScan|onionscan|-|-|go install github.com/s-rah/onionscan@latest|https://github.com/s-rah/onionscan|Advanced|Scan and audit Tor hidden services for OpSec leaks
Dark Web & Tor OSINT|Dark.fail|web|-|-|-|https://dark.fail|Beginner|Verified directory and uptime monitor for dark web .onion links
Dark Web & Tor OSINT|OSINT-SPY|osint-spy|-|-|git clone https://github.com/SharadKumar97/OSINT-SPY|https://github.com/SharadKumar97/OSINT-SPY|Intermediate|OSINT investigation suite with Tor routing support
Dark Web & Tor OSINT|Aleph Open Search|web|-|-|-|https://open-search.aleph-networks.eu|Intermediate|Dark-web search engine by Aleph Networks
Dark Web & Tor OSINT|OnionLand Search|web|-|-|-|https://onionlandsearchengine.com|Beginner|Clearnet search engine indexing Tor dark-web sites
Dark Web & Tor OSINT|The Hidden Wiki|web|-|-|-|https://thehiddenwiki.org|Beginner|Classic directory of .onion dark-web links
Data Breach & Leak Search|Have I Been Pwned|web|-|-|-|https://haveibeenpwned.com|Beginner|Check whether an email appeared in known breaches
Data Breach & Leak Search|h8mail|h8mail|-|-|pipx install h8mail|https://github.com/khast3x/h8mail|Intermediate|Email OSINT and automated breach-hunting CLI
Data Breach & Leak Search|DeHashed|web|-|-|-|https://dehashed.com|Intermediate|Commercial data breach and credential leak search engine
Data Breach & Leak Search|LeakCheck|web|-|-|-|https://leakcheck.net|Beginner|Freemium email, username and phone data breach search
Data Breach & Leak Search|Intelligence X|web|-|-|-|https://intelx.io|Intermediate|Search engine for leaks, pastes, archives and darknet data
Data Breach & Leak Search|BreachDirectory|web|-|-|-|https://breachdirectory.org|Beginner|Free data breach exposure lookup
Data Breach & Leak Search|LeakPeek|web|-|-|-|https://leakpeek.com|Beginner|Search leaked credential databases
Data Breach & Leak Search|Snusbase|web|-|-|-|https://snusbase.com|Intermediate|Commercial breach-data search engine and API
Data Breach & Leak Search|CheckLeaked|web|-|-|-|https://checkleaked.cc|Beginner|Large-scale leaked-account search engine
Data Breach & Leak Search|DataBreach.com|web|-|-|-|https://databreach.com|Beginner|Free data breach lookup and monitoring
Data Breach & Leak Search|Hudson Rock Cavalier|web|-|-|-|https://www.hudsonrock.com|Intermediate|Infostealer compromise intelligence by email, domain or IP
Data Breach & Leak Search|XposedOrNot|web|-|-|-|https://xposedornot.com|Beginner|Free email breach exposure checker and API
Data Breach & Leak Search|ScatteredSecrets|web|-|-|-|https://scatteredsecrets.com|Intermediate|Breach lookup and credential-exposure notification service
Data Breach & Leak Search|The OSINT Rack|web|-|-|-|https://osintrack.com|Beginner|Ransomware and data-leak monitoring tracker
Data Breach & Leak Search|Pwndb|web|-|-|-|https://github.com/davidtavarez/pwndb|Advanced|Tor-hosted breach database search (requires Tor)
Data Breach & Leak Search|OsintCat|web|-|-|-|https://osintcat.net|Beginner|Fast email, username and phone breach lookup
Data Breach & Leak Search|BreachForums Status|web|-|-|-|https://breachforums.cx|Intermediate|Status and mirror tracker for darknet leak forums
Data Breach & Leak Search|Constella Intelligence|web|-|-|-|https://constellaintelligence.com|Advanced|Commercial identity threat intel from breaches and dark web
Data Breach & Leak Search|CredenShow|web|-|-|-|https://credenshow.com|Beginner|Check compromised credentials and breach exposure
Data Breach & Leak Search|haveibeenzuckered|web|-|-|-|https://haveibeenzuckered.com|Beginner|Check if a phone number appeared in the 533M Facebook leak
Data Breach & Leak Search|HIB Ransomed|web|-|-|-|https://haveibeenransom.com|Beginner|Check whether an org appears on ransomware leak sites
Data Breach & Leak Search|IKnowYour.Dad|web|-|-|-|https://iknowyour.dad|Intermediate|Data breach lookup engine
Data Breach & Leak Search|Revealer.cc|web|-|-|-|https://revealer.cc|Intermediate|Account-checker and breach lookup service
Data Breach & Leak Search|StealSeek|web|-|-|-|https://stealseek.io|Intermediate|Search engine for analyzing public data breaches
Data Breach & Leak Search|Venacus|web|-|-|-|https://venacus.com|Beginner|Data breach search and compromise alerts
Data Breach & Leak Search|Vigilante.pw|web|-|-|-|https://vigilante.pw|Intermediate|Index of publicly disclosed data breaches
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
Online Tools & Threat Intel (web)|SSL Labs|web|-|-|-|https://www.ssllabs.com/ssltest/|Beginner|Grade a public site's TLS/SSL configuration
Online Tools & Threat Intel (web)|Security Headers|web|-|-|-|https://securityheaders.com|Beginner|Grade a site's HTTP security headers
Online Tools & Threat Intel (web)|MITRE ATT&CK|web|-|-|-|https://attack.mitre.org|Beginner|Knowledge base of adversary tactics and techniques
Online Tools & Threat Intel (web)|NVD|web|-|-|-|https://nvd.nist.gov|Beginner|National Vulnerability Database: CVE details and CVSS scores
Online Tools & Threat Intel (web)|GTFOBins|web|-|-|-|https://gtfobins.github.io|Intermediate|Unix binaries that can be abused for privilege escalation
Online Tools & Threat Intel (web)|OWASP Cheat Sheets|web|-|-|-|https://cheatsheetseries.owasp.org|Beginner|Practical secure-development and defense cheat sheets
Online Tools & Threat Intel (web)|AlienVault OTX|web|-|-|-|https://otx.alienvault.com|Beginner|Open threat intelligence sharing platform
Online Tools & Threat Intel (web)|MISP|web|-|-|-|https://www.misp-project.org|Advanced|Open-source threat intelligence platform (self-hosted)
Online Tools & Threat Intel (web)|URLhaus|web|-|-|-|https://urlhaus.abuse.ch|Beginner|Track and share malicious URLs
Online Tools & Threat Intel (web)|MalwareBazaar|web|-|-|-|https://bazaar.abuse.ch|Intermediate|Share and search malware samples
Online Tools & Threat Intel (web)|Pulsedive|web|-|-|-|https://pulsedive.com|Beginner|Free threat intelligence search and enrichment
Online Tools & Threat Intel (web)|Google Hacking Database|web|-|-|-|https://www.exploit-db.com/google-hacking-database|Intermediate|Curated search-engine queries that reveal misconfigurations (authorized use)
Online Tools & Threat Intel (web)|OpenPhish|web|-|-|-|https://openphish.com|Beginner|Live feed of reported phishing URLs for defensive blocking
Online Tools & Threat Intel (web)|PhishTank|web|-|-|-|https://phishtank.org|Beginner|Community-verified database of phishing URLs
Online Tools & Threat Intel (web)|PhishStats|web|-|-|-|https://phishstats.info|Beginner|Live phishing intelligence feed and search
Online Tools & Threat Intel (web)|GreyNoise|web|-|-|-|https://viz.greynoise.io|Intermediate|Distinguish background internet scanning noise from targeted threats
Online Tools & Threat Intel (web)|GreyNoise CLI|greynoise|-|-|pipx install greynoise|https://github.com/GreyNoise-Intelligence/pygreynoise|Intermediate|Command-line client for GreyNoise scanner intelligence
Online Tools & Threat Intel (web)|Malpedia|web|-|-|-|https://malpedia.caad.fkie.fraunhofer.de|Intermediate|Reference database of malware families and threat actors
Online Tools & Threat Intel (web)|MalShare|web|-|-|-|https://malshare.com|Intermediate|Free malware sample repository for researchers
Online Tools & Threat Intel (web)|Joe Sandbox|web|-|-|-|https://www.joesandbox.com|Advanced|Deep automated malware analysis with a free tier
Online Tools & Threat Intel (web)|Hatching Triage|web|-|-|-|https://tria.ge|Advanced|Malware sandbox with kernel-level monitoring
Online Tools & Threat Intel (web)|VMRay Analyzer|web|-|-|-|https://www.vmray.com|Advanced|Commercial malware sandbox analysis platform
Online Tools & Threat Intel (web)|Shadowserver Dashboard|web|-|-|-|https://dashboard.shadowserver.org|Beginner|Free global statistics on scanning, botnets and exposed services
Online Tools & Threat Intel (web)|OpenCTI|web|-|-|-|https://github.com/OpenCTI-Platform/opencti|Advanced|Open-source CTI platform structured around the STIX2 standard
Online Tools & Threat Intel (web)|MISP Galaxy|web|-|-|-|https://misp-galaxy.org|Intermediate|Reference clusters for identifying threat-actor groups
Online Tools & Threat Intel (web)|Yeti|web|-|-|-|https://github.com/yeti-platform/yeti|Advanced|Open-source distributed threat intelligence platform
Online Tools & Threat Intel (web)|ThreatFox|web|-|-|-|https://threatfox.abuse.ch|Beginner|Free indicator-of-compromise database by abuse.ch
Online Tools & Threat Intel (web)|YARAify|web|-|-|-|https://yaraify.abuse.ch|Intermediate|Collaborative YARA-rule scanning engine for threat hunting
Online Tools & Threat Intel (web)|Maltiverse|web|-|-|-|https://maltiverse.com|Beginner|Free IOC search aggregating 100+ threat-intel sources
Online Tools & Threat Intel (web)|Validin|web|-|-|-|https://app.validin.com|Intermediate|DNS and infrastructure threat-intelligence search
Online Tools & Threat Intel (web)|Cisco Talos Intelligence|web|-|-|-|https://talosintelligence.com|Beginner|Free IP and domain reputation lookup
Online Tools & Threat Intel (web)|Netcraft Site Report|web|-|-|-|https://sitereport.netcraft.com|Beginner|Website technology, hosting history and risk report
Online Tools & Threat Intel (web)|ScamAdviser|web|-|-|-|https://www.scamadviser.com|Beginner|Check a website's trustworthiness score
Online Tools & Threat Intel (web)|MITRE CALDERA|caldera|-|-|git clone https://github.com/mitre/caldera|https://github.com/mitre/caldera|Advanced|MITRE's automated adversary-emulation platform for defenders
Online Tools & Threat Intel (web)|MITRE D3FEND|web|-|-|-|https://d3fend.mitre.org|Intermediate|Knowledge graph of defensive cybersecurity countermeasures
Online Tools & Threat Intel (web)|Anomali ThreatStream|web|-|-|-|https://www.anomali.com|Advanced|Commercial enterprise threat-intelligence aggregation platform
Online Tools & Threat Intel (web)|Mandiant Advantage|web|-|-|-|https://www.mandiant.com|Advanced|Threat intelligence from Google's Mandiant team
Online Tools & Threat Intel (web)|Flashpoint|web|-|-|-|https://flashpoint.io|Advanced|Commercial business-risk intelligence covering criminal forums
Online Tools & Threat Intel (web)|Recorded Future|web|-|-|-|https://www.recordedfuture.com|Advanced|Commercial real-time threat intelligence platform
Online Tools & Threat Intel (web)|SpyCloud|web|-|-|-|https://spycloud.com|Advanced|Commercial account-takeover prevention and identity-exposure monitoring
Online Tools & Threat Intel (web)|ThreatConnect|web|-|-|-|https://threatconnect.com|Advanced|Commercial threat-intelligence platform combining intel and SOAR
Online Tools & Threat Intel (web)|KELA|web|-|-|-|https://www.kelacyber.com|Advanced|Commercial cybercrime intelligence and dark-web monitoring
Online Tools & Threat Intel (web)|CrowdStrike Falcon Intel|web|-|-|-|https://www.crowdstrike.com|Advanced|Commercial adversary and threat intelligence platform
Online Tools & Threat Intel (web)|ReliaQuest GreyMatter DRP|web|-|-|-|https://www.reliaquest.com|Advanced|Brand protection and dark-web threat monitoring (formerly Digital Shadows)
Online Tools & Threat Intel (web)|EclecticIQ Intelligence|web|-|-|-|https://www.eclecticiq.com|Advanced|STIX/TAXII-native threat intelligence platform
Online Tools & Threat Intel (web)|Intel 471|web|-|-|-|https://intel471.com|Advanced|Commercial cybercrime and underground threat intelligence
Online Tools & Threat Intel (web)|IntSights (Rapid7)|web|-|-|-|https://www.rapid7.com|Advanced|External threat protection and dark-web monitoring
Online Tools & Threat Intel (web)|SOCRadar|web|-|-|-|https://socradar.io|Intermediate|Extended threat intel: attack surface, dark web and brand monitoring
Online Tools & Threat Intel (web)|ThreatQ|web|-|-|-|https://www.threatq.com|Advanced|Threat intelligence and security operations platform
Online Tools & Threat Intel (web)|abuse.ch Hunting|web|-|-|-|https://hunting.abuse.ch|Beginner|Hunt across all abuse.ch malware platforms with one query
Online Tools & Threat Intel (web)|APT Groups & Operations|web|-|-|-|https://docs.google.com/spreadsheets/d/1H9_xaxQHpWaa4O_Son4Gx0YOIzlcBWMsdvePFX68EKU|Intermediate|Community spreadsheet of APT threat actors and TTPs
Online Tools & Threat Intel (web)|BrightCloud Threat Intel|web|-|-|-|https://www.brightcloud.com/tools/url-ip-lookup.php|Beginner|URL and IP reputation, category and threat lookup
Online Tools & Threat Intel (web)|CIRCL Hashlookup|web|-|-|-|https://hashlookup.circl.lu|Intermediate|Free public hash lookup for known legitimate software files
Online Tools & Threat Intel (web)|ETDA APT Groups|web|-|-|-|https://apt.etda.or.th|Intermediate|Searchable database of threat-actor groups and their TTPs
Online Tools & Threat Intel (web)|Filesec.io|web|-|-|-|https://filesec.io|Beginner|Reference catalog of risky file extensions and mitigations
Online Tools & Threat Intel (web)|MetaDefender Cloud|web|-|-|-|https://metadefender.opswat.com|Beginner|Multi-engine malware scanning for files, URLs, IPs and hashes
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
Platforms, Labs & Practice (web)|CSI Linux|web|-|-|-|https://csilinux.com|Beginner|Linux distribution built specifically for OSINT and DFIR
Platforms, Labs & Practice (web)|SIFT Workstation|web|-|-|-|https://www.sans.org/tools/sift-workstation/|Intermediate|SANS Linux distribution for digital forensics and incident response
Platforms, Labs & Practice (web)|Qubes OS|web|-|-|-|https://www.qubes-os.org|Advanced|Security-focused desktop OS using VM compartmentalization
Platforms, Labs & Practice (web)|CommandoVM|web|-|-|-|https://github.com/mandiant/commando-vm|Advanced|Mandiant's Windows-based penetration testing distribution
Platforms, Labs & Practice (web)|CTFtime|web|-|-|-|https://ctftime.org|Beginner|Calendar and rankings for Capture The Flag competitions
Platforms, Labs & Practice (web)|HackerOne|web|-|-|-|https://hackerone.com|Intermediate|Bug bounty platform connecting hackers with programs
Platforms, Labs & Practice (web)|Bugcrowd|web|-|-|-|https://www.bugcrowd.com|Intermediate|Bug bounty and vulnerability disclosure platform
Platforms, Labs & Practice (web)|Intigriti|web|-|-|-|https://www.intigriti.com|Intermediate|European bug bounty platform
Platforms, Labs & Practice (web)|YesWeHack|web|-|-|-|https://www.yeswehack.com|Intermediate|Bug bounty and vulnerability disclosure platform
Platforms, Labs & Practice (web)|IntelTechniques|web|-|-|-|https://inteltechniques.com|Intermediate|Michael Bazzell's OSINT tools, training and resources
Platforms, Labs & Practice (web)|Bellingcat Online Investigation Toolkit|web|-|-|-|https://github.com/bellingcat/toolkit|Beginner|Curated list of open-source investigation tools from Bellingcat
Platforms, Labs & Practice (web)|Awesome OSINT (GitHub)|web|-|-|-|https://github.com/jivoi/awesome-osint|Beginner|Community-curated list of OSINT tools and resources
Platforms, Labs & Practice (web)|BlackArch Linux|web|-|-|-|https://blackarch.org|Advanced|Arch-based distro with 2,800+ security tools preinstalled
Platforms, Labs & Practice (web)|Parrot Security OS|web|-|-|-|https://www.parrotsec.org|Beginner|Debian-based security and privacy distribution
Platforms, Labs & Practice (web)|Cybrary|web|-|-|-|https://www.cybrary.it|Beginner|Free and paid cybersecurity courses
Platforms, Labs & Practice (web)|Hacker101|web|-|-|-|https://www.hacker101.com|Beginner|Free HackerOne course library and companion CTF
Platforms, Labs & Practice (web)|Immersive Labs|web|-|-|-|https://www.immersivelabs.com|Intermediate|Hands-on cyber skills platform with labs
Platforms, Labs & Practice (web)|Metasploitable|web|-|-|-|https://docs.rapid7.com/metasploit/metasploitable-2/|Beginner|Intentionally vulnerable Linux VM for Metasploit practice
Platforms, Labs & Practice (web)|OffSec Proving Grounds|web|-|-|-|https://www.offsec.com/labs/proving-grounds/|Intermediate|OSCP-style self-paced practice labs
Platforms, Labs & Practice (web)|OWASP WebGoat|web|-|-|-|https://owasp.org/www-project-webgoat/|Beginner|Deliberately insecure Java web app for AppSec training
Platforms, Labs & Practice (web)|PentesterLab|web|-|-|-|https://pentesterlab.com|Intermediate|Hands-on web-application pentesting training
Platforms, Labs & Practice (web)|pwn.college|web|-|-|-|https://pwn.college|Beginner|Free college-level cybersecurity education from Arizona State University
Platforms, Labs & Practice (web)|Root-Me|web|-|-|-|https://www.root-me.org|Intermediate|500+ security challenges and virtual labs
Platforms, Labs & Practice (web)|VulnYX|web|-|-|-|https://vulnyx.com|Intermediate|Vulnerable-box practice platform with free and premium tiers
Platforms, Labs & Practice (web)|Bugbase|web|-|-|-|https://www.bugbase.ai|Intermediate|Bug bounty and vulnerability disclosure platform
Platforms, Labs & Practice (web)|Disclose.io|web|-|-|-|https://disclose.io|Beginner|Standardized vulnerability-disclosure terms and resources
Platforms, Labs & Practice (web)|HackTrophy|web|-|-|-|https://hacktrophy.com|Intermediate|European bug-bounty platform
Platforms, Labs & Practice (web)|Immunefi|web|-|-|-|https://immunefi.com|Intermediate|Bug-bounty platform focused on Web3 and crypto projects
Platforms, Labs & Practice (web)|Open Bug Bounty|web|-|-|-|https://www.openbugbounty.org|Beginner|Free coordinated-disclosure platform
Platforms, Labs & Practice (web)|Synack|web|-|-|-|https://www.synack.com|Advanced|Crowdsourced, vetted-researcher pentesting platform
Platforms, Labs & Practice (web)|Zerodium|web|-|-|-|https://zerodium.com|Advanced|Commercial zero-day acquisition platform
Platforms, Labs & Practice (web)|Trace Labs|web|-|-|-|https://www.tracelabs.org|Intermediate|OSINT capture-the-flag events in support of missing-persons cases
Platforms, Labs & Practice (web)|OSINT Curious Project|web|-|-|-|https://osintcurio.us|Beginner|OSINT community blog, podcast and training resources
Platforms, Labs & Practice (web)|Sector035 Week in OSINT|web|-|-|-|https://sector035.nl|Beginner|Weekly newsletter rounding up new OSINT tools and techniques
Platforms, Labs & Practice (web)|OSINT Dojo|web|-|-|-|https://osintdojo.com|Beginner|OSINT training platform and challenges
Platforms, Labs & Practice (web)|GIJN|web|-|-|-|https://gijn.org|Beginner|Global Investigative Journalism Network resources
Platforms, Labs & Practice (web)|SANS OSINT|web|-|-|-|https://www.sans.org|Intermediate|Professional OSINT and cybersecurity training courses
Platforms, Labs & Practice (web)|BugBountyHunter|web|-|-|-|https://www.bugbountyhunter.com|Beginner|Web hacking training labs and bug bounty methodology
Platforms, Labs & Practice (web)|PwnedHub|pwnedhub|-|-|git clone https://github.com/practisec/pwnedhub.git|https://github.com/practisec/pwnedhub|Beginner|Intentionally vulnerable web app for hands-on AppSec labs
Platforms, Labs & Practice (web)|Chaos (ProjectDiscovery)|web|-|-|-|https://chaos.projectdiscovery.io|Beginner|Public bug bounty program list and recon datasets
Platforms, Labs & Practice (web)|0xdf hacks stuff|web|-|-|-|https://0xdf.gitlab.io|Intermediate|Detailed Hack The Box and pentesting writeups
Platforms, Labs & Practice (web)|Netlas Cookbook|web|-|-|-|https://academy.netlas.io|Beginner|Free OSINT and internet-scanning automation cookbook
Platforms, Labs & Practice (web)|awesome-pentest (GitHub)|web|-|-|-|https://github.com/enaqx/awesome-pentest|Beginner|Curated list of penetration-testing resources
Platforms, Labs & Practice (web)|awesome-malware-analysis (GitHub)|web|-|-|-|https://github.com/rshipp/awesome-malware-analysis|Intermediate|Curated list of malware-analysis tools and resources
Platforms, Labs & Practice (web)|awesome-incident-response (GitHub)|web|-|-|-|https://github.com/meirwah/awesome-incident-response|Intermediate|Curated list of incident-response tools and resources
Platforms, Labs & Practice (web)|awesome-hacking-resources|web|-|-|-|https://github.com/vitalysim/Awesome-Hacking-Resources|Beginner|Beginner-friendly curated ethical hacking learning resources
Platforms, Labs & Practice (web)|tracelabs/awesome-osint|web|-|-|-|https://github.com/tracelabs/awesome-osint|Beginner|Trace Labs curated OSINT tool list
Platforms, Labs & Practice (web)|dark-web-osint-tools|web|-|-|-|https://github.com/apurvsinghgautam/dark-web-osint-tools|Intermediate|Curated GitHub collection of dark web OSINT tools
Platforms, Labs & Practice (web)|DFW1N-OSINT|web|-|-|-|https://github.com/DFW1N/DFW1N-OSINT|Beginner|Curated GitHub OSINT resource collection
Platforms, Labs & Practice (web)|redteam.to|web|-|-|-|https://redteam.to|Intermediate|Searchable directory of offensive-security tools
Platforms, Labs & Practice (web)|Linux for OSINT (cipher387)|web|-|-|-|https://github.com/cipher387/linux-for-OSINT-21-days|Beginner|Free 21-day course on using Linux for OSINT work
Platforms, Labs & Practice (web)|Python for OSINT (cipher387)|web|-|-|-|https://github.com/cipher387/python-for-OSINT-21-days|Beginner|Free 21-day course on using Python for OSINT work
Platforms, Labs & Practice (web)|osint_stuff_tool_collection (cipher387)|web|-|-|-|https://github.com/cipher387/osint_stuff_tool_collection|Beginner|Large curated collection of niche OSINT tools and links
Platforms, Labs & Practice (web)|Awesome-OSINT-For-Everything (Astrosp)|web|-|-|-|https://github.com/Astrosp/Awesome-OSINT-For-Everything|Beginner|Curated OSINT resource list covering many investigation domains
Platforms, Labs & Practice (web)|sinwindie/OSINT|web|-|-|-|https://github.com/sinwindie/OSINT|Beginner|Curated list of OSINT tools organized by category
Platforms, Labs & Practice (web)|IppSec.rocks|web|-|-|-|https://ippsec.rocks|Beginner|Searchable index of Hack The Box walkthrough videos
Platforms, Labs & Practice (web)|John Hammond (YouTube)|web|-|-|-|https://www.youtube.com/@_JohnHammond|Beginner|Cybersecurity, malware analysis and CTF walkthrough channel
Platforms, Labs & Practice (web)|LiveOverflow (YouTube)|web|-|-|-|https://www.youtube.com/@LiveOverflow|Intermediate|Deep technical binary exploitation and security videos
Platforms, Labs & Practice (web)|NahamSec (YouTube)|web|-|-|-|https://www.youtube.com/@NahamSec|Beginner|Bug bounty recon and web hacking tutorials
Platforms, Labs & Practice (web)|The Cyber Mentor (YouTube)|web|-|-|-|https://www.youtube.com/@TCMSecurityAcademy|Beginner|Practical ethical hacking and AD pentesting courses
Platforms, Labs & Practice (web)|13Cubed (YouTube)|web|-|-|-|https://www.youtube.com/@13Cubed|Intermediate|Digital forensics and incident response (DFIR) tutorials
Geolocation & Image OSINT|TinEye|web|-|-|-|https://tineye.com|Beginner|Reverse image search to find where a photo appears online
Geolocation & Image OSINT|Google Images|web|-|-|-|https://images.google.com|Beginner|Reverse image search
Geolocation & Image OSINT|InVID-WeVerify|web|-|-|-|https://weverify.eu/verification-plugin/|Intermediate|Browser plugin for verifying images and video for journalism/OSINT
Geolocation & Image OSINT|SunCalc|web|-|-|-|https://www.suncalc.org|Beginner|Estimate location and time of day from sun/shadow angle in a photo
Geolocation & Image OSINT|Wikimapia|web|-|-|-|https://wikimapia.org|Beginner|User-annotated satellite map, useful for place identification
Geolocation & Image OSINT|what3words|web|-|-|-|https://what3words.com|Beginner|Convert coordinates to and from 3-word addresses
Geolocation & Image OSINT|Flightradar24|web|-|-|-|https://www.flightradar24.com|Beginner|Live flight tracking
Geolocation & Image OSINT|MarineTraffic|web|-|-|-|https://www.marinetraffic.com|Beginner|Live ship and vessel tracking
Geolocation & Image OSINT|Google Earth Pro|web|-|-|-|https://earth.google.com|Beginner|Advanced satellite and 3D imagery viewer
Geolocation & Image OSINT|Overpass Turbo|web|-|-|-|https://overpass-turbo.eu|Intermediate|Query OpenStreetMap data directly for mapping and investigation
Geolocation & Image OSINT|Sentinel Hub|web|-|-|-|https://www.sentinel-hub.com|Intermediate|Access free Sentinel satellite imagery
Geolocation & Image OSINT|NASA FIRMS|web|-|-|-|https://firms.modaps.eosdis.nasa.gov|Beginner|Near real-time satellite fire and thermal hotspot data
Geolocation & Image OSINT|Mapillary|web|-|-|-|https://www.mapillary.com|Beginner|Crowdsourced street-level imagery
Geolocation & Image OSINT|Zoom Earth|web|-|-|-|https://zoom.earth|Beginner|Real-time satellite imagery and weather tracking
Geolocation & Image OSINT|KartaView|web|-|-|-|https://kartaview.org|Beginner|Crowdsourced street-level imagery (OpenStreetCam)
Geolocation & Image OSINT|ShadowMap|web|-|-|-|https://shadowmap.org|Intermediate|Simulate shadows at a location and time to help verify photos
Geolocation & Image OSINT|GeoSpy|web|-|-|-|https://geospy.ai|Intermediate|AI-assisted geolocation of photos based on visual landmarks
Geolocation & Image OSINT|Yandex Images|web|-|-|-|https://yandex.com/images|Beginner|Reverse image search, often stronger than Google for faces and places
Geolocation & Image OSINT|FOCA|foca|-|-|git clone https://github.com/ElevenPaths/FOCA|https://github.com/ElevenPaths/FOCA|Intermediate|Extract metadata from documents found on a target's website
Geolocation & Image OSINT|FotoForensics|web|-|-|-|https://fotoforensics.com|Beginner|Error-level-analysis image forensics to spot edits
Geolocation & Image OSINT|Forensically|web|-|-|-|https://29a.ch/photo-forensics/|Beginner|Online image forensics suite: clone detection, noise and level analysis
Geolocation & Image OSINT|AI or Not|web|-|-|-|https://www.aiornot.com|Beginner|Check whether an image is likely AI-generated
Geolocation & Image OSINT|Hive Moderation|web|-|-|-|https://hivemoderation.com|Intermediate|AI-generated and manipulated content detection
Geolocation & Image OSINT|Depix|depix|-|-|git clone https://github.com/beurtschipper/Depix|https://github.com/beurtschipper/Depix|Advanced|Recover text hidden behind pixelation in screenshots
Geolocation & Image OSINT|yt-dlp|yt-dlp|yt-dlp|yt-dlp|-|https://github.com/yt-dlp/yt-dlp|Beginner|Download video and audio from thousands of sites for offline analysis
Geolocation & Image OSINT|Sherloq|sherloq|-|-|git clone https://github.com/GuidoBartoli/sherloq|https://github.com/GuidoBartoli/sherloq|Intermediate|Open-source digital image forensics toolset
Geolocation & Image OSINT|Ghiro|web|-|-|-|https://www.getghiro.org|Intermediate|Automated digital image forensics platform
Geolocation & Image OSINT|GeoHints|web|-|-|-|https://geohints.com|Beginner|Reference guide for geolocating images from satellite/street-view clues
Geolocation & Image OSINT|Mylnikov Geolocation|web|-|-|-|https://api.mylnikov.org|Advanced|Look up approximate coordinates for a Wi-Fi access point's BSSID
Geolocation & Image OSINT|GeoGuessr|web|-|-|-|https://www.geoguessr.com|Beginner|Interactive geolocation training and visual-clue practice
Geolocation & Image OSINT|OpenStreetMap|web|-|-|-|https://www.openstreetmap.org|Beginner|Free collaborative world map for mapping and OSINT
Geolocation & Image OSINT|Maxar|web|-|-|-|https://www.maxar.com|Intermediate|High-resolution commercial satellite imagery
Geolocation & Image OSINT|F4map|web|-|-|-|https://demo.f4map.com|Beginner|Interactive 3D world map for building and sightline checks
Geolocation & Image OSINT|Crime Brasil|web|-|-|-|https://crimebrasil.com.br|Beginner|Brazil open crime and accident data by neighborhood and municipality
Geolocation & Image OSINT|Fake Image Detector|web|-|-|-|https://www.fakeimagedetector.com|Beginner|Online manipulation and ELA fake image detector
Geolocation & Image OSINT|Illuminarty|web|-|-|-|https://illuminarty.ai|Beginner|AI-generated image and deepfake detection
Geolocation & Image OSINT|Aletheia (Image Forensics)|web|-|-|-|https://aletheia.ai|Intermediate|Detect manipulated and AI-generated images
Geolocation & Image OSINT|Flickr|web|-|-|-|https://www.flickr.com|Beginner|Photo-sharing platform preserving geolocation and camera EXIF
Geolocation & Image OSINT|Geocreepy|web|-|-|-|https://geocreepy.com|Intermediate|Geolocation aggregator for public geotagged social posts
Geolocation & Image OSINT|Get-Metadata.com|web|-|-|-|https://www.get-metadata.com|Beginner|Online metadata extractor supporting images, PDFs and DOCX
Geolocation & Image OSINT|Imgur|web|-|-|-|https://imgur.com|Beginner|Image hosting useful for meme tracing and reverse image OSINT
Geolocation & Image OSINT|Metadata2Go|web|-|-|-|https://www.metadata2go.com|Beginner|Free online metadata viewer for images, documents and media
Geolocation & Image OSINT|OOSINT Reverse Image|web|-|-|-|https://oosint.com|Beginner|Combined Yandex, Bing and TinEye reverse-image search hub
Geolocation & Image OSINT|OpenRailwayMap|web|-|-|-|https://www.openrailwaymap.org|Beginner|Detailed worldwide rail network, signal and infrastructure map
Geolocation & Image OSINT|Picarta.ai|web|-|-|-|https://picarta.ai|Intermediate|AI-powered photo geolocation predictor
Geolocation & Image OSINT|Pinterest Visual Search|web|-|-|-|https://www.pinterest.com|Beginner|Visual discovery engine useful as an alternate reverse-image source
Geolocation & Image OSINT|Public Transport Maps|web|-|-|-|https://cipher387.github.io/osint_stuff_tool_collection/|Beginner|Curated directory of 20+ country public-transport maps
Geolocation & Image OSINT|Transit Visualisation Client|web|-|-|-|https://tracker.geops.ch|Beginner|Live public transit map covering 700+ cities worldwide
Facial Recognition & People Search|FaceSeek|web|-|-|-|https://faceseek.online|Intermediate|AI-powered reverse face search (authorized use only)
Facial Recognition & People Search|FaceCheck.ID|web|-|-|-|https://facecheck.id|Intermediate|Facial recognition search engine across public web images
Facial Recognition & People Search|PimEyes|web|-|-|-|https://pimeyes.com|Intermediate|Reverse face search engine from photos
Facial Recognition & People Search|Search4faces|web|-|-|-|https://search4faces.com|Intermediate|Face search across VK and Odnoklassniki social networks
Facial Recognition & People Search|face_recognition|py:face_recognition|-|-|pipx install face_recognition|https://github.com/ageitgey/face_recognition|Intermediate|Python facial recognition library and CLI
Facial Recognition & People Search|DeepFace|py:deepface|-|-|python3 -m pip install --user --break-system-packages deepface|https://github.com/serengil/deepface|Intermediate|Python AI face analysis framework (verification, age, attributes)
Facial Recognition & People Search|ThatsThem|web|-|-|-|https://thatsthem.com|Beginner|Free people search by name, email, phone, address or IP
Facial Recognition & People Search|Pipl|web|-|-|-|https://pipl.com|Intermediate|Commercial deep identity and people search engine
Facial Recognition & People Search|BeenVerified|web|-|-|-|https://www.beenverified.com|Beginner|People search and public background-check aggregator
Facial Recognition & People Search|Spokeo|web|-|-|-|https://www.spokeo.com|Beginner|People search aggregator across public records and socials
Facial Recognition & People Search|FastPeopleSearch|web|-|-|-|https://www.fastpeoplesearch.com|Beginner|Free US people, address and phone lookup
Facial Recognition & People Search|WebMii|web|-|-|-|https://webmii.com|Beginner|Public web visibility and people search engine
Facial Recognition & People Search|OSINT Industries|web|-|-|-|https://www.osint.industries|Intermediate|Real-time email, phone and username OSINT lookup platform
Facial Recognition & People Search|IDCrawl|web|-|-|-|https://www.idcrawl.com|Beginner|Free people and username search aggregator
Facial Recognition & People Search|BackgroundChecks.com|web|-|-|-|https://www.backgroundchecks.com|Beginner|US public-records and background-check aggregator
Facial Recognition & People Search|Black Book Online|web|-|-|-|https://www.blackbookonline.info|Beginner|Free US nationwide directory of public-record lookups
Facial Recognition & People Search|Clustrmaps|web|-|-|-|https://clustrmaps.com|Beginner|Public people, phone and address lookup directory
Facial Recognition & People Search|FamilyTreeNow|web|-|-|-|https://www.familytreenow.com|Beginner|Free US genealogy, address, phone and relative search
Facial Recognition & People Search|FullContact|web|-|-|-|https://www.fullcontact.com|Intermediate|Identity-resolution API and person enrichment platform
Mobile Application Security|MobSF|mobsf|-|-|docker pull opensecurity/mobile-security-framework-mobsf|https://github.com/MobSF/Mobile-Security-Framework-MobSF|Intermediate|Automated static/dynamic analysis of Android and iOS apps
Mobile Application Security|Frida|frida|-|-|pipx install frida-tools|https://frida.re|Advanced|Dynamic instrumentation toolkit for apps and native binaries
Mobile Application Security|objection|objection|-|-|pipx install objection|https://github.com/sensepost/objection|Advanced|Runtime mobile exploration built on Frida, no jailbreak/root needed
Mobile Application Security|apktool|apktool|apktool|apktool|-|https://apktool.org|Intermediate|Decode and rebuild Android APK resources
Mobile Application Security|jadx|jadx|jadx|jadx|-|https://github.com/skylot/jadx|Intermediate|Decompile Android APKs into readable Java source
Mobile Application Security|PhoneSploit|phonesploit|-|-|git clone https://github.com/aerosol-can/PhoneSploit|https://github.com/aerosol-can/PhoneSploit|Intermediate|ADB-based Android device testing and exploitation (authorized use)
Mobile Application Security|AhMyth Android RAT|ahmyth|-|-|git clone https://github.com/AhMyth/AhMyth-Android-RAT|https://github.com/AhMyth/AhMyth-Android-RAT|Advanced|Open-source Android remote administration test tool (authorized lab use)
Financial & Public Records Intelligence|OpenCorporates|web|-|-|-|https://opencorporates.com|Beginner|Largest open database of registered companies worldwide
Financial & Public Records Intelligence|opencorporates-cli|opencorporates|-|-|pipx install opencorporates|https://pypi.org/project/opencorporates/|Intermediate|CLI client for querying the OpenCorporates API
Financial & Public Records Intelligence|SEC EDGAR|web|-|-|-|https://www.sec.gov/edgar|Beginner|Search US public company filings
Financial & Public Records Intelligence|Companies House (UK)|web|-|-|-|https://find-and-update.company-information.service.gov.uk|Beginner|Search UK company registration records
Financial & Public Records Intelligence|ICIJ Offshore Leaks Database|web|-|-|-|https://offshoreleaks.icij.org|Intermediate|Search entities named in major financial-leak investigations
Financial & Public Records Intelligence|GLEIF LEI Search|web|-|-|-|https://search.gleif.org|Beginner|Look up Legal Entity Identifiers for companies
Financial & Public Records Intelligence|Aleph (OCCRP)|web|-|-|-|https://aleph.occrp.org|Intermediate|Search global corporate, leak and public-record data for investigative journalism
Financial & Public Records Intelligence|Crunchbase|web|-|-|-|https://www.crunchbase.com|Beginner|Company, funding and startup database
Financial & Public Records Intelligence|FAXVIN|web|-|-|-|https://faxvin.com|Beginner|Free VIN decoder for vehicle specifications
Financial & Public Records Intelligence|AutoCheck|web|-|-|-|https://www.autocheck.com|Beginner|Vehicle history and title check reports by VIN
Financial & Public Records Intelligence|NICB VINCheck|web|-|-|-|https://www.nicb.org/vincheck|Beginner|Check whether a VIN is reported stolen or salvaged
Financial & Public Records Intelligence|Vehicle Number Search Toolbox|web|-|-|-|https://cipher387.github.io/osint_stuff_tool_collection/|Beginner|Multi-country license plate search reference
Financial & Public Records Intelligence|WorldLicensePlates|web|-|-|-|https://www.worldlicenseplates.com|Beginner|Visual reference archive of license plates worldwide
Financial & Public Records Intelligence|Zillow|web|-|-|-|https://www.zillow.com|Beginner|Public property listings, records and value estimates
Financial & Public Records Intelligence|Who Owns What|web|-|-|-|https://whoownswhat.justfix.org|Beginner|Look up a NYC landlord's registered property portfolio
Financial & Public Records Intelligence|FOIA.gov|web|-|-|-|https://www.foia.gov|Beginner|US Freedom of Information Act request portal
Financial & Public Records Intelligence|CourtListener|web|-|-|-|https://www.courtlistener.com|Beginner|Free search of US court opinions and PACER filings
Financial & Public Records Intelligence|OpenSanctions|web|-|-|-|https://www.opensanctions.org|Intermediate|Consolidated database of sanctioned entities from 200+ sources
Financial & Public Records Intelligence|OpenCellID|web|-|-|-|https://www.opencellid.org|Intermediate|Largest open database of cell tower locations
Hardware Hacking|Flipper Zero|web|-|-|-|https://flipperzero.one|Beginner|Portable multi-tool for RFID, sub-GHz, NFC and GPIO testing
Hardware Hacking|HackRF One|web|-|-|-|https://greatscottgadgets.com/hackrf/|Advanced|Software-defined radio for RF signal analysis
Hardware Hacking|Proxmark3|web|-|-|-|https://proxmark.com|Advanced|RFID/NFC card research and testing hardware
Hardware Hacking|USB Rubber Ducky|web|-|-|-|https://hak5.org/products/usb-rubber-ducky|Intermediate|Keystroke-injection USB tool for authorized physical security tests
Hardware Hacking|Bus Pirate|web|-|-|-|http://dangerousprototypes.com/docs/Bus_Pirate|Advanced|Universal serial interface tool for hardware debugging
Hardware Hacking|WiFi Pineapple|web|-|-|-|https://shop.hak5.org/products/wifi-pineapple|Intermediate|Rogue-AP and Wi-Fi auditing platform for authorized testing
Hardware Hacking|Bash Bunny|web|-|-|-|https://shop.hak5.org/products/bash-bunny|Advanced|Multi-function USB attack/automation platform for authorized physical tests
Hardware Hacking|LAN Turtle|web|-|-|-|https://shop.hak5.org/products/lan-turtle|Advanced|Covert network-access and MITM implant for authorized physical tests
Hardware Hacking|RTL-SDR|web|-|-|-|https://www.rtl-sdr.com|Beginner|Budget software-defined radio dongle for RF signal research
Hardware Hacking|Alfa AWUS036ACH|web|-|-|-|https://www.alfa.com.tw|Beginner|Long-range dual-band Wi-Fi adapter popular for wireless auditing
Hardware Hacking|O.MG Cable|web|-|-|-|https://o.mg.lol|Advanced|USB cable with an embedded implant, used in authorized physical red team tests
Social Media & Content Intelligence|Instaloader|instaloader|-|-|pipx install instaloader|https://github.com/instaloader/instaloader|Beginner|Download and archive public Instagram posts, stories and profile data
Social Media & Content Intelligence|Osintgram|osintgram|-|-|git clone https://github.com/Datalux/Osintgram|https://github.com/Datalux/Osintgram|Intermediate|Analyze a public Instagram account's followers, posts and hashtags
Social Media & Content Intelligence|insta-dl|insta-dl|-|-|pipx install instagram-dl|https://pypi.org/project/instagram-dl/|Intermediate|Async Instagram downloader for profiles, reels, stories and comments
Social Media & Content Intelligence|insto|insto|-|-|pipx install insto|https://pypi.org/project/insto/|Intermediate|Interactive Instagram OSINT CLI with snapshots, diffs and Maltego exports
Social Media & Content Intelligence|instagram_monitor|instagram_monitor|-|-|git clone https://github.com/misiektoja/instagram_monitor.git|https://github.com/misiektoja/instagram_monitor|Intermediate|Track public Instagram profile changes with alerts and CSV logs
Social Media & Content Intelligence|Toutatis|toutatis|-|-|pipx install toutatis|https://github.com/megadose/toutatis|Intermediate|Extract public Instagram account details from username or session
Social Media & Content Intelligence|snscrape|snscrape|-|-|pipx install snscrape|https://github.com/JustAnotherArchivist/snscrape|Beginner|Scrape public posts from Twitter/X, Reddit and other social platforms
Social Media & Content Intelligence|Twint|twint|-|-|pipx install twint|https://github.com/twintproject/twint|Intermediate|Legacy Twitter/X OSINT scraping tool (no API needed)
Social Media & Content Intelligence|Twayback|twayback|-|-|pipx install twayback|https://github.com/rhugs/twayback|Beginner|Search Wayback Machine for deleted tweets
Social Media & Content Intelligence|Xquik|web|-|-|-|https://github.com/xquik-dev|Intermediate|X/Twitter data API and MCP tooling
Social Media & Content Intelligence|Twiteur|web|-|-|-|https://twiteur.com|Beginner|Advanced Twitter/X search wrapper with geo, date and filters
Social Media & Content Intelligence|TikTok Scraper|tiktok-scraper|-|-|npm install -g tiktok-scraper|https://github.com/drawrowfly/tiktok-scraper|Intermediate|Extract public TikTok video and profile data
Social Media & Content Intelligence|TikTok Finder Country|web|-|-|-|https://tiktokfindercountry.xyz|Beginner|Look up a public TikTok account's region and language
Social Media & Content Intelligence|SocialBlade|web|-|-|-|https://socialblade.com|Beginner|Public analytics and growth history for YouTube, Twitch and social accounts
Social Media & Content Intelligence|Social Searcher|web|-|-|-|https://www.social-searcher.com|Beginner|Free real-time search across public social media mentions
Social Media & Content Intelligence|Social Mention|web|-|-|-|http://socialmention.com|Beginner|Social media search and sentiment aggregator
Social Media & Content Intelligence|Google Alerts|web|-|-|-|https://www.google.com/alerts|Beginner|Free email alerts when new content matches a search term
Social Media & Content Intelligence|Who Posted What|web|-|-|-|https://whopostedwhat.com|Beginner|Search public Facebook posts by keyword and date range
Social Media & Content Intelligence|Mention|web|-|-|-|https://mention.com|Intermediate|Brand and social media monitoring platform
Social Media & Content Intelligence|Talkwalker|web|-|-|-|https://www.talkwalker.com|Intermediate|Social listening, image-recognition and media monitoring platform
Social Media & Content Intelligence|Brandwatch|web|-|-|-|https://www.brandwatch.com|Advanced|Enterprise social listening and analytics
Social Media & Content Intelligence|Hootsuite|web|-|-|-|https://www.hootsuite.com|Beginner|Social media management and monitoring dashboard
Social Media & Content Intelligence|Foller.me|web|-|-|-|https://foller.me|Beginner|Public Twitter/X profile analytics: bio, languages, hashtags
Social Media & Content Intelligence|SubredditStats|web|-|-|-|https://subredditstats.com|Beginner|Growth, activity and overlap stats for public subreddits
Social Media & Content Intelligence|RedditMetis|web|-|-|-|https://redditmetis.com|Beginner|Summarize a Reddit account's public post and comment history
Social Media & Content Intelligence|Reddit Investigator|web|-|-|-|https://reddit-user-analyser.netlify.app|Beginner|Analyze a Reddit user's public posting habits and stats
Social Media & Content Intelligence|Arctic Shift|arctic_shift|-|-|git clone https://github.com/ArthurHeitmann/arctic_shift.git|https://github.com/ArthurHeitmann/arctic_shift|Intermediate|Access and search archived Reddit datasets via API/web
Social Media & Content Intelligence|PullPush|web|-|-|-|https://pullpush.io|Intermediate|Search and retrieve archived and deleted Reddit posts/comments
Social Media & Content Intelligence|Pushshift API|web|-|-|-|https://pushshift.io|Intermediate|Historical Reddit dataset archive and API
Social Media & Content Intelligence|RedditSearch.io|web|-|-|-|https://redditsearch.io|Beginner|Search archived Reddit submissions and comments
Social Media & Content Intelligence|U-Find|web|-|-|-|https://u-find.com|Beginner|Aggregate a Reddit user's public comments and submissions
Social Media & Content Intelligence|TweetBinder|web|-|-|-|https://www.tweetbinder.com|Intermediate|Analytics dashboards for public Twitter/X hashtags and accounts
Social Media & Content Intelligence|Trends24|web|-|-|-|https://trends24.in|Beginner|Historical Twitter/X trending topics by country
Social Media & Content Intelligence|ExportData|web|-|-|-|https://exportdata.io|Beginner|Export historical tweet, follower and trend data
Social Media & Content Intelligence|Digital Footprint Check|web|-|-|-|https://digitalfootprintcheck.com|Beginner|Free username check across hundreds of public sites
Social Media & Content Intelligence|Discord Lookup|web|-|-|-|https://discordlookup.com|Beginner|Look up basic public info for a Discord user or server ID
Social Media & Content Intelligence|DiscordHistory (Disboard)|web|-|-|-|https://disboard.org|Beginner|Search public Discord servers by topic and tags
Social Media & Content Intelligence|Twitch Search|web|-|-|-|https://www.twitch.tv|Beginner|Search live streams and VODs by category, language and creator
Telegram & Regional OSINT|Telemetr|web|-|-|-|https://telemetr.io|Intermediate|Public analytics for Telegram channels and groups
Telegram & Regional OSINT|TGStat|web|-|-|-|https://tgstat.com|Intermediate|Telegram channel analytics: post stats and audience overlap
Telegram & Regional OSINT|Telepathy|telepathy|-|-|pipx install telepathy|https://github.com/jordanwildon/Telepathy|Intermediate|Telegram OSINT toolkit for archiving and analyzing public channels
Telegram & Regional OSINT|Telethon|py:telethon|-|-|python3 -m pip install --user --break-system-packages telethon|https://github.com/LonamiWebs/Telethon|Intermediate|Python Telegram MTProto API library for scripted OSINT
Telegram & Regional OSINT|TeleGram-OSINTer|telegram-osinter|-|-|git clone https://github.com/Alb-310/TeleGram-OSINTer|https://github.com/Alb-310/TeleGram-OSINTer|Intermediate|Telegram profile and account investigation tool
Telegram & Regional OSINT|Telegago|web|-|-|-|https://cse.google.com/cse?cx=006368593537057042503:efxu7xprihg|Beginner|Google CSE for discovering public Telegram channels and groups
Telegram & Regional OSINT|Telegram Nearby Map|telegram-nearby-map|-|-|git clone https://github.com/tejado/telegram-nearby-map.git|https://github.com/tejado/telegram-nearby-map|Advanced|Map nearby Telegram users on OpenStreetMap
Telegram & Regional OSINT|Telegram Search (Lyzem)|web|-|-|-|https://lyzem.com|Beginner|Search public Telegram messages, groups and channels
Telegram & Regional OSINT|Telerecon|telerecon|-|-|git clone https://github.com/sockysec/Telerecon.git|https://github.com/sockysec/Telerecon|Intermediate|Reconnaissance framework for Telegram investigations
Telegram & Regional OSINT|Teleteg|web|-|-|-|https://teleteg.com|Beginner|Search engine for Telegram channels, groups and bots
Telegram & Regional OSINT|TOsint|tosint|-|-|git clone https://github.com/drego85/tosint.git|https://github.com/drego85/tosint|Intermediate|Extract OSINT metadata from Telegram bots and channels
Telegram & Regional OSINT|Eye of God (Telegram Bot)|web|-|-|-|https://t.me/glazzz_rus_bot|Intermediate|Telegram OSINT bot for phone/email/photo/VK lookups
Telegram & Regional OSINT|CreationDateBot (Telegram)|web|-|-|-|https://t.me/creationdatebot|Beginner|Check approximate creation date of a Telegram account
Telegram & Regional OSINT|SangMataBot (Telegram)|web|-|-|-|https://t.me/SangMataInfo_bot|Beginner|Inspect Telegram username and display-name history
Telegram & Regional OSINT|TelPoisk|web|-|-|-|https://telpoisk.com|Beginner|Russian phone directory and address lookup
Telegram & Regional OSINT|FNS Russia (Tax Service)|web|-|-|-|https://service.nalog.ru|Intermediate|Russian Federal Tax Service INN and business lookup
Telegram & Regional OSINT|RegVK|web|-|-|-|https://regvk.com|Beginner|Check VKontakte (VK) account registration date
Telegram & Regional OSINT|VK.watch|web|-|-|-|https://vk.watch|Intermediate|Archive and comment history lookup for VK profiles
Telegram & Regional OSINT|Nebaz.ru|web|-|-|-|https://nebaz.ru|Intermediate|VKontakte user activity tracking
Telegram & Regional OSINT|220vk.com|web|-|-|-|https://220vk.com|Beginner|VKontakte friend-graph and account OSINT tools
Telegram & Regional OSINT|Georgian OSINT Arsenal|web|-|-|-|https://github.com/rawfilejson/awesome-osint-arsenal|Beginner|500+ curated OSINT resources, registries and portals for Georgia
Blockchain & Crypto Intelligence|Blockchain.com Explorer|web|-|-|-|https://www.blockchain.com/explorer|Beginner|Browse Bitcoin blocks, addresses and transactions
Blockchain & Crypto Intelligence|Etherscan|web|-|-|-|https://etherscan.io|Beginner|Ethereum blockchain explorer
Blockchain & Crypto Intelligence|etherscan-py|py:etherscan|-|-|python3 -m pip install --user --break-system-packages etherscan-python|https://github.com/pcko1/etherscan-python|Intermediate|Python wrapper for the Etherscan blockchain API
Blockchain & Crypto Intelligence|BscScan|web|-|-|-|https://bscscan.com|Beginner|Binance Smart Chain explorer
Blockchain & Crypto Intelligence|PolygonScan|web|-|-|-|https://polygonscan.com|Beginner|Polygon (MATIC) blockchain explorer
Blockchain & Crypto Intelligence|Orbit|orbit|-|-|git clone https://github.com/s0md3v/Orbit|https://github.com/s0md3v/Orbit|Intermediate|Investigate a Bitcoin address's transaction history
Blockchain & Crypto Intelligence|WalletExplorer|web|-|-|-|https://www.walletexplorer.com|Intermediate|Cluster Bitcoin addresses by likely owning entity
Blockchain & Crypto Intelligence|Breadcrumbs|web|-|-|-|https://www.breadcrumbs.app|Intermediate|Free visual tool for tracing cryptocurrency transaction flows
Blockchain & Crypto Intelligence|MetaSleuth|web|-|-|-|https://metasleuth.io|Intermediate|Trace and visualize cryptocurrency transactions
Blockchain & Crypto Intelligence|OXT|web|-|-|-|https://oxt.me|Intermediate|Bitcoin transaction graph explorer with address clustering
Blockchain & Crypto Intelligence|Arkham Intelligence|web|-|-|-|https://www.arkhamintelligence.com|Intermediate|On-chain entity labeling and historical fund-flow analysis
Blockchain & Crypto Intelligence|Dune Analytics|web|-|-|-|https://dune.com|Intermediate|Run SQL queries over indexed blockchain data
Blockchain & Crypto Intelligence|Bitquery|web|-|-|-|https://bitquery.io|Advanced|Blockchain data APIs for on-chain investigation
Blockchain & Crypto Intelligence|Chainabuse|web|-|-|-|https://www.chainabuse.com|Beginner|Public database of reported cryptocurrency scams
Blockchain & Crypto Intelligence|Elliptic|web|-|-|-|https://www.elliptic.co|Advanced|Commercial crypto financial-crime detection and investigation
Blockchain & Crypto Intelligence|Chainalysis Reactor|web|-|-|-|https://www.chainalysis.com|Advanced|Commercial blockchain investigation platform
Blockchain & Crypto Intelligence|TRM Labs|web|-|-|-|https://www.trmlabs.com|Advanced|Commercial crypto compliance and investigation platform
Blockchain & Crypto Intelligence|BinCheck|web|-|-|-|https://www.bincheck.io|Beginner|Look up a card issuer, bank and country from its BIN
Transparency & Leak Archives|WikiLeaks|web|-|-|-|https://wikileaks.org|Beginner|Archive of leaked government and corporate documents
Transparency & Leak Archives|DDoSecrets|web|-|-|-|https://ddosecrets.com|Intermediate|Nonprofit library of leaked datasets for journalists and researchers
Transparency & Leak Archives|Cryptome|web|-|-|-|https://cryptome.org|Intermediate|Long-running archive of leaked and restricted documents since 1996
Transparency & Leak Archives|The Intercept|web|-|-|-|https://theintercept.com|Beginner|Investigative journalism outlet and public document releases
Transparency & Leak Archives|SecureDrop|web|-|-|-|https://securedrop.org|Beginner|Open-source whistleblower submission system used by newsrooms
Transparency & Leak Archives|DocumentCloud|web|-|-|-|https://www.documentcloud.org|Beginner|Upload, annotate and publish primary-source documents
Transparency & Leak Archives|Wayback Machine|web|-|-|-|https://web.archive.org|Beginner|The Internet Archive's web page history
Transparency & Leak Archives|FBI Vault|web|-|-|-|https://vault.fbi.gov|Beginner|FBI's electronic reading room of declassified records
Transparency & Leak Archives|CIA Reading Room|web|-|-|-|https://www.cia.gov/readingroom/|Beginner|Declassified CIA documents
Transparency & Leak Archives|NSA Declassified|web|-|-|-|https://www.nsa.gov/Helpful-Links/NSA-FOIA/Declassification-Transparency-Initiatives/|Beginner|Declassified NSA historical records and FOIA releases
Transparency & Leak Archives|PACER|web|-|-|-|https://pacer.uscourts.gov|Beginner|US federal court electronic records (paid per-page access)
Transparency & Leak Archives|Archive.today|web|-|-|-|https://archive.ph|Beginner|On-demand page archiving, including pages the Wayback Machine can't capture
Transparency & Leak Archives|Memento Time Travel|web|-|-|-|https://timetravel.mementoweb.org|Beginner|Search across multiple web archives at once
Transparency & Leak Archives|Epstein Exposed|web|-|-|-|https://epsteinexposed.com|Beginner|Searchable public database of released DOJ case documents
Social Engineering (Authorized Testing)|Social-Engineer Toolkit (SET)|setoolkit|set|-|-|https://github.com/trustedsec/social-engineer-toolkit|Intermediate|Classic framework for authorized social-engineering test scenarios
Social Engineering (Authorized Testing)|King Phisher|king-phisher|-|-|-|https://github.com/rsmusllp/king-phisher|Intermediate|Phishing campaign toolkit for authorized security-awareness testing
Social Engineering (Authorized Testing)|Zphisher|zphisher|-|-|git clone https://github.com/htr-tech/zphisher|https://github.com/htr-tech/zphisher|Intermediate|Automated phishing-simulation templates for authorized testing
Social Engineering (Authorized Testing)|NexPhisher|nexphisher|-|-|git clone https://github.com/htr-tech/nexphisher|https://github.com/htr-tech/nexphisher|Intermediate|Multi-platform phishing simulation tool (authorized labs only)
Social Engineering (Authorized Testing)|Storm-Breaker|storm-breaker|-|-|git clone https://github.com/ultrasecurity/Storm-Breaker|https://github.com/ultrasecurity/Storm-Breaker|Intermediate|Social engineering test framework for authorized simulations
Social Engineering (Authorized Testing)|Evilginx2|evilginx|-|-|go install github.com/kgretzky/evilginx2@latest|https://github.com/kgretzky/evilginx2|Advanced|Reverse-proxy MITM framework for authorized red-team MFA tests
Social Engineering (Authorized Testing)|Modlishka|modlishka|-|-|go install github.com/drk1wi/Modlishka@latest|https://github.com/drk1wi/Modlishka|Advanced|Flexible reverse-proxy phishing simulation framework
Social Engineering (Authorized Testing)|SocialFish|socialfish|-|-|git clone https://github.com/UndeadSec/SocialFish|https://github.com/UndeadSec/SocialFish|Intermediate|Educational phishing simulation and awareness toolkit
Social Engineering (Authorized Testing)|AdvPhishing|advphishing|-|-|git clone https://github.com/Ignitetch/AdvPhishing|https://github.com/Ignitetch/AdvPhishing|Intermediate|Authorized phishing simulation framework
Social Engineering (Authorized Testing)|URLCADIZ|urlcadiz|-|-|git clone https://github.com/PerezMascato/URLCADIZ|https://github.com/PerezMascato/URLCADIZ|Beginner|URL masking utility for authorized awareness testing
Social Engineering (Authorized Testing)|BlackEye|blackeye|-|-|git clone https://github.com/An0nUD4Y/blackeye.git|https://github.com/An0nUD4Y/blackeye|Intermediate|Phishing template builder for authorized lab simulations
Social Engineering (Authorized Testing)|Seeker|seeker|-|-|git clone https://github.com/thewhiteh4t/seeker.git|https://github.com/thewhiteh4t/seeker|Intermediate|Authorized social-engineering GPS geolocation test tool
Bug Bounty Recon Automation|assetfinder|assetfinder|-|-|go install github.com/tomnomnom/assetfinder@latest|https://github.com/tomnomnom/assetfinder|Beginner|Find domains and subdomains related to a given domain
Bug Bounty Recon Automation|Findomain|findomain|-|-|-|https://github.com/Findomain/Findomain|Intermediate|Cross-platform subdomain enumerator with monitoring
Bug Bounty Recon Automation|massdns|massdns|-|-|-|https://github.com/blechschmidt/massdns|Advanced|High-performance DNS resolver for bulk lookups
Bug Bounty Recon Automation|altdns|altdns|-|-|pipx install py-altdns|https://github.com/infosec-au/altdns|Intermediate|Generate subdomain permutations for discovery
Bug Bounty Recon Automation|gau (getallurls)|gau|-|-|go install github.com/lc/gau/v2/cmd/gau@latest|https://github.com/lc/gau|Beginner|Fetch known URLs for a domain from OTX, Wayback and Common Crawl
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
Bug Bounty Recon Automation|uncover|uncover|-|-|go install github.com/projectdiscovery/uncover/cmd/uncover@latest|https://github.com/projectdiscovery/uncover|Intermediate|Quickly find exposed hosts via Shodan, Censys and similar engines
Bug Bounty Recon Automation|smap|smap|-|-|go install github.com/s0md3v/smap/cmd/smap@latest|https://github.com/s0md3v/smap|Intermediate|Drop-in Nmap replacement powered by Shodan data
Bug Bounty Recon Automation|Naabu|naabu|-|-|go install github.com/projectdiscovery/naabu/v2/cmd/naabu@latest|https://github.com/projectdiscovery/naabu|Intermediate|Fast port scanner from the ProjectDiscovery toolchain
Bug Bounty Recon Automation|AutoRecon|autorecon|-|-|pipx install git+https://github.com/Tib3rius/AutoRecon|https://github.com/Tib3rius/AutoRecon|Intermediate|Multi-threaded network reconnaissance and enumeration framework
Bug Bounty Recon Automation|reconFTW|reconftw|-|-|git clone https://github.com/six2dez/reconftw|https://github.com/six2dez/reconftw|Advanced|Full-pipeline domain recon: subdomains, ports and vulnerability scans
Bug Bounty Recon Automation|Axiom|axiom|-|-|git clone https://github.com/pry0cc/axiom|https://github.com/pry0cc/axiom|Advanced|Dynamic cloud infrastructure framework for parallel recon
Bug Bounty Recon Automation|git-hound|git-hound|-|-|go install github.com/tillson/git-hound@latest|https://github.com/tillson/git-hound|Intermediate|Find sensitive data exposed via GitHub code search
Bug Bounty Recon Automation|URLCrazy|urlcrazy|-|-|git clone https://github.com/urbanadventurer/urlcrazy|https://github.com/urbanadventurer/urlcrazy|Beginner|Generate and check domain typosquats
Bug Bounty Recon Automation|linkedin2username|linkedin2username|-|-|git clone https://github.com/initstring/linkedin2username|https://github.com/initstring/linkedin2username|Intermediate|Generate likely usernames from a target company's LinkedIn employee list
Bug Bounty Recon Automation|CrossLinked|crosslinked|-|-|pipx install crosslinked|https://github.com/m8sec/CrossLinked|Intermediate|Enumerate employee names from LinkedIn for authorized AD testing
Bug Bounty Recon Automation|anew|anew|-|-|go install github.com/tomnomnom/anew@latest|https://github.com/tomnomnom/anew|Beginner|Append new lines from stdin to a file, skipping duplicates
Bug Bounty Recon Automation|gf|gf|-|-|go install github.com/tomnomnom/gf@latest|https://github.com/tomnomnom/gf|Beginner|Grep wrapper with saved patterns for bug-bounty triage
Bug Bounty Recon Automation|gron|gron|gron|gron|-|https://github.com/tomnomnom/gron|Beginner|Flatten JSON into greppable lines and back
Bug Bounty Recon Automation|meg|meg|-|-|go install github.com/tomnomnom/meg@latest|https://github.com/tomnomnom/meg|Beginner|Fetch many paths for many hosts without flooding targets
Bug Bounty Recon Automation|jq|jq|jq|jq|-|https://jqlang.github.io/jq/|Beginner|Command-line JSON processor for parsing API and tool output
Bug Bounty Recon Automation|ripgrep|rg|ripgrep|ripgrep|-|https://github.com/BurntSushi/ripgrep|Beginner|Extremely fast recursive text search
Bug Bounty Recon Automation|Interlace|interlace|-|-|git clone https://github.com/codingo/Interlace|https://github.com/codingo/Interlace|Intermediate|Run single-threaded CLI tools as parallel jobs
AI-Powered OSINT & Research|OpenCV|py:cv2|-|-|python3 -m pip install --user --break-system-packages opencv-python|https://opencv.org|Intermediate|Open-source computer vision library for image/video analysis
AI-Powered OSINT & Research|ReconAIzer|reconaizer|-|-|git clone https://github.com/hisxo/ReconAIzer|https://github.com/hisxo/ReconAIzer|Intermediate|AI-enhanced Burp Suite extension for web reconnaissance
AI-Powered OSINT & Research|HARPA AI|web|-|-|-|https://harpa.ai|Beginner|AI browser automation agent for web monitoring and OSINT
AI-Powered OSINT & Research|Claude|web|-|-|-|https://claude.ai|Beginner|AI assistant for reasoning, code and document analysis
AI-Powered OSINT & Research|ChatGPT|web|-|-|-|https://chat.openai.com|Beginner|OpenAI conversational AI assistant for research and scripting
AI-Powered OSINT & Research|Perplexity AI|web|-|-|-|https://www.perplexity.ai|Beginner|AI search engine with real-time cited sources for OSINT
AI-Powered OSINT & Research|Google Gemini|web|-|-|-|https://gemini.google.com|Beginner|Google AI assistant with live web search and multimodal analysis
AI-Powered OSINT & Research|DeepSeek|web|-|-|-|https://chat.deepseek.com|Beginner|Open-weight reasoning AI model and chat interface
AI-Powered OSINT & Research|Grok|web|-|-|-|https://x.com/grok|Beginner|AI assistant integrated with real-time X/Twitter data
AI-Powered OSINT & Research|Microsoft Copilot|web|-|-|-|https://copilot.microsoft.com|Beginner|AI assistant with Bing web-search integration
AI-Powered OSINT & Research|NotebookLM|web|-|-|-|https://notebooklm.google.com|Beginner|Source-grounded AI notebook for analyzing investigation documents
AI-Powered OSINT & Research|Phind|web|-|-|-|https://www.phind.com|Beginner|AI search engine built for developers and technical research
AI-Powered OSINT & Research|HuggingChat|web|-|-|-|https://huggingface.co/chat|Beginner|Open-source AI chat hosting community models
All-in-One Frameworks & Wordlists|fsociety|fsociety|-|-|git clone https://github.com/Manisso/fsociety|https://github.com/Manisso/fsociety|Beginner|All-in-one penetration testing framework pack
All-in-One Frameworks & Wordlists|Hackingtool|hackingtool|-|-|git clone https://github.com/Z4nzu/hackingtool|https://github.com/Z4nzu/hackingtool|Beginner|All-in-one launcher bundling 100+ security tools
All-in-One Frameworks & Wordlists|Lazy Script (lscript)|lscript|-|-|git clone https://github.com/arismelachroinos/lscript|https://github.com/arismelachroinos/lscript|Beginner|Automated Kali penetration-testing helper menu
All-in-One Frameworks & Wordlists|Osmedeus|osmedeus|-|-|git clone https://github.com/j3ssie/osmedeus|https://github.com/j3ssie/osmedeus|Advanced|Full automated offensive security and recon workflow engine
All-in-One Frameworks & Wordlists|RockYou Wordlist|/usr/share/wordlists/rockyou.txt,/usr/share/wordlists/rockyou.txt.gz|wordlists|-|-|https://github.com/brannondorsey/naive-hashcat/releases|Beginner|Classic leaked password wordlist preinstalled in Kali
All-in-One Frameworks & Wordlists|Weakpass|web|-|-|-|https://weakpass.com|Beginner|Massive downloadable collection of password wordlists
OSINT APIs & Browser Extensions|WhoisXML API|web|-|-|-|https://www.whoisxmlapi.com|Intermediate|Domain, WHOIS, DNS and IP intelligence APIs
OSINT APIs & Browser Extensions|Claude-OSINT|claude-osint|-|-|git clone https://github.com/elementalsouls/Claude-OSINT|https://github.com/elementalsouls/Claude-OSINT|Intermediate|Paired Claude skills for OSINT recon (90+ modules)
OSINT APIs & Browser Extensions|Search by Image|web|-|-|-|https://github.com/dessant/search-by-image|Beginner|Multi-engine reverse image search browser extension
OSINT APIs & Browser Extensions|EXIF Viewer (Extension)|web|-|-|-|https://chromewebstore.google.com/search/exif%20viewer|Beginner|Browser extension to inspect image EXIF metadata inline
OSINT APIs & Browser Extensions|User-Agent Switcher|web|-|-|-|https://add0n.com/useragent-switcher.html|Beginner|Browser extension to spoof browser User-Agent headers
OSINT APIs & Browser Extensions|FoxyProxy|web|-|-|-|https://getfoxyproxy.org|Beginner|Fast proxy-switching browser extension for Burp/ZAP/Tor
OSINT APIs & Browser Extensions|Mitaka|web|-|-|-|https://github.com/ninoseki/mitaka|Beginner|Browser extension to pivot highlighted IoCs across OSINT engines
DB
}

# ----------------------------------------------------------------------------
# Helpers
# ----------------------------------------------------------------------------
have()  { command -v "$1" >/dev/null 2>&1; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

ui_info() { printf '  %s◆%s %s\n' "$C" "$N" "$*"; }
ui_ok()   { printf '  %s✓%s %s\n' "$G" "$N" "$*"; }
ui_warn() { printf '  %s▲%s %s\n' "$Y" "$N" "$*"; }
ui_err()  { printf '  %s✗%s %s\n' "$R" "$N" "$*"; }

pause() {
  printf '\n'
  read -r -p "  ${S}Press Enter to continue...${N} " _ || true
}

confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  local a
  read -r -p "  ${Y}?${N} $1 ${D}[y/N]${N} " a || return 1
  case "$a" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

priv() {
  if [ "$(id -u)" -eq 0 ]; then "$@"
  elif have sudo; then sudo "$@"
  else ui_err "Need root or sudo to run: $*"; return 1; fi
}

open_url() {
  if   have xdg-open;     then xdg-open "$1" >/dev/null 2>&1 &
  elif have open;         then open "$1"
  elif have wslview;      then wslview "$1"
  elif have explorer.exe; then explorer.exe "$1" >/dev/null 2>&1 &
  else ui_info "Open this link: ${C}${U}$1${N}"; fi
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

cache_status() {
  T_STAT=()
  local i rc
  for ((i=0; i<TOTAL; i++)); do
    check_installed "${T_BIN[$i]}"; rc=$?
    T_STAT[$i]=$rc
  done
}

refresh_status_idx() {
  local i=$1 rc
  check_installed "${T_BIN[$i]}"; rc=$?
  T_STAT[$i]=$rc
}

load_db() {
  T_CAT=(); T_NAME=(); T_BIN=(); T_APT=(); T_BREW=(); T_ALT=(); T_URL=(); T_LVL=(); T_DESC=()
  local c n b a br al u l d
  while IFS='|' read -r c n b a br al u l d; do
    [ -z "$c" ] && continue
    T_CAT+=("$c"); T_NAME+=("$n"); T_BIN+=("$b"); T_APT+=("$a"); T_BREW+=("$br")
    T_ALT+=("$al"); T_URL+=("$u"); T_LVL+=("$l"); T_DESC+=("$d")
  done < <(tools_db | awk -F'|' 'NF>=9 && !seen[tolower($2)]++')
  TOTAL=${#T_NAME[@]}
  CATS=()
  local line
  while IFS= read -r line; do CATS+=("$line"); done < <(tools_db | awk -F'|' 'NF>=9 && !s[$1]++ {print $1}')
  cache_status
}

cat_indices() { local i; for ((i=0; i<TOTAL; i++)); do [ "${T_CAT[$i]}" = "$1" ] && echo "$i"; done; }

status_icon() {
  case "${T_STAT[$1]}" in
    0) printf '%s●%s' "$G" "$N" ;;
    2) printf '%s◇%s' "$C" "$N" ;;
    *) printf '%s○%s' "$R" "$N" ;;
  esac
}

status_badge() {
  case "${T_STAT[$1]}" in
    0) printf '%s%s● INSTALLED%s' "$B" "$G" "$N" ;;
    2) printf '%s%s◇ WEB RESOURCE%s' "$B" "$C" "$N" ;;
    *) printf '%s%s○ NOT INSTALLED%s' "$B" "$R" "$N" ;;
  esac
}

level_tag() {
  case "$1" in
    Beginner)     printf '%s%-12s%s' "$G" "$1" "$N" ;;
    Intermediate) printf '%s%-12s%s' "$Y" "$1" "$N" ;;
    *)            printf '%s%-12s%s' "$M" "$1" "$N" ;;
  esac
}

level_badge() {
  case "$1" in
    Beginner)     printf '%s● Beginner%s' "$G" "$N" ;;
    Intermediate) printf '%s● Intermediate%s' "$Y" "$N" ;;
    *)            printf '%s● Advanced%s' "$M" "$N" ;;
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
  [ "${T_BIN[$i]}" = "web" ] && { echo "Online resource (opens in browser)"; return; }
  [ "${T_APT[$i]}"  != "-" ] && out="apt: ${T_APT[$i]}   "
  [ "${T_BREW[$i]}" != "-" ] && out="${out}brew: ${T_BREW[$i]}   "
  [ "${T_ALT[$i]}"  != "-" ] && out="${out}other: ${T_ALT[$i]}"
  [ -z "$out" ] && out="Manual install (see website)"
  echo "$out"
}

install_tool() {
  local i=$1 name="${T_NAME[$i]}" a="${T_APT[$i]}" br="${T_BREW[$i]}" al="${T_ALT[$i]}" u="${T_URL[$i]}"
  if [ "${T_BIN[$i]}" = "web" ]; then open_url "$u"; return 0; fi
  if check_installed "${T_BIN[$i]}"; then
    refresh_status_idx "$i"
    ui_ok "$name is already installed."
    return 0
  fi

  if have apt-get && [ "$a" != "-" ]; then
    if [ "$APT_UPDATED" -eq 0 ]; then priv apt-get update; APT_UPDATED=1; fi
    ui_info "Running: ${W}apt-get install -y $a${N}"
    if priv apt-get install -y "$a"; then refresh_status_idx "$i"; return 0; fi
  elif have brew && [ "$br" != "-" ]; then
    ui_info "Running: ${W}brew install $br${N}"
    if brew install "$br"; then refresh_status_idx "$i"; return 0; fi
  fi

  if [ "$al" != "-" ]; then
    case "$al" in
      pipx\ *)   have pipx   || ui_warn "pipx required: 'sudo apt install pipx' (or 'brew install pipx'), then 'pipx ensurepath'." ;;
      go\ *)     have go     || ui_warn "Go required: 'sudo apt install golang' (or 'brew install go')." ;;
      cargo\ *)  have cargo  || ui_warn "Rust required: https://rustup.rs" ;;
      gem\ *)    have gem    || ui_warn "Ruby required: 'sudo apt install ruby'." ;;
      npm\ *)    have npm    || ui_warn "Node.js/npm required first." ;;
      docker\ *) have docker || ui_warn "Docker required first." ;;
    esac
    ui_info "Running: ${W}$al${N}"
    if eval "$al"; then
      refresh_status_idx "$i"
      ui_info "If '$name' is not found, add to PATH: export PATH=\"\$PATH:\$HOME/.local/bin:\$HOME/go/bin:\$HOME/.cargo/bin\""
      return 0
    fi
  fi
  ui_err "No automatic install available for $name on this system."
  ui_info "Manual install / docs: ${C}${U}$u${N}"
  return 1
}

install_missing() {
  local missing=() i
  for i in "$@"; do
    [ "${T_BIN[$i]}" = "web" ] && continue
    [ "${T_STAT[$i]}" -ne 0 ] && missing+=("$i")
  done
  if [ ${#missing[@]} -eq 0 ]; then ui_ok "Everything here is already installed."; return; fi
  ui_info "Will install ${B}${W}${#missing[@]}${N} tool(s):"
  for i in "${missing[@]}"; do printf '    %s▸%s %s\n' "$C" "$N" "${T_NAME[$i]}"; done
  confirm "Proceed with installation?" || return
  local ok=0 fail=0
  for i in "${missing[@]}"; do
    printf '\n  %s━━ %s%s%s\n' "$C" "$B$W" "${T_NAME[$i]}" "$N"
    if install_tool "$i"; then ok=$((ok+1)); else fail=$((fail+1)); fi
  done
  printf '\n'
  ui_ok "Done: ${G}${ok} installed${N}, ${R}${fail} need manual attention${N}."
}

run_tool() {
  local i=$1 spec="${T_BIN[$i]}" b found=""
  if [ "$spec" = "web" ]; then open_url "${T_URL[$i]}"; return; fi
  local IFS=','
  for b in $spec; do
    case "$b" in py:*|/*) ;; *) if have "$b"; then found="$b"; break; fi ;; esac
  done
  if [ -z "$found" ]; then ui_warn "Not installed (or nothing to launch). Press [i] to install or [o] for docs."; return; fi
  case " $GUI_TOOLS " in
    *" $found "*) ui_ok "Launching ${W}$found${N}..."; nohup "$found" >/dev/null 2>&1 & ;;
    *) ui_info "Showing: ${W}$found --help${N} ${D}(press [m] for full man page)${N}\n"
       "$found" --help 2>&1 | ${PAGER:-less} ;;
  esac
}

# ----------------------------------------------------------------------------
# UI Engine
# ----------------------------------------------------------------------------
term_cols() {
  local line
  line=$( { stty size </dev/tty; } 2>/dev/null ) || return 0
  printf '%s' "${line#* }"
}

box_width() {
  local w; w=$(term_cols)
  [ -z "$w" ] && w=84
  [ "$w" -gt 104 ] && w=104
  [ "$w" -lt 60 ]  && w=60
  echo "$w"
}

repeat() {
  local ch="$1" n="$2" s=""
  [ "$n" -gt 0 ] || return
  printf -v s '%*s' "$n" ''
  printf '%s' "${s// /$ch}"
}

strip_ansi() {
  local s="$1" esc=$'\033' prefix rest
  while [[ "$s" == *"$esc["* ]]; do
    prefix="${s%%"$esc["*}"
    rest="${s#*"$esc["}"
    rest="${rest#*m}"
    s="${prefix}${rest}"
  done
  printf '%s' "$s"
}

trunc() {
  local s="$1" max="$2"
  [ "$max" -lt 4 ] && max=4
  if [ "${#s}" -gt "$max" ]; then
    printf '%s…' "${s:0:$((max-1))}"
  else
    printf '%s' "$s"
  fi
}

rule() {
  local w; w=$(box_width)
  printf '  %s%s%s\n' "$S" "$(repeat '─' $((w-4)))" "$N"
}

section_header() {
  local title="$1" right="${2:-}" w dash_len
  w=$(box_width)
  if [ -n "$right" ]; then
    dash_len=$(( w - 8 - ${#title} - ${#right} ))
    [ "$dash_len" -lt 2 ] && dash_len=2
    printf '\n  %s◆%s %s%s%s %s%s%s %s%s%s\n' \
      "$C" "$N" "$B$W" "$title" "$N" "$S" "$(repeat '─' "$dash_len")" "$N" "$S" "$right" "$N"
  else
    dash_len=$(( w - 7 - ${#title} ))
    [ "$dash_len" -lt 2 ] && dash_len=2
    printf '\n  %s◆%s %s%s%s %s%s%s\n' \
      "$C" "$N" "$B$W" "$title" "$N" "$S" "$(repeat '─' "$dash_len")" "$N"
  fi
}

box_center() {
  local text="$1" fixed_len="${2:-}" w inner plain len pad lpad rpad
  w=$(box_width); inner=$((w-4))
  if [ -n "$fixed_len" ]; then
    len=$fixed_len
  else
    plain=$(strip_ansi "$text")
    len=${#plain}
  fi
  pad=$(( inner - len )); [ "$pad" -lt 0 ] && pad=0
  lpad=$(( pad / 2 )); rpad=$(( pad - lpad ))
  printf '  %s│%s%*s%s%*s%s│%s\n' "$S" "$N" "$lpad" '' "$text" "$rpad" '' "$S" "$N"
}

progress_bar() {
  local ok=$1 tot=$2 width=${3:-8} filled=0 empty color
  if [ "$tot" -gt 0 ]; then
    filled=$(( (ok * width + tot / 2) / tot ))
    [ "$filled" -gt "$width" ] && filled=$width
  fi
  empty=$(( width - filled ))
  if   [ "$tot" -eq 0 ];     then color="$S"
  elif [ "$ok" -eq 0 ];      then color="$R"
  elif [ "$ok" -eq "$tot" ]; then color="$G"
  else                            color="$Y"
  fi
  printf '%s%s%s%s%s' "$color" "$(repeat '█' "$filled")" "$K" "$(repeat '░' "$empty")" "$N"
}

ready_count() {
  local ok=$1 tot=$2 color
  if   [ "$tot" -eq 0 ];     then color="$S"
  elif [ "$ok" -eq 0 ];      then color="$R"
  elif [ "$ok" -eq "$tot" ]; then color="$G"
  else                            color="$Y"
  fi
  printf '%s%3d/%-3d%s' "$color" "$ok" "$tot" "$N"
}

key_hint() {
  local k="$1" label="$2" width="${3:-0}" pad=0
  printf '%s[%s%s%s%s]%s %s' "$S" "$N$B$C" "$k" "$N" "$S" "$N" "$label"
  if [ "$width" -gt 0 ]; then
    pad=$(( width - ${#k} - ${#label} - 3 ))
    [ "$pad" -gt 0 ] && printf '%*s' "$pad" ''
  fi
}

prompt_read() {
  local prompt_var="$1"
  printf '\n'
  read -r -p "  ${B}${C}cybertoolkit${N} ${M}❯${N} " "$prompt_var"
}

banner() {
  [ -t 1 ] && clear 2>/dev/null
  local w real_cols idx=0 l
  w=$(box_width)
  real_cols=$(term_cols)
  [ -z "$real_cols" ] && real_cols=84

  printf '\n  %s╭%s╮%s\n' "$S" "$(repeat '─' $((w-4)))" "$N"
  if [ "$real_cols" -ge $((LOGO_WIDTH + 6)) ]; then
    box_center ""
    for l in "${LOGO[@]}"; do
      box_center "${B}${LOGO_GRAD[$idx]}${l}${N}" "$LOGO_WIDTH"
      idx=$((idx+1))
    done
    box_center ""
    box_center "${C}◆${N}  ${B}${W}CYBERTOOLKIT${N}  ${S}v$VERSION${N}  ${S}·${N}  ${D}Toolkit Created By Selash Sunny${N}  ${C}◆${N}"
    box_center "${B}${W}$TOTAL${N} ${S}tools across${N} ${B}${W}${#CATS[@]}${N} ${S}categories  ·  Authorized Use Only${N}"
  else
    box_center "${C}◆${N}  ${B}${C}C Y B E R T O O L K I T${N}  ${C}◆${N}"
    box_center "${S}v$VERSION  ·${N}  ${W}$TOTAL${N} ${S}tools ·${N} ${W}${#CATS[@]}${N} ${S}categories${N}"
  fi
  printf '  %s╰%s╯%s\n' "$S" "$(repeat '─' $((w-4)))" "$N"
}

# ----------------------------------------------------------------------------
# Interactive Views
# ----------------------------------------------------------------------------
tool_menu() {
  local i=$1 ch
  while true; do
    banner
    section_header "TOOL DETAILS" "${T_CAT[$i]}"
    printf '\n'
    printf '  %s┃%s  %s%s%s   %s\n' "$C" "$N" "$B$W" "${T_NAME[$i]}" "$N" "$(status_badge "$i")"
    printf '  %s┃%s  %s\n' "$C" "$N" "$(level_badge "${T_LVL[$i]}")"
    printf '  %s┃%s\n' "$S" "$N"
    printf '  %s┃%s  %s%-10s%s %s\n' "$S" "$N" "$D" "Category" "$N" "${T_CAT[$i]}"
    printf '  %s┃%s  %s%-10s%s %s\n' "$S" "$N" "$D" "About"    "$N" "${T_DESC[$i]}"
    printf '  %s┃%s  %s%-10s%s %s%s%s%s\n' "$S" "$N" "$D" "Website" "$N" "$C" "$U" "${T_URL[$i]}" "$N"
    printf '  %s┃%s  %s%-10s%s %s\n' "$S" "$N" "$D" "Install"  "$N" "$(install_hint "$i")"
    printf '\n'
    rule
    printf '  %s   %s   %s   %s   %s\n' \
      "$(key_hint i Install)" "$(key_hint r "Run / Open")" "$(key_hint m "Man Page")" \
      "$(key_hint o Website)" "$(key_hint b Back)"
    prompt_read ch || return
    case "$ch" in
      i|I) printf '\n'; install_tool "$i"; pause ;;
      r|R) printf '\n'; run_tool "$i"; pause ;;
      m|M) local f="${T_BIN[$i]%%,*}"
           if have man && man "$f" 2>/dev/null; then :; else printf '\n'; ui_warn "No man page found for '$f'."; pause; fi ;;
      o|O) open_url "${T_URL[$i]}"; pause ;;
      b|B|q|Q) return ;;
    esac
  done
}

tool_list_menu() {
  local title="$1"; shift
  local idxs=("$@") ch n i total pages page=1
  local pagesize=16 start end w desc_w
  total=${#idxs[@]}
  pages=$(( (total + pagesize - 1) / pagesize )); [ "$pages" -lt 1 ] && pages=1
  while true; do
    banner
    w=$(box_width)
    desc_w=$(( w - 54 ))
    [ "$desc_w" -lt 16 ] && desc_w=16
    section_header "$title" "$total tools · Page $page/$pages"
    printf '  %s%3s  %-2s %-28s %-12s %s%s\n' "$S" "#" "ST" "TOOL" "LEVEL" "DESCRIPTION" "$N"
    rule
    start=$(( (page-1)*pagesize )); end=$(( start+pagesize-1 ))
    [ "$end" -ge "$total" ] && end=$((total-1))
    for ((n=start; n<=end; n++)); do
      i=${idxs[$n]}
      printf '  %s%3d%s  %s  %s%-28s%s %s %s%s%s\n' \
        "$S" "$((n+1))" "$N" \
        "$(status_icon "$i")" \
        "$W" "$(trunc "${T_NAME[$i]}" 28)" "$N" \
        "$(level_tag "${T_LVL[$i]}")" \
        "$D" "$(trunc "${T_DESC[$i]}" "$desc_w")" "$N"
    done
    rule
    printf '  '
    if [ "$pages" -gt 1 ]; then
      [ "$page" -gt 1 ]        && printf '%s   ' "$(key_hint p Prev)"
      [ "$page" -lt "$pages" ] && printf '%s   ' "$(key_hint n Next)"
    fi
    printf '%s   %s   %s\n' "$(key_hint "#" Details)" "$(key_hint i "Install Missing")" "$(key_hint b Back)"
    prompt_read ch || return
    case "$ch" in
      b|B|q|Q) return ;;
      i|I) printf '\n'; install_missing "${idxs[@]}"; pause ;;
      n|N) [ "$page" -lt "$pages" ] && page=$((page+1)) ;;
      p|P) [ "$page" -gt 1 ] && page=$((page-1)) ;;
      ""|*[!0-9]*) ;;
      *) if (( 10#$ch >= 1 && 10#$ch <= total )); then tool_menu "${idxs[$((10#$ch - 1))]}"; fi ;;
    esac
  done
}

search_menu() {
  local term t hits=() i hay
  printf '\n'
  read -r -p "  ${C}◆${N} Search ${D}(tool, keyword, or category)${N}: " term || return
  [ -z "$term" ] && return
  t=$(lower "$term")
  for ((i=0; i<TOTAL; i++)); do
    hay=$(lower "${T_NAME[$i]} ${T_CAT[$i]} ${T_DESC[$i]}")
    case "$hay" in *"$t"*) hits+=("$i") ;; esac
  done
  if [ ${#hits[@]} -eq 0 ]; then
    ui_warn "No matches for '$term'."
    pause
  else
    tool_list_menu "SEARCH: $term" "${hits[@]}"
  fi
}

show_path() {
  banner
  section_header "LEARNING PATH" "docs/GUIDE.md"
  cat <<EOF

  ${G}●${N} ${B}${W}STAGE 0${N}  ${C}Mindset & Lab${N}
  ${S}│${N}          Ethics, legal basics, build a home lab (Kali VM + practice targets)
  ${S}│${N}
  ${G}●${N} ${B}${W}STAGE 1${N}  ${C}Foundations${N}
  ${S}│${N}          Linux CLI, networking (TCP/IP, DNS, HTTP, TLS), scripting
  ${S}│${N}          ${D}Tools:${N} dig, curl, tcpdump, wireshark, nmap   ${D}Labs:${N} OverTheWire Bandit
  ${S}│${N}
  ${G}●${N} ${B}${W}STAGE 2${N}  ${C}Security Core${N}
  ${S}│${N}          Crypto, auth, OWASP Top 10, CVE/CVSS, MITRE ATT&CK
  ${S}│${N}
  ${Y}●${N} ${B}${W}STAGE 3${N}  ${Y}Offensive Basics${N}
  ${S}│${N}          Recon ▸ Scan ▸ Enumerate ▸ Exploit ▸ Report
  ${S}│${N}          ${D}Tools:${N} nmap, burp, sqlmap, hydra, msf      ${D}Labs:${N} TryHackMe, PortSwigger
  ${S}│${N}
  ${Y}●${N} ${B}${W}STAGE 4${N}  ${Y}Defensive & DFIR${N}
  ${S}│${N}          Logging, IDS, hardening, incident response, forensics
  ${S}│${N}          ${D}Tools:${N} suricata, zeek, wazuh, lynis        ${D}Labs:${N} CyberDefenders, LetsDefend
  ${S}│${N}
  ${M}●${N} ${B}${W}STAGE 5${N}  ${M}Specialize${N}
  ${S}│${N}          Network/ISP, AppSec, Cloud, Malware RE, DFIR, or GRC
  ${S}│${N}
  ${R}●${N} ${B}${W}STAGE 6${N}  ${R}Pro Level${N}
             Research, CVEs, bug bounty, advanced certs, mentoring

EOF
  rule
  pause
}

system_check() {
  cache_status
  banner
  local i ok=0 miss=0 web=0 local_tot pct pkg_list="" p
  for ((i=0; i<TOTAL; i++)); do
    case "${T_STAT[$i]}" in 0) ok=$((ok+1));; 2) web=$((web+1));; *) miss=$((miss+1));; esac
  done
  local_tot=$((ok + miss))
  pct=0
  [ "$local_tot" -gt 0 ] && pct=$(( ok * 100 / local_tot ))
  for p in apt-get brew pipx go cargo gem npm docker; do
    have "$p" && pkg_list="${pkg_list}${G}${p}${N}  "
  done
  [ -z "$pkg_list" ] && pkg_list="${R}none detected${N}"

  section_header "SYSTEM CHECK" "$(uname -s) $(uname -m)"
  printf '\n'
  printf '  %s┃%s  %s%-16s%s %s%s %s%s\n' "$C" "$N" "$D" "Platform"     "$N" "$W" "$(uname -s)" "$(uname -m)" "$N"
  printf '  %s┃%s  %s%-16s%s %s\n'         "$C" "$N" "$D" "Pkg Managers" "$N" "$pkg_list"
  printf '  %s┃%s  %s%-16s%s %s%d%s total  (%s%d local%s · %s%d web%s)\n' \
    "$C" "$N" "$D" "Catalog" "$N" "$B$W" "$TOTAL" "$N" "$W" "$local_tot" "$N" "$C" "$web" "$N"
  printf '  %s┃%s  %s%-16s%s %s  %s%d/%d%s (%d%%)\n' \
    "$C" "$N" "$D" "Readiness" "$N" "$(progress_bar "$ok" "$local_tot" 24)" "$B$W" "$ok" "$local_tot" "$N" "$pct"
  printf '  %s┃%s  %s%-16s%s %s%d missing local tools%s\n' "$C" "$N" "$D" "Missing" "$N" "$R" "$miss" "$N"
  printf '\n'
  rule
  ui_info "Tip: press ${B}${C}[p]${N} on the main menu to install the beginner starter pack."
  pause
}

starter_pack() {
  local idxs=() n i
  for n in $STARTER_PACK; do i=$(find_idx "$n") && idxs+=("$i"); done
  printf '\n'
  ui_info "Starter pack: ${D}$STARTER_PACK${N}"
  install_missing "${idxs[@]}"
}

main_menu() {
  local ch i c idx tot ok w name_w
  while true; do
    banner
    w=$(box_width)
    name_w=$(( w - 36 ))
    [ "$name_w" -lt 26 ] && name_w=26
    [ "$name_w" -gt 44 ] && name_w=44

    printf '  %s●%s %sinstalled%s   %s◇%s %sweb resource%s   %s○%s %smissing%s\n' \
      "$G" "$N" "$S" "$N" "$C" "$N" "$S" "$N" "$R" "$N" "$S" "$N"

    section_header "CATEGORIES" "${#CATS[@]} sections"
    i=1
    for c in "${CATS[@]}"; do
      tot=0; ok=0
      for idx in $(cat_indices "$c"); do
        tot=$((tot+1))
        [ "${T_STAT[$idx]}" -ne 1 ] && ok=$((ok+1))
      done
      printf '  %s%02d%s %s▸%s %s%-*s%s %s%3d tools%s  %s  %s\n' \
        "$B$C" "$i" "$N" "$S" "$N" \
        "$W" "$name_w" "$(trunc "$c" "$name_w")" "$N" \
        "$S" "$tot" "$N" \
        "$(progress_bar "$ok" "$tot" 8)" \
        "$(ready_count "$ok" "$tot")"
      i=$((i+1))
    done

    rule
    printf '  %s%s%s%s\n' \
      "$(key_hint s "Search" 18)" "$(key_hint a "All Tools" 18)" \
      "$(key_hint p "Starter Pack" 20)" "$(key_hint g "Learning Path")"
    printf '  %s%s%s\n' \
      "$(key_hint c "System Check" 18)" "$(key_hint h "Help" 18)" \
      "$(key_hint q "Quit")"
    prompt_read ch || { echo; return; }
    case "$ch" in
      q|Q) printf '\n'; ui_ok "Stay legal, stay curious."; return ;;
      s|S) search_menu ;;
      a|A) tool_list_menu "ALL TOOLS" $(seq 0 $((TOTAL-1))) ;;
      p|P) starter_pack; pause ;;
      g|G) show_path ;;
      c|C) system_check ;;
      h|H) banner; usage; pause ;;
      ""|*[!0-9]*) ;;
      *) if (( 10#$ch >= 1 && 10#$ch <= ${#CATS[@]} )); then
           c="${CATS[$((10#$ch - 1))]}"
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
    rc="${T_STAT[$i]}"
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

  ${B}${C}CYBERTOOLKIT${N} ${D}v$VERSION${N}

  ${B}Usage:${N} ./run.sh [option]

    ${C}(no option)${N}         Interactive TUI menu
    ${C}--list${N}              List all tools with install status
    ${C}--installed${N}         List only installed tools
    ${C}--missing${N}           List tools not installed yet
    ${C}--install NAME${N}      Install one tool (e.g. --install nmap)
    ${C}--starter${N}           Install the beginner starter pack
    ${C}--markdown${N}          Print the catalog as Markdown (for docs/TOOLS.md)
    ${C}-y, --yes${N}           Skip confirmation prompts
    ${C}-v, --version${N}       Print version
    ${C}-h, --help${N}          Show this help

  ${D}Use only on systems you own or have explicit written permission to test.${N}
EOF
}

require_ack() {
  [ -f "$ACK_FILE" ] && return 0
  banner
  printf '\n'
  printf '  %s┃%s  %s%s▲ AUTHORIZED USE ONLY%s\n' "$Y" "$N" "$B" "$Y" "$N"
  printf '  %s┃%s\n' "$Y" "$N"
  printf '  %s┃%s  These tools can disrupt systems and break laws if misused.\n' "$Y" "$N"
  printf '  %s┃%s  By continuing, you confirm that you will only test systems\n' "$Y" "$N"
  printf '  %s┃%s  you own or have explicit written permission to test, and\n' "$Y" "$N"
  printf '  %s┃%s  that you accept full responsibility for your actions.\n' "$Y" "$N"
  printf '\n'
  if [ ! -t 0 ]; then ui_err "Run ./run.sh once in a terminal to accept this notice."; exit 1; fi
  local a
  read -r -p "  ${Y}▸${N} Type '${B}${W}I AGREE${N}' to continue: " a
  [ "$a" = "I AGREE" ] || { ui_err "Exiting."; exit 1; }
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
      *) ui_err "Unknown option: $1"; usage; exit 1 ;;
    esac
    shift
  done

  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)
      ui_warn "Native Windows shell detected. Browsing works, but installs need WSL2 (wsl --install -d kali-linux)." ;;
  esac

  case "$action" in
    list)      print_list all ;;
    installed) print_list installed ;;
    missing)   print_list missing ;;
    markdown)  print_markdown ;;
    starter)   require_ack; starter_pack ;;
    install)
      require_ack
      [ -z "$arg" ] && { ui_err "Usage: ./run.sh --install NAME"; exit 1; }
      idx=$(find_idx "$arg") || { ui_err "Unknown tool '$arg'. Try: ./run.sh --list"; exit 1; }
      install_tool "$idx" ;;
    menu)      require_ack; main_menu ;;
  esac
}

main "$@"
