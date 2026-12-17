#!/bin/bash

# ------------------------------------------------------------------------------------------------------------------
# Port Scanning
# ------------------------------------------------------------------------------------------------------------------
# naabu -l <subdomains-list.txt> -tp full -nmap-cli 'nmap -sS -sV --version-all' -o naabu-nmap-report-subdomains.txt -c 50
# or without nmap:
# naabu -l <subdomains-list.txt> -tp full -o naabu-nmap-report-subdomains.txt -c 50

if [ "$RUN_NAABU" = true ]; then
    DIR_TARGET_PORTS="${DATA}_${CLIENTE}/recon/port-scanning"
    FINAL_OUTPUT_PORTS="$DIR_TARGET_PORTS/open-ports_${CLIENTE}.txt"

    if ! mkdir -p "$DIR_TARGET_PORTS"; then
        echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET_PORTS${NC}" >&2
        exit 1
    fi

    echo "[*] Launching port scanning tool..."

    naabu -l "$FINAL_OUTPUT_SUBDOMAINS" -tp full -rate 2100 -retries 1 -exclude-cdn -c 100 -o "$FINAL_OUTPUT_PORTS" > /dev/null 2>&1 &
    PID_NAABU=$!

    show_spinner $PID_NAABU "Port scanning in progress..."

    echo -e "${GREEN}[+] Port scanning completed successfully.${NC}"
    echo -e "${CYAN}[+] Ports output saved to: $FINAL_OUTPUT_PORTS${NC}\n"

    # If Naabu discovered open ports and the output file is not empty, use it as input for httpx
    if [ -s "$FINAL_OUTPUT_PORTS" ]; then
        HTTPX_INPUT_FILE="$FINAL_OUTPUT_PORTS"
    else
        echo -e "${YELLOW}[!] Warning: No open ports were identified during scan. Passing "$FINAL_OUTPUT_SUBDOMAINS" to the HTTP probing tool.${NC}\n"
    fi
fi
