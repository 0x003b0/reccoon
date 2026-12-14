#!/bin/bash

# ==============================================================================
# Out-Of-Scope Domain Definition & Filtering
# ==============================================================================

OOS_REGEX_PARTS=()
OOS_WORDLIST_PARTS=()
ESCAPED_DOMAIN=$(echo "$DOMAIN" | sed 's/\./\\./g')

# 1. Gestione -oos / -oos-exact (Dominio esatto e suoi sottodomini)
for item in "${OOS_EXACT_LIST[@]}"; do
    CLEAN_OOS="${item#\*.}"

    if [ "$CLEAN_OOS" = "$DOMAIN" ]; then
        echo -e "${RED}[-] Error: Target domain '$DOMAIN' itself cannot be marked as out-of-scope.${NC}" >&2
        exit 1
    elif [[ "$CLEAN_OOS" != *".$DOMAIN" ]]; then
        echo -e "${RED}[-] Error: Out-of-scope domain '$item' must be a subdomain of '$DOMAIN' (e.g., sub.$DOMAIN).${NC}" >&2
        exit 1
    fi

    SUB_PART="${CLEAN_OOS%.$DOMAIN}"
    ESCAPED_SUB=$(echo "$SUB_PART" | sed 's/\./\\./g')

    OOS_REGEX_PARTS+=("(^|\.)${ESCAPED_SUB}\.${ESCAPED_DOMAIN}$")
    OOS_WORDLIST_PARTS+=("(^|\.)${ESCAPED_SUB}$")
    echo -e "${PINK}[+] Out-of-scope single subdomain rule active: ${NC}${CLEAN_OOS} (and *.${CLEAN_OOS})"
done

# 2. Gestione -oos-keyword / -oos-kw (Qualsiasi sottodominio contenente la keyword)
for kw in "${OOS_KEYWORD_LIST[@]}"; do
    CLEAN_KW="${kw#\*.}"
    CLEAN_KW="${CLEAN_KW%.$DOMAIN}"

    if [ -z "$CLEAN_KW" ] || [ "$CLEAN_KW" = "$DOMAIN" ]; then
        echo -e "${RED}[-] Error: Invalid out-of-scope keyword '$kw'.${NC}" >&2
        exit 1
    fi

    ESCAPED_KW=$(echo "$CLEAN_KW" | sed 's/\./\\./g')

    OOS_REGEX_PARTS+=("^[^[:space:]]*${ESCAPED_KW}[^[:space:]]*\.${ESCAPED_DOMAIN}$")
    OOS_WORDLIST_PARTS+=("${ESCAPED_KW}")
    echo -e "${PINK}[+] Out-of-scope keyword rule active: ${NC}'$CLEAN_KW' (blocking *${CLEAN_KW}*.${DOMAIN})"
done

# Unisce tutte le regole in un'unica regex separata da |
OOS_REGEX=$(IFS='|'; echo "${OOS_REGEX_PARTS[*]}")
OOS_WORDLIST_REGEX=$(IFS='|'; echo "${OOS_WORDLIST_PARTS[*]}")

if [ -z "$OOS_REGEX" ]; then
    echo -e "[*] No out-of-scope rules provided."
fi

filter_oos_file() {
    local target_file="$1"
    if [ -n "$OOS_REGEX" ] && [ -f "$target_file" ]; then
        grep -Eiv "$OOS_REGEX" "$target_file" > "${target_file}.tmp" && mv "${target_file}.tmp" "$target_file"
    fi
}