#!/usr/bin/env bash
set -euo pipefail

# ─── Tokyo Night / Neon ANSI Palette ──────────────────────────────────────────
RST="\033[0m"
BOLD="\033[1m"
DIM="\033[2m"
CYN="\033[38;5;51m"
BLU="\033[38;5;39m"
PUR="\033[38;5;141m"
PNK="\033[38;5;205m"
GRN="\033[38;5;48m"
YEL="\033[38;5;221m"
RED="\033[38;5;203m"
GRY="\033[38;5;242m"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

detect_os() {
    if [[ "${PREFIX:-}" == *"com.termux"* ]] || command -v termux-info >/dev/null 2>&1; then
        echo "Termux (Android)"
    elif [[ -f /etc/os-release ]]; then
        grep -E '^PRETTY_NAME=' /etc/os-release | cut -d'"' -f2
    else
        uname -s
    fi
}

spinner() {
    local pid=$1
    local msg=$2
    local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
    local i=0
    while kill -0 "$pid" 2>/dev/null; do
        printf "\r  ${CYN}%s${RST} ${DIM}%s${RST}" "${frames[$i]}" "$msg"
        i=$(( (i + 1) % ${#frames[@]} ))
        sleep 0.08
    done
    wait "$pid"
    return $?
}

draw_splash() {
    clear
    printf "\n"
    printf "  ${CYN}${BOLD} ██████╗██╗   ██╗██████╗ ███████╗██████╗ ██╗  ██╗██╗████████╗${RST}\n"
    printf "  ${BLU}${BOLD}██╔════╝╚██╗ ██╔╝██╔══██╗██╔════╝██╔══██╗██║ ██╔╝██║╚══██╔══╝${RST}\n"
    printf "  ${PUR}${BOLD}██║      ╚████╔╝ ██████╔╝█████╗  ██████╔╝█████╔╝ ██║   ██║   ${RST}\n"
    printf "  ${PUR}${BOLD}██║       ╚██╔╝  ██╔══██╗██╔══╝  ██╔══██╗██╔═██╗ ██║   ██║   ${RST}\n"
    printf "  ${PNK}${BOLD}╚██████╗   ██║   ██████╔╝███████╗██║  ██║██║  ██╗██║   ██║   ${RST}\n"
    printf "  ${PNK}${BOLD} ╚═════╝   ╚═╝   ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝╚═╝   ╚═╝   ${RST}\n"
    printf "\n"
    printf "  ${GRY}╭──────────────────────────────────────────────────────────────╮${RST}\n"
    printf "  ${GRY}│${RST}  ${BOLD}CyberKit v2.1${RST} ${GRY}•${RST} ${CYN}50 Categories${RST} ${GRY}•${RST} ${PUR}650+ Tools & Dorks${RST}          ${GRY}│${RST}\n"
    printf "  ${GRY}│${RST}  ${DIM}Environment:${RST} ${GRN}%-46s${RST} ${GRY}│${RST}\n" "$(detect_os | cut -c1-46)"
    printf "  ${GRY}╰──────────────────────────────────────────────────────────────╯${RST}\n\n"
}

ensure_dependencies() {
    if ! command -v python3 >/dev/null 2>&1; then
        printf "  ${RED}✘${RST} Python 3 is required. Install it with: ${YEL}sudo apt install python3${RST}\n\n"
        exit 1
    fi
    printf "  ${GRN}✔${RST} Python detected ${GRY}(%s)${RST}\n" "$(python3 --version 2>&1)"

    if [[ ! -f "$SCRIPT_DIR/cyberkit.py" ]]; then
        printf "  ${RED}✘${RST} Missing ${BOLD}cyberkit.py${RST} in %s\n\n" "$SCRIPT_DIR"
        exit 1
    fi
    printf "  ${GRN}✔${RST} Master tool database loaded\n"

    if python3 -c "import rich" >/dev/null 2>&1; then
        printf "  ${GRN}✔${RST} Rich TUI rendering engine ready\n"
    else
        (
            if command -v apt-get >/dev/null 2>&1 && apt-cache show python3-rich >/dev/null 2>&1; then
                sudo apt-get install -y python3-rich >/dev/null 2>&1 || true
            fi
            if ! python3 -c "import rich" >/dev/null 2>&1; then
                pip3 install --user -q rich >/dev/null 2>&1 \
                    || pip3 install --break-system-packages -q rich >/dev/null 2>&1 \
                    || true
            fi
        ) &
        spinner $! "Installing Rich TUI engine for modern borders & tables..."
        if python3 -c "import rich" >/dev/null 2>&1; then
            printf "\r  ${GRN}✔${RST} Rich TUI engine installed successfully                    \n"
        else
            printf "\r  ${YEL}▲${RST} Offline/restricted pip — launching built-in ANSI UI      \n"
        fi
    fi
    sleep 0.35
}

draw_splash
ensure_dependencies

if [[ -f "$SCRIPT_DIR/ui.py" ]] && python3 -c "import rich" >/dev/null 2>&1; then
    exec python3 "$SCRIPT_DIR/ui.py"
else
    exec python3 "$SCRIPT_DIR/cyberkit.py"
fi