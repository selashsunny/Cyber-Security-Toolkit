#!/usr/bin/env bash
# ===================================================================
# Awesome OSINT Arsenal — Master Orchestrator (Enhanced TUI Edition)
# Part of awesome-osint-arsenal v2.1
# ===================================================================
set -uo pipefail

# -------------------------------------------------------------------
# Styling & ANSI Palette
# -------------------------------------------------------------------
BOLD="\033[1m"
DIM="\033[2m"
RED="\033[0;31m"
BRED="\033[1;31m"
GRN="\033[0;32m"
BGRN="\033[1;32m"
YLW="\033[1;33m"
CYN="\033[0;36m"
BCYN="\033[1;36m"
WHT="\033[1;37m"
GRAY="\033[0;90m"
NC="\033[0m"

LOGFILE="${LOGFILE:-$HOME/osint-install-errors.log}"
AUTO_ALL=false

# Parse optional flags
for arg in "$@"; do
  case "$arg" in
    --all|-y) AUTO_ALL=true ;;
    --help|-h)
      echo "Usage: sudo bash $0 [--all|-y]"
      echo "  --all, -y   Run all modules without interactive prompt"
      exit 0
      ;;
  esac
done

# -------------------------------------------------------------------
# UI Helpers
# -------------------------------------------------------------------
hr() {
  local char="${1:-─}"
  local width="${2:-64}"
  printf "${GRAY}"
  printf '%*s' "$width" '' | tr ' ' "$char"
  printf "${NC}\n"
}

draw_banner() {
  clear 2>/dev/null || true
  echo -e "${BCYN}"
  cat <<'EOF'
  ╭──────────────────────────────────────────────────────────────╮
  │                                                              │
  │     █████╗ ██████╗ ███████╗███████╗███╗   ██╗ █████╗ ██╗     │
  │    ██╔══██╗██╔══██╗██╔════╝██╔════╝████╗  ██║██╔══██╗██║     │
  │    ███████║██████╔╝███████╗█████╗  ██╔██╗ ██║███████║██║     │
  │    ██╔══██║██╔══██╗╚════██║██╔══╝  ██║╚██╗██║██╔══██║██║     │
  │    ██║  ██║██║  ██║███████║███████╗██║ ╚████║██║  ██║███████╗│
  │    ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝╚═╝  ╚═══╝╚═╝  ╚═╝╚══════╝│
  │                                                              │
  │         Awesome OSINT Arsenal  •  Master Orchestrator        │
  ╰──────────────────────────────────────────────────────────────╯
EOF
  echo -e "${NC}"
}

draw_progress_bar() {
  local current="$1"
  local total="$2"
  local width=34
  local pct=0
  if (( total > 0 )); then
    pct=$(( current * 100 / total ))
  fi
  local filled=$(( pct * width / 100 ))
  local empty=$(( width - filled ))
  local bar_fill bar_empty
  bar_fill=$(printf '%*s' "$filled" '' | tr ' ' '█')
  bar_empty=$(printf '%*s' "$empty" '' | tr ' ' '░')
  printf "  ${BCYN}Progress${NC} [${BGRN}%s${GRAY}%s${NC}] ${WHT}%3d%%${NC} ${DIM}(%d/%d)${NC}\n" \
    "$bar_fill" "$bar_empty" "$pct" "$current" "$total"
}

format_duration() {
  local secs="$1"
  printf "%dm %02ds" $((secs / 60)) $((secs % 60))
}

# -------------------------------------------------------------------
# Core Environment Guard
# -------------------------------------------------------------------
if [ "$EUID" -ne 0 ]; then
  echo -e "\n  ${BRED}┃ Permission Required${NC}"
  echo -e "  ${BRED}┃${NC} This master orchestrator requires elevated privileges."
  echo -e "  ${BRED}┃${NC} Run: ${WHT}sudo bash $0${NC}\n"
  exit 1
fi

cd "$(dirname "$0")"

# -------------------------------------------------------------------
# Module Catalog
# -------------------------------------------------------------------
INSTALLERS=(
  "osint.sh"
  "redteam.sh"
  "blueteam.sh"
  "forensics.sh"
  "hardware.sh"
  "labs.sh"
  "extras.sh"
)

