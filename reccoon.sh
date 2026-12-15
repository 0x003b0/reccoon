#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# =========================================================================================================================
# RECCOON
# Usage: ./reccoon.sh -name "<company-name>" -d <target-domain> [-w wordlist] [-oos <subdomain>] [-oos-keyword <keyword>]
# =========================================================================================================================

source "$SCRIPT_DIR/ui/colors.sh"
source "$SCRIPT_DIR/ui/spinner.sh"
source "$SCRIPT_DIR/ui/help.sh"

# --- FLAGS ---
RAW_COMPANY_NAME=""
DOMAIN=""
CUSTOM_WORDLIST=""
OOS_EXACT_LIST=()
OOS_KEYWORD_LIST=()
POSITIONAL_ARGS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--h|-help|--help)
            show_help
            exit 0
            ;;
        -n|-name|--name)
            if [ -z "$2" ] || [[ "$2" == -* ]]; then
                echo -e "${RED}[-] Error: Option $1 requires a company/target name.${NC}" >&2
                exit 1
            fi
            RAW_COMPANY_NAME="$2"
            shift 2
            ;;
        -d|-domain|--domain)
            if [ -z "$2" ] || [[ "$2" == -* ]]; then
                echo -e "${RED}[-] Error: Option $1 requires a target domain.${NC}" >&2
                exit 1
            fi
            DOMAIN="$2"
            shift 2
            ;;
        -w|-wordlist|--wordlist)
            if [ -z "$2" ] || [[ "$2" == -* ]]; then
                echo -e "${RED}[-] Error: Option $1 requires a wordlist file path.${NC}" >&2
                exit 1
            fi
            CUSTOM_WORDLIST="$2"
            shift 2
            ;;
        -oos|-oos-exact)
            if [ -z "$2" ] || [[ "$2" == -* ]]; then
                echo -e "${RED}[-] Error: Option $1 requires a subdomain argument.${NC}" >&2
                exit 1
            fi
            OOS_EXACT_LIST+=("$2")
            shift 2
            ;;
        -oos-keyword|-oos-kw)
            if [ -z "$2" ] || [[ "$2" == -* ]]; then
                echo -e "${RED}[-] Error: Option $1 requires a keyword argument.${NC}" >&2
                exit 1
            fi
            OOS_KEYWORD_LIST+=("$2")
            shift 2
            ;;
        -*)
            echo -e "${RED}[-] Error: Unknown option $1${NC}" >&2
            echo -e "[*] Run '$0 --help' for usage information." >&2
            exit 1
            ;;
        *)
            POSITIONAL_ARGS+=("$1")
            shift
            ;;
    esac
done

# Fallback posizionale (mantiene compatibilità con il vecchio stile senza flag)
[[ -z "$RAW_COMPANY_NAME" && ${#POSITIONAL_ARGS[@]} -ge 1 ]] && RAW_COMPANY_NAME="${POSITIONAL_ARGS[0]}"
[[ -z "$DOMAIN" && ${#POSITIONAL_ARGS[@]} -ge 2 ]] && DOMAIN="${POSITIONAL_ARGS[1]}"
[[ -z "$CUSTOM_WORDLIST" && ${#POSITIONAL_ARGS[@]} -ge 3 ]] && CUSTOM_WORDLIST="${POSITIONAL_ARGS[2]}"

if [ -z "$RAW_COMPANY_NAME" ] || [ -z "$DOMAIN" ]; then
    echo -e "${RED}[-] Error: Both company name (-name) and target domain (-d) are required.${NC}" >&2
    echo "[*] Usage: $0 -name \"<company-name>\" -d <target-domain> [-w <wordlist>] [-oos <subdomain>] [-oos-keyword <keyword>]" >&2
    exit 1
fi

CLIENTE=$(echo "$RAW_COMPANY_NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9_-]+/-/g' | sed -E 's/^-+|-+$//g')

if [ -z "$CLIENTE" ]; then
    echo -e "${RED}[-] Error: Company name must contain at least one valid alphanumeric character.${NC}" >&2
    exit 1
fi

DATA=$(date +%Y%m%d)
BASE_DIR="${DATA}_${CLIENTE}"
DIR_RECON="${DATA}_${CLIENTE}/recon"
DIR_TARGET="${DATA}_${CLIENTE}/recon/subdomains"

if [ -d "$BASE_DIR" ]; then
    echo -e "${RED}[-] Error: Directory '$BASE_DIR' already exists. Please remove/rename it or use a different company name.${NC}" >&2
    exit 1
fi

# Wordlist Handling & Verification (Custom or Default)
if [ -n "$CUSTOM_WORDLIST" ]; then
    if [ -f "$CUSTOM_WORDLIST" ]; then
        WORDLIST="$CUSTOM_WORDLIST"
    else
        echo -e "${RED}[-] Error: Custom wordlist file '$CUSTOM_WORDLIST' not found.${NC}" >&2
        exit 1
    fi
else
    # Search for the default wordlist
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

source "$SCRIPT_DIR/modules/generate-workspace.sh"
source "$SCRIPT_DIR/modules/network.sh"
source "$SCRIPT_DIR/ui/main-banner.sh"
source "$SCRIPT_DIR/modules/out-of-scope.sh"
source "$SCRIPT_DIR/modules/passive-enumeration.sh"
source "$SCRIPT_DIR/modules/active-enumeration.sh"
source "$SCRIPT_DIR/merge-and-sort/merge-raw-output.sh"

# ------------------------------------------------------------------------------------------------------------------
# Prompt the user to run port scanning on discovered subdomains:
# - Yes --> run naabu --> run httpx
# - No  --> run httpx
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

HTTPX_INPUT_FILE="$FINAL_OUTPUT_SUBDOMAINS"

source "$SCRIPT_DIR/modules/port-scanning.sh"
source "$SCRIPT_DIR/modules/probing-http.sh"

echo -e "${GREEN}[+] Execution finished.\n${NC}"

# TODO: Implement out-of-scope subdomains filtering