#!/bin/bash

# ==============================================================================
# RECCOON SCRIPT
# Usage: ./this-script-name.sh "<company-name>" <target-domain> [wordlist]
# ==============================================================================

RED='\033[1;31m'
GREEN='\033[1;32m'
BOLD='\033[1m'
CYAN='\033[0;36m'
BOLD_CYAN='\033[1;36m'
BOLD_WHITE='\033[1;37m'
MAGENTA='\033[1;35m'
GRAY='\033[0;90m'
WHITE='\033[0;37m'
YELLOW='\033[38;5;220m'
NC='\033[0m'

if [ -z "$1" ] || [ -z "$2" ]; then
    echo -e "${RED}[-] Error: Both company name and target domain are required.${NC}" >&2
    echo "[*] Usage: $0 \"<company-name>\" <target-domain> [wordlist]" >&2
    exit 1
fi

CLIENTE=$(echo "$1" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9_-]+/-/g' | sed -E 's/^-+|-+$//g')

if [ -z "$CLIENTE" ]; then
    echo -e "${RED}[-] Error: Company name must contain at least one valid alphanumeric character.${NC}" >&2
    exit 1
fi

DOMAIN="$2"
DATA=$(date +%Y%m%d)
BASE_DIR="${DATA}_${CLIENTE}"
DIR_RECON="${DATA}_${CLIENTE}/recon"
DIR_TARGET="${DATA}_${CLIENTE}/recon/subdomains"

if [ -d "$BASE_DIR" ]; then
    echo -e "${RED}[-] Error: Directory '$BASE_DIR' already exists. Please remove/rename it or use a different company name.${NC}" >&2
    exit 1
fi

# Gestione e verifica della wordlist (custom o default)
if [ -n "$3" ]; then
    if [ -f "$3" ]; then
        WORDLIST="$3"
    else
        echo -e "${RED}[-] Error: Custom wordlist file '$3' not found.${NC}" >&2
        exit 1
    fi
else
    # Ricerca della wordlist di default
    WORDLIST=""
    POSSIBLE_PATHS=(
        "/usr/share/seclists/Discovery/DNS/subdomains-top1million-110000.txt"
        "/usr/share/wordlists/seclists/Discovery/DNS/subdomains-top1million-110000.txt"
        "$HOME/seclists/Discovery/DNS/subdomains-top1million-110000.txt"
    )

    for path in "${POSSIBLE_PATHS[@]}"; do
        if [ -f "$path" ]; then
            WORDLIST="$path"
            break
        fi
    done

    if [ -z "$WORDLIST" ]; then
        echo -e "${RED}[-] Error: Default wordlist 'subdomains-top1million-110000.txt' not found in standard paths.${NC}" >&2
        exit 1
    fi
fi

# Creazione workspace
if ! mkdir -p "$DIR_TARGET"; then
    echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET${NC}" >&2
    exit 1
fi

# ------------------------------------------------------------------------------------------------------------------
# Banner responsive ASCII
# ------------------------------------------------------------------------------------------------------------------
ASCII_L1="                                 ⠀⠀⠀⢠⠤⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣀⣄⠀⠀"
ASCII_L2="                                 ⠀⠀⠀⢸⣿⣎⢛⡶⠤⣤⣤⣤⣀⣀⡴⠞⣩⣵⣾⡇⠀"
ASCII_L3="                                 ⠀⠀⠀⠘⣞⡟⠁⠀⠘⠉⠀⠀⠀⠙⠁⣾⣿⣿⣹⠀⠀"
ASCII_L4="█▀▄ █▀▀ ▄▀▀ ▄▀▀ ▄▀▄ ▄▀▄ █▄ █     ⠀⠀⣴⢋⣦⡄⠀⢀⣀⣀⠀⠀⠀⢀⠙⢿⣡⠃⠀⠀"
ASCII_L5=" █▀▄ █▀▀ █   █   █ █ █ █ █ ▀█     ⠀⣠⡞⣡⣿⠟⣻⡆⣠⣾⠿⠿⣷⣍⠀⠀⠈⢳⡄⠀⠀"
ASCII_L6=" ▀ ▀ ▀▀▀ ▀▀▀ ▀▀▀ ▀▄▀ ▀▄▀ █  ▀     ⢾⣯⠘⣿⡿⣿⣿⡿⢿⣿⣀⣿⣿⣿⣿⡦⠀⠀⠹⣆⠀"
ASCII_L7="                                 ⠀⠙⢧⣿⣿⣿⠀⠀⠈⠻⢿⣿⣿⣿⡿⠋⠀⠀⢀⣘⣧"
ASCII_L8=" Target Enumeration & Probing     ⠀⠀⠈⠻⣯⣅⠀⠀⣐⣤⠀⠉⠉⠉⠀⢀⣠⡴⠟⠋⠁"
ASCII_L9="                                 ⠀⠀⠀⠀⠈⢿⣭⣉⣁⣤⠴⠾⠶⠒⠛⠉⠁⠀⠀⠀⠀"
ASCII_L10="                                                            "