declare -A DESCRIPTIONS=(
  ["osint.sh"]="OSINT & Recon Toolkit"
  ["redteam.sh"]="Red Team & Offensive Suite"
  ["blueteam.sh"]="Blue Team & Threat Intel"
  ["forensics.sh"]="Blue Team + Misc Unified Bundle"
  ["hardware.sh"]="Hardware Hacking & SDR"
  ["labs.sh"]="Vulnerable Training Labs & CTFs"
  ["extras.sh"]="Learning Resources & Utilities"
)

# -------------------------------------------------------------------
# Interactive Module Selection
# -------------------------------------------------------------------
draw_banner
echo -e "  ${DIM}Workspace :${NC} ${WHT}$(pwd)${NC}"
echo -e "  ${DIM}Error Log :${NC} ${WHT}$LOGFILE${NC}"
echo
hr "─" 64
echo -e "  ${BCYN}AVAILABLE MODULES${NC}"
hr "─" 64

for i in "${!INSTALLERS[@]}"; do
  mod="${INSTALLERS[$i]}"
  desc="${DESCRIPTIONS[$mod]:-Module}"
  num=$((i + 1))
  if [ -f "$mod" ]; then
    badge="${BGRN}● READY  ${NC}"
  else
    badge="${YLW}○ MISSING${NC}"
  fi
  printf "  ${WHT}[%d]${NC} %-14s ${DIM}│${NC} %-32s %b\n" "$num" "$mod" "$desc" "$badge"
done

hr "─" 64
echo

SELECTED=()
if [ "$AUTO_ALL" = true ]; then
  SELECTED=("${INSTALLERS[@]}")
  echo -e "  ${CYN}▶${NC} Non-interactive mode: queuing all ${WHT}${#SELECTED[@]}${NC} modules."
