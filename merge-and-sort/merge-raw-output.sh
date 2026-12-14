#!/bin/bash

# ------------------------------------------------------------------------------------------------------------------
# Merge and deduplicate collected data into a single file from passive and active enumeration tools
# ------------------------------------------------------------------------------------------------------------------

echo "[*] Merging and cleaning subdomains..."

FINAL_OUTPUT_SUBDOMAINS="$DIR_TARGET/all-subdomains_${CLIENTE}.txt"
cat "$DIR_TARGET"/*-report.txt 2>/dev/null | sort -u > "$FINAL_OUTPUT_SUBDOMAINS"
TOTAL_SUBS=$(wc -l < "$FINAL_OUTPUT_SUBDOMAINS")

# Move individual tool output files to "sources" directory
DIR_SOURCES="$DIR_TARGET/sources"
mkdir -p "$DIR_SOURCES"
mv "$DIR_TARGET"/*-report.txt "$DIR_SOURCES/" 2>/dev/null
[ -f "$RESOLVERS_VALID" ] && mv "$RESOLVERS_VALID" "$DIR_SOURCES/" 2>/dev/null

echo -e "${CYAN}[+] Subdomains output saved to: $FINAL_OUTPUT_SUBDOMAINS${NC}"
echo "[*] Total subdomains identified: $TOTAL_SUBS"