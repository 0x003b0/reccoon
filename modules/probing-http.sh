#!/bin/bash

# ==============================================================================
# Probing HTTP
# ==============================================================================

DIR_TARGET_HTTP_PROBING="${DATA}_${CLIENTE}/recon/http-probing"
FINAL_OUTPUT_HTTP_PROBING="$DIR_TARGET_HTTP_PROBING/http-probing_${CLIENTE}.txt"

if ! mkdir -p "$DIR_TARGET_HTTP_PROBING"; then
    echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET_HTTP_PROBING${NC}" >&2
    exit 1
fi

echo "[*] Launching HTTP probing tool..."

# -status-code -content-length -content-type -title -cdn -ip -tech-detect
httpx-toolkit -l "$HTTPX_INPUT_FILE" -sc -cl -ct -title -cdn -ip -td -favicon -o "$FINAL_OUTPUT_HTTP_PROBING" > /dev/null 2>&1 &
PID_HTTPX=$!

show_spinner $PID_HTTPX "HTTP probing in progress..."

echo -e "${GREEN}[+] HTTP probing completed successfully.${NC}"
echo -e "${CYAN}[+] Probing output saved to: $FINAL_OUTPUT_HTTP_PROBING${NC}\n"

source "$SCRIPT_DIR/merge-and-sort/sort-by-status-code.sh"