#!/bin/bash

# ==============================================================================
# Organize output by HTTP status code after HTTP probing
# ==============================================================================

if [ -s "$FINAL_OUTPUT_HTTP_PROBING" ]; then
    echo "[*] Sorting results into status code directories..."

    STATUS_CODES=$(awk -F'[' '{print $2}' "$FINAL_OUTPUT_HTTP_PROBING" | awk -F']' '{print $1}' | grep -E '^[0-9]{3}$' | sort -u)

    for code in $STATUS_CODES; do
        CODE_DIR="$DIR_TARGET_HTTP_PROBING/$code"
        mkdir -p "$CODE_DIR"
        
        awk -F'[' -v c="$code]" '$2 ~ "^"c' "$FINAL_OUTPUT_HTTP_PROBING" > "$CODE_DIR/${code}_hosts.txt"
    done

    echo -e "[+] Status code sorting completed.\n"
fi