else
  echo -e "  ${DIM}Enter module numbers separated by spaces (e.g. ${WHT}1 3 5${DIM}),${NC}"
  echo -e "  ${DIM}press ${WHT}Enter${DIM} / type ${WHT}a${DIM} for all, or ${WHT}q${DIM} to quit.${NC}"
  echo
  read -r -p "$(echo -e "  ${BCYN}❯${NC} Selection [all]: ")" choice

  if [[ "${choice,,}" == "q" ]]; then
    echo -e "\n  ${YLW}Cancelled by user.${NC}\n"
    exit 0
  elif [[ -z "$choice" || "${choice,,}" == "a" || "${choice,,}" == "all" ]]; then
    SELECTED=("${INSTALLERS[@]}")
  else
    for token in $choice; do
      if [[ "$token" =~ ^[0-9]+$ ]] && (( token >= 1 && token <= ${#INSTALLERS[@]} )); then
        SELECTED+=("${INSTALLERS[$((token - 1))]}")
      else
        echo -e "  ${YLW}[!] Ignoring invalid selection:${NC} $token"
      fi
    done
  fi
fi

if [ "${#SELECTED[@]}" -eq 0 ]; then
  echo -e "\n  ${BRED}[✗] No valid modules selected. Exiting.${NC}\n"
  exit 1
fi

# -------------------------------------------------------------------
# Execution Engine
# -------------------------------------------------------------------
: >"$LOGFILE"

START_TIME=$SECONDS
TOTAL_MODULES=${#SELECTED[@]}
COMPLETED=0
PASSED_MODULES=0
FAILED_MODULES=0

declare -A MOD_STATUS=()
declare -A MOD_TIME=()
declare -ga UNABLE_TO_LOCATE=()

echo
for inst in "${SELECTED[@]}"; do
  MOD_START=$SECONDS
  desc="${DESCRIPTIONS[$inst]:-Module}"

  echo
  echo -e "  ${BCYN}╭──────────────────────────────────────────────────────────────╮${NC}"
  printf "  ${BCYN}│${NC} ${WHT}🚀 Module %d/%d:${NC} %-14s ${DIM}— %-29s${NC}${BCYN}│${NC}\n" \
    "$((COMPLETED + 1))" "$TOTAL_MODULES" "$inst" "$desc"
  echo -e "  ${BCYN}╰──────────────────────────────────────────────────────────────╯${NC}"
  draw_progress_bar "$COMPLETED" "$TOTAL_MODULES"
  echo

  if [ ! -f "$inst" ]; then
    echo -e "  ${YLW}[~] SKIPPED:${NC} '$inst' not found in $(pwd)"
    UNABLE_TO_LOCATE+=("$inst")
    FAILED_MODULES=$((FAILED_MODULES + 1))
    MOD_STATUS["$inst"]="MISSING"
    MOD_TIME["$inst"]=0
    echo "ORCHESTRATOR ERROR: File not found: $inst" >>"$LOGFILE"
    COMPLETED=$((COMPLETED + 1))
    continue
  fi

  chmod +x "$inst"
  export LOGFILE

  if bash "$inst"; then
    PASSED_MODULES=$((PASSED_MODULES + 1))
    MOD_STATUS["$inst"]="PASSED"
    echo -e "\n  ${BGRN}[✓] Completed:${NC} $inst"
  else
    FAILED_MODULES=$((FAILED_MODULES + 1))
    MOD_STATUS["$inst"]="FAILED"
    echo -e "\n  ${BRED}[✗] Failed:${NC} $inst returned a non-zero exit code."
    echo "ORCHESTRATOR ERROR: Sub-module failure: $inst" >>"$LOGFILE"
  fi

  MOD_TIME["$inst"]=$((SECONDS - MOD_START))
  COMPLETED=$((COMPLETED + 1))
done

# -------------------------------------------------------------------
# Final Compilation Dashboard
# -------------------------------------------------------------------
ELAPSED_DURATION=$((SECONDS - START_TIME))

echo
echo
echo -e "  ${BCYN}╭──────────────────────────────────────────────────────────────╮${NC}"
echo -e "  ${BCYN}│${NC}               ${WHT}🎉 DEPLOYMENT SUMMARY DASHBOARD${NC}                ${BCYN}│${NC}"
echo -e "  ${BCYN}├──────────────────────────────────────────────────────────────┤${NC}"
printf "  ${BCYN}│${NC}  %-16s %-14s %-28s${BCYN}│${NC}\n" "MODULE" "STATUS" "DURATION"
echo -e "  ${BCYN}├──────────────────────────────────────────────────────────────┤${NC}"

for inst in "${SELECTED[@]}"; do
  st="${MOD_STATUS[$inst]:-UNKNOWN}"
  dur=$(format_duration "${MOD_TIME[$inst]:-0}")
  case "$st" in
    PASSED)  st_fmt="${BGRN}✓ PASSED ${NC}" ;;
    MISSING) st_fmt="${YLW}~ MISSING${NC}" ;;
    FAILED)  st_fmt="${BRED}✗ FAILED ${NC}" ;;
    *)       st_fmt="${GRAY}? UNKNOWN${NC}" ;;
  esac
  printf "  ${BCYN}│${NC}  %-16s %b      %-28s${BCYN}│${NC}\n" "$inst" "$st_fmt" "$dur"
done

echo -e "  ${BCYN}├──────────────────────────────────────────────────────────────┤${NC}"
printf "  ${BCYN}│${NC}  Passed : ${BGRN}%-4d${NC}  Failed/Missing : ${BRED}%-4d${NC}  Time : ${YLW}%-15s${NC}${BCYN}│${NC}\n" \
  "$PASSED_MODULES" "$FAILED_MODULES" "$(format_duration "$ELAPSED_DURATION")"
echo -e "  ${BCYN}╰──────────────────────────────────────────────────────────────╯${NC}"
echo
draw_progress_bar "$COMPLETED" "$TOTAL_MODULES"
echo

if [ "${#UNABLE_TO_LOCATE[@]}" -gt 0 ]; then
  echo -e "  ${YLW}[!] Missing scripts:${NC} ${UNABLE_TO_LOCATE[*]}"
fi

if [ "$FAILED_MODULES" -gt 0 ]; then
  echo -e "  ${BRED}[✗] Finished with issues.${NC} Review error log: ${YLW}$LOGFILE${NC}\n"
else
  echo -e "  ${BGRN}[✓] All selected modules deployed cleanly.${NC}\n"
fi