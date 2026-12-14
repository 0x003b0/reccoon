#!/bin/bash

# ==============================================================================
# Passive Enumeration
# ==============================================================================

echo "[*] Launching passive subdomain enumeration tools..."
subfinder -d "$DOMAIN" -all -o "$DIR_TARGET/subfinder-report.txt" > /dev/null 2>&1 &
PID_SUBFINDER=$!

#findomain -t "$DOMAIN" --external-subdomains -u "$DIR_TARGET/findomain-report.txt" > /dev/null 2>&1 &
#PID_FINDOMAIN=$!

(cd "$DIR_TARGET" && findomain -t "$DOMAIN" --external-subdomains -u "findomain-report.txt") > /dev/null 2>&1 &
PID_FINDOMAIN=$!

assetfinder -subs-only "$DOMAIN" > "$DIR_TARGET/assetfinder-report.txt" 2> /dev/null &
PID_ASSETFINDER=$!

show_spinner $PID_SUBFINDER $PID_FINDOMAIN $PID_ASSETFINDER "Passive enumeration in progress..."
echo -e "${GREEN}[+] Passive enumeration completed successfully.${NC}"

# Filter Out-Of-Scope Domain
if [ -n "$OOS_REGEX" ]; then
    for report in "$DIR_TARGET"/*-report.txt; do
        filter_oos_file "$report"
    done
fi

# Prepare DNS resolvers for active enumeration
echo "[*] Fetching and validating DNS resolvers..."
RESOLVERS_RAW="$DIR_TARGET/resolvers-raw.txt"
RESOLVERS_VALID="$DIR_TARGET/resolvers.txt"

(
    curl -sSf https://raw.githubusercontent.com/trickest/resolvers/main/resolvers.txt -o "$RESOLVERS_RAW" 2>/dev/null && \
    resolvalid -f "$RESOLVERS_RAW" -o "$RESOLVERS_VALID" -t 100 > /dev/null 2>&1
    rm -f "$RESOLVERS_RAW"
) &
PID_RESOLVERS=$!

show_spinner $PID_RESOLVERS "Fetching and validating DNS resolvers in progress..."