# Funzione per calcolare la larghezza VISIVA esatta dei caratteri Unicode
get_vis_len() {
    echo -n "$1" | wc -m
}

ASCII_LEN=$(get_vis_len "$ASCII_L1")

# Calcolo larghezza dinamica del Box
MAX_VAL_LEN=${#CLIENTE}
[ ${#DOMAIN} -gt $MAX_VAL_LEN ] && MAX_VAL_LEN=${#DOMAIN}
[ ${#WORDLIST} -gt $MAX_VAL_LEN ] && MAX_VAL_LEN=${#WORDLIST}
[ ${#DIR_RECON} -gt $MAX_VAL_LEN ] && MAX_VAL_LEN=${#DIR_RECON}

FIELD_REQ_WIDTH=$((16 + MAX_VAL_LEN))

INNER_WIDTH=$FIELD_REQ_WIDTH
[ $ASCII_LEN -gt $INNER_WIDTH ] && INNER_WIDTH=$ASCII_LEN
INNER_WIDTH=$((INNER_WIDTH + 4))

BORDER_LINE=$(printf '─'%.0s $(seq 1 $INNER_WIDTH))

# Funzione per centrare il testo visivo nel box
print_centered() {
    local formatted_text="$1"
    local raw_text="$2"
    local len=$(get_vis_len "$raw_text")
    local pad_left=$(( (INNER_WIDTH - len) / 2 ))
    local pad_right=$(( INNER_WIDTH - len - pad_left ))
    local left_str=""
    local right_str=""
    [ $pad_left -gt 0 ] && left_str=$(printf '%*s' "$pad_left" '')
    [ $pad_right -gt 0 ] && right_str=$(printf '%*s' "$pad_right" '')
    echo -e "${BOLD_CYAN}│${NC}${left_str}${formatted_text}${right_str}${BOLD_CYAN}│${NC}"
}

# Funzione per centrare righe con colorazione bicolore (Grigio per il sottotitolo + Bianco Grassetto per l'ASCII)
print_centered_subtitle() {
    local raw_text="$1"
    local len=$(get_vis_len "$raw_text")
    local pad_left=$(( (INNER_WIDTH - len) / 2 ))
    local pad_right=$(( INNER_WIDTH - len - pad_left ))
    local left_str=""
    local right_str=""
    [ $pad_left -gt 0 ] && left_str=$(printf '%*s' "$pad_left" '')
    [ $pad_right -gt 0 ] && right_str=$(printf '%*s' "$pad_right" '')

    local subtitle_part="${raw_text:0:34}"
    local ascii_part="${raw_text:34}"

    echo -e "${BOLD_CYAN}│${NC}${left_str}${GRAY}${subtitle_part}${NC}${BOLD_WHITE}${ascii_part}${NC}${right_str}${BOLD_CYAN}│${NC}"
}

# Funzione per stampare le righe dei dati
print_row() {
    local text="$1"
    local vis_len="$2"
    local pad_len=$((INNER_WIDTH - vis_len))
    local pad=""
    [ $pad_len -gt 0 ] && pad=$(printf '%*s' "$pad_len" '')
    echo -e "${BOLD_CYAN}│${NC}${text}${pad}${BOLD_CYAN}│${NC}"
}

# Stampa Box completo con Logo Centrato e Spazio Inferiore
echo -e "${BOLD_CYAN}┌${BORDER_LINE}┐${NC}"
print_centered "${BOLD_WHITE}${ASCII_L1}${NC}" "$ASCII_L1"
print_centered "${BOLD_WHITE}${ASCII_L2}${NC}" "$ASCII_L2"
print_centered "${BOLD_WHITE}${ASCII_L3}${NC}" "$ASCII_L3"
print_centered "${BOLD_WHITE}${ASCII_L4}${NC}" "$ASCII_L4"
print_centered "${BOLD_WHITE}${ASCII_L5}${NC}" "$ASCII_L5"
print_centered "${BOLD_WHITE}${ASCII_L6}${NC}" "$ASCII_L6"
print_centered "${BOLD_WHITE}${ASCII_L7}${NC}" "$ASCII_L7"
print_centered_subtitle "$ASCII_L8"
print_centered "${BOLD_WHITE}${ASCII_L9}${NC}" "$ASCII_L9"
print_centered "${ASCII_L10}" "$ASCII_L10"
echo -e "${BOLD_CYAN}├${BORDER_LINE}┤${NC}"
print_row "  ${BOLD_CYAN}▸ COMPANY   ${NC}: ${WHITE}${CLIENTE}${NC}" $(( 16 + ${#CLIENTE} ))
print_row "  ${BOLD_CYAN}▸ TARGET    ${NC}: ${WHITE}${DOMAIN}${NC}" $(( 16 + ${#DOMAIN} ))
print_row "  ${BOLD_CYAN}▸ WORDLIST  ${NC}: ${GRAY}${WORDLIST}${NC}" $(( 16 + ${#WORDLIST} ))
print_row "  ${BOLD_CYAN}▸ WORKSPACE ${NC}: ${WHITE}${DIR_RECON}${NC}" $(( 16 + ${#DIR_RECON} ))
echo -e "${BOLD_CYAN}└${BORDER_LINE}┘${NC}\n"

# ------------------------------------------------------------------------------------------------------------------
# Spinner UI
# ------------------------------------------------------------------------------------------------------------------
SPINNER=("⠋" "⠙" "⠹" "⠸" "⠼" "⠴" "⠦" "⠧" "⠇" "⠏")

show_spinner() {
    local pids=("$@")
    local msg="${pids[-1]}"
    unset 'pids[${#pids[@]}-1]'

    local i=0
    local running=true

    while $running; do
        running=false
        for pid in "${pids[@]}"; do
            if kill -0 "$pid" 2>/dev/null; then
                running=true
                break
            fi
        done

        if $running; then
            printf "\r\033[K    [%s] %s" "${SPINNER[$i]}" "$msg"
            i=$(( (i+1) % ${#SPINNER[@]} ))
            sleep 0.1
        fi
    done
    printf "\r\033[K"
}

# ------------------------------------------------------------------------------------------------------------------
# Passive Enumeration
# ------------------------------------------------------------------------------------------------------------------
echo "[*] Launching passive subdomain enumeration tools..."
subfinder -d "$DOMAIN" -all -o "$DIR_TARGET/subfinder-report.txt" > /dev/null 2>&1 &
PID_SUBFINDER=$!

findomain -t "$DOMAIN" --external-subdomains -u "$DIR_TARGET/findomain-report.txt" > /dev/null 2>&1 &
PID_FINDOMAIN=$!

assetfinder -subs-only "$DOMAIN" > "$DIR_TARGET/assetfinder-report.txt" 2> /dev/null &
PID_ASSETFINDER=$!

show_spinner $PID_SUBFINDER $PID_FINDOMAIN $PID_ASSETFINDER "Passive enumeration in progress..."
echo -e "${GREEN}[+] Passive enumeration completed successfully.${NC}"

# 6. Prepara i Resolvers per l'active enumeration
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

# ------------------------------------------------------------------------------------------------------------------
# Active enumeration (eseguita solo se i resolvers esistono)
# ------------------------------------------------------------------------------------------------------------------
if [ -s "$RESOLVERS_VALID" ]; then
    echo "[+] Resolvers ready."
    echo "[*] Launching active subdomain enumeration tools..."

    puredns bruteforce "$WORDLIST" "$DOMAIN" -r "$RESOLVERS_VALID" -w "$DIR_TARGET/puredns-report.txt" > /dev/null 2>&1 &
    PID_PUREDNS=$!

    shuffledns -mode bruteforce -d "$DOMAIN" -w "$WORDLIST" -r "$RESOLVERS_VALID" -sw -o "$DIR_TARGET/shuffledns-report.txt" > /dev/null 2>&1 &
    PID_SHUFFLEDNS=$!

    show_spinner $PID_PUREDNS $PID_SHUFFLEDNS "Active enumeration in progress..."
    echo -e "${GREEN}[+] Active enumeration completed successfully.${NC}"
else
    echo -e "${YELLOW}[-] Warning: Failed to generate valid DNS resolvers. Active enumeration failed.${NC}" >&2
fi

# ------------------------------------------------------------------------------------------------------------------
# Merge e deduplicazione dei dati raccolti in un unico file
# ------------------------------------------------------------------------------------------------------------------
echo "[*] Merging and cleaning subdomains..."

FINAL_OUTPUT_SUBDOMAINS="$DIR_TARGET/all-subdomains_${CLIENTE}.txt"
cat "$DIR_TARGET"/*-report.txt 2>/dev/null | sort -u > "$FINAL_OUTPUT_SUBDOMAINS"
TOTAL_SUBS=$(wc -l < "$FINAL_OUTPUT_SUBDOMAINS")

# Spostamento dei singoli file prodotti dai tool in "sources"
DIR_SOURCES="$DIR_TARGET/sources"
mkdir -p "$DIR_SOURCES"
mv "$DIR_TARGET"/*-report.txt "$DIR_SOURCES/" 2>/dev/null
[ -f "$RESOLVERS_VALID" ] && mv "$RESOLVERS_VALID" "$DIR_SOURCES/" 2>/dev/null

echo -e "${CYAN}[+] Subdomains output saved to: $FINAL_OUTPUT_SUBDOMAINS${NC}"
echo "[+] Total subdomains identified: $TOTAL_SUBS"

# ------------------------------------------------------------------------------------------------------------------
# Richiede all'utente se vuole effettuare la scansione delle porte sui sottodimini trovati:
# - Si --> esegue naabu --> esegue httpx
# - No --> esegue httpx
# ------------------------------------------------------------------------------------------------------------------
echo ""
while true; do
    read -rp "$(echo -e "${MAGENTA}[?] Do you want to run a port scan on the discovered subdomains? [y/N]: ${NC}")" CHOICE
    case "$CHOICE" in
        [yY]|[yY][eE][sS])
            RUN_NAABU=true
            echo -e "${GREEN}[+] Port scanning enabled.${NC}\n"
            break
            ;;
        [nN]|[nN][oO]|"")
            RUN_NAABU=false
            echo -e "${YELLOW}[*] Port scanning skipped.${NC}\n"
            break
            ;;
        *)
            echo -e "${RED}[-] Invalid input. Please enter 'y' or 'n'.${NC}"
            ;;
    esac
done

# Variable to track input file for HTTPX
HTTPX_INPUT_FILE="$FINAL_OUTPUT_SUBDOMAINS"
# ------------------------------------------------------------------------------------------------------------------
# Naabu
# ------------------------------------------------------------------------------------------------------------------
# naabu -l 20260923_test1/recon/subdomains/all-subdomains_test1.txt -tp full -nmap-cli 'nmap -sS -sV --version-all' -o naabu-nmap-report-subdomains.txt -c 50
# oppure senza nmap
# naabu -l 20260923_test1/recon/subdomains/all-subdomains_test1.txt -tp full -o naabu-nmap-report-subdomains.txt -c 50


## TODO: IMPLEMENTARE ANCHE NMAP CON Naabu (per ora ok cosi)
if [ "$RUN_NAABU" = true ]; then
    DIR_TARGET_PORTS="${DATA}_${CLIENTE}/recon/port-scanning"
    FINAL_OUTPUT_PORTS="$DIR_TARGET_PORTS/open-ports_${CLIENTE}.txt"

    if ! mkdir -p "$DIR_TARGET_PORTS"; then
        echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET_PORTS${NC}" >&2
        exit 1
    fi

    echo "[*] Launching port scanning tool..."

    # Esecuzione in background
    naabu -l "$FINAL_OUTPUT_SUBDOMAINS" -tp full -o "$FINAL_OUTPUT_PORTS" -c 50 > /dev/null 2>&1 &
    PID_NAABU=$!

    show_spinner $PID_NAABU "Port scanning in progress..."

    echo -e "${GREEN}[+] Port scanning completed successfully.${NC}"
    echo -e "${CYAN}[+] Ports output saved to: $FINAL_OUTPUT_PORTS${NC}\n"

    # Se Naabu ha trovato delle porte ed il file non e' vuoto, usa questo come input per HTTPX
    if [ -s "$FINAL_OUTPUT_PORTS" ]; then
        HTTPX_INPUT_FILE="$FINAL_OUTPUT_PORTS"
    else
        echo -e "${YELLOW}[!] Warning: No open ports were identified during scan. Passing "$FINAL_OUTPUT_SUBDOMAINS" to the HTTP probing tool.${NC}\n"
    fi
fi
# ------------------------------------------------------------------------------------------------------------------
# Probing HTTP
# ------------------------------------------------------------------------------------------------------------------
#httpx-toolkit -l "$FINAL_OUTPUT_PORTS" -sc -cl -ct -title -cdn -ip -td -favicon > "$FINAL_OUTPUT_HTTP_PROBING"

DIR_TARGET_HTTP_PROBING="${DATA}_${CLIENTE}/recon/http-probing"
FINAL_OUTPUT_HTTP_PROBING="$DIR_TARGET_HTTP_PROBING/http-probing_${CLIENTE}.txt"

if ! mkdir -p "$DIR_TARGET_HTTP_PROBING"; then
    echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET_HTTP_PROBING${NC}" >&2
    exit 1
fi

echo "[*] Launching HTTP probing tool..."

# Esecuzione in background diretta su file di output
# -status-code -content-length -content-type -title -cdn -ip -tech-detect
httpx-toolkit -l "$HTTPX_INPUT_FILE" -sc -cl -ct -title -cdn -ip -td -favicon -o "$FINAL_OUTPUT_HTTP_PROBING" > /dev/null 2>&1 &
PID_HTTPX=$!

show_spinner $PID_HTTPX "HTTP probing in progress..."

echo -e "${GREEN}[+] HTTP probing completed successfully.${NC}"
echo -e "${CYAN}[+] Probing output saved to: $FINAL_OUTPUT_HTTP_PROBING${NC}"

# Organizzazione in base agli status-code
if [ -s "$FINAL_OUTPUT_HTTP_PROBING" ]; then
    echo "[*] Sorting results into status code directories..."

    # Estrae il contenuto della PRIMA parentesi quadra ($2 spezzando su '[')
    STATUS_CODES=$(awk -F'[' '{print $2}' "$FINAL_OUTPUT_HTTP_PROBING" | awk -F']' '{print $1}' | grep -E '^[0-9]{3}$' | sort -u)

    for code in $STATUS_CODES; do
        CODE_DIR="$DIR_TARGET_HTTP_PROBING/$code"
        mkdir -p "$CODE_DIR"
        
        # Isola solo le righe dove lo status code si trova nella PRIMA parentesi quadra
        awk -F'[' -v c="$code]" '$2 ~ "^"c' "$FINAL_OUTPUT_HTTP_PROBING" > "$CODE_DIR/${code}_hosts.txt"
    done

    echo -e "[+] Status code sorting completed.$\n"
fi



#TODO: sanificare input primo argomento perchè se fornisco "test 1!!!!" mi scrive "test1clearclear"
#TODO: implementare funzionalità OUTOFSCOPE.
