# 🛡️ Cybersecurity Toolkit

**One script. 550+ cybersecurity & OSINT tools. Organized by category, from beginner to pro.**

`run.sh` is a single terminal launcher that organizes every tool by category, checks what is already installed on your machine, installs missing packages automatically, opens documentation, and guides you through a complete **noob-to-pro learning roadmap**.

> ⚠️ **For authorized testing, learning, and defense only.** See [Legal & Ethics](#-legal--ethics)[cite: 2].

---

## 🚀 Quick start

```bash
git clone [https://github.com/selashsunny/Cybersecurity-Toolkit.git](https://github.com/selashsunny/Cybersecurity-Toolkit.git)
cd Cybersecurity-Toolkit
chmod +x run.sh
./run.sh
```

The interactive dashboard looks like this:

```text
  ▄█████╗ ██╗   ██╗██████╗ ███████╗██████╗ ████████╗ ██████╗  ██████╗ ██╗     ██╗  ██╗██╗████████╗
  ██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗╚══██╔══╝██╔═══██╗██╔═══██╗██║     ██║ ██╔╝██║╚══██╔══╝
  ██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝   ██║   ██║   ██║██║   ██║██║     █████╔╝ ██║   ██║   
  ╚█████╗   ╚██╔╝  ██████╔╝███████╗██║  ██║   ██║   ╚██████╔╝╚██████╔╝███████╗██║  ██╗██║   ██║   
   ╚════╝    ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝   ╚═╝    ╚═════╝  ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═╝   ╚═╝   
  ───────────────────────────────────────────────────────────────────────────────────────────────
    v2.0.0  •  Security & OSINT Command Center  •  550+ Tools  •  28 Categories

  ● LOCAL READY: 42/210   ◆ WEB INTEL: 345   ○ MISSING: 168   │   Page 1/2

      #   CATEGORY                                     READINESS        READY
  ────────────────────────────────────────────────────────────────────────────
  ├─  1) 👤  Username & Social OSINT                   ▰▰▰▱▱▱▱▱▱▱  11/33 ( 33%)
  ├─  2) 📧  Email OSINT                               ▰▰▱▱▱▱▱▱▱▱   6/30 ( 20%)
  ├─  3) 📱  Phone Number OSINT                        ▰▰▰▰▱▱▱▱▱▱   4/10 ( 40%)
  ├─  4) 🌐  Domain, IP & Recon OSINT                  ▰▰▰▰▰▱▱▱▱▱  21/42 ( 50%)
  ├─  5) 📡  Scanning & Enumeration                    ▰▰▰▰▱▱▱▱▱▱   4/10 ( 40%)
  └─  6) 🐞  Bug Bounty Recon Automation               ▰▰▰▱▱▱▱▱▱▱  10/35 ( 28%)

  ────────────────────────────────────────────────────────────────────────────
  [1-28] Open  [s] Search  [a] All Tools  [p] Starter Pack  [n] Next  [b] Prev  [g] Path  [c] Check  [q] Quit