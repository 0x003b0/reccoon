#!/bin/bash

# ==============================================================================
# Active Enumeration (will be execute only if the resolvers file exists)
# ==============================================================================

if [ -s "$RESOLVERS_VALID" ]; then
    echo "[+] Resolvers ready."

    ACTIVE_WORDLIST="$WORDLIST"
    TEMP_WORDLIST="$DIR_TARGET/.filtered-wordlist.tmp"

if [ -n "$OOS_WORDLIST_REGEX" ]; then
        tr -d '\r' < "$WORDLIST" | grep -Eiv "$OOS_WORDLIST_REGEX" > "$TEMP_WORDLIST"
        ACTIVE_WORDLIST="$TEMP_WORDLIST"
fi
    
    echo "[*] Launching active subdomain enumeration tools..."

    # 1. Puredns
    puredns bruteforce "$ACTIVE_WORDLIST" "$DOMAIN" \
        -r "$RESOLVERS_VALID" \
        --rate-limit 800 \
        --rate-limit-trusted 200 \
        -w "$DIR_TARGET/puredns-report.txt" > /dev/null 2>&1 &
    PID_PUREDNS=$!
    show_spinner $PID_PUREDNS "Running puredns bruteforce..."

    # 2. Shuffledns
    shuffledns -mode bruteforce -d "$DOMAIN" \
        -w "$ACTIVE_WORDLIST" \
        -r "$RESOLVERS_VALID" \
        -t 100 \
        -sw -o "$DIR_TARGET/shuffledns-report.txt" > /dev/null 2>&1 &
    PID_SHUFFLEDNS=$!
    show_spinner $PID_SHUFFLEDNS "Running shuffledns bruteforce..."

    rm -f "$TEMP_WORDLIST"

    filter_oos_file "$DIR_TARGET/puredns-report.txt"
    filter_oos_file "$DIR_TARGET/shuffledns-report.txt"

    echo -e "${GREEN}[+] Active enumeration completed successfully.${NC}"
else
    echo -e "${YELLOW}[-] Warning: Failed to generate valid DNS resolvers. Active enumeration failed.${NC}" >&2
fi
