#!/bin/bash

# ==============================================================================
# Help / Usage Menu
# ==============================================================================

show_help() {
    echo ""
    echo -e "${BOLD_CYAN}RECCOON - Target Enumeration & Probing${NC}"
    echo ""
    echo -e "${BOLD_WHITE}USAGE:${NC}"
    echo -e "  ./reccoon.sh -name \"<company-name>\" -d <target-domain> [-w <wordlist>] [options]"
    echo ""
    echo -e "${BOLD_WHITE}REQUIRED FLAGS:${NC}"
    echo -e "  ${CYAN}-n, -name, --name${NC} <name>          Target or company name (used for the output directory)"
    echo -e "  ${CYAN}-d, -domain, --domain${NC} <domain>    Root domain to enumerate (e.g., example.com)"
    echo ""
    echo -e "${BOLD_WHITE}OPTIONAL FLAGS:${NC}"
    echo -e "  ${CYAN}-w, -wordlist, --wordlist${NC} <path>  Path to a custom wordlist for active bruteforcing"
    echo -e "  ${CYAN}-oos, -oos-exact${NC} <subdomain>      Exclude an exact subdomain and its children"
    echo -e "                                    (e.g., -oos dev.example.com blocks dev.example.com & *.dev.example.com)"
    echo -e "  ${CYAN}-oos-keyword, -oos-kw${NC} <word>      Exclude any subdomain containing the specified keyword"
    echo -e "                                    (e.g., -oos-keyword test blocks *test*.example.com)"
    echo -e "  ${CYAN}-h, --h, -help, --help${NC}            Show this help message and exit"
    echo ""
    echo -e "${BOLD_WHITE}EXAMPLES:${NC}"
    echo -e "  ./reccoon.sh -name \"Reccoon Corp\" -d example.com"
    echo -e "  ./reccoon.sh -name \"Reccoon Corp\" -d example.com -w /path/to/wordlist.txt"
    echo -e "  ./reccoon.sh -name \"Reccoon Corp\" -d example.com -oos staging.example.com"
    echo -e "  ./reccoon.sh -name \"Reccoon Corp\" -d example.com -oos-keyword legacy"
    echo -e "  ./reccoon.sh -name \"Reccoon Corp\" -d example.com -oos staging.example.com -oos-keyword legacy"
    echo ""
}
