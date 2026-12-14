#!/bin/bash

# ==============================================================================
# Help / Usage Menu
# ==============================================================================

show_help() {
    echo -e "${BOLD_CYAN}RECCOON - Target Enumeration & Probing${NC}"
    echo ""
    echo -e "${BOLD_WHITE}USAGE:${NC}"
    echo -e "  ./reccoon.sh \"<company-name>\" <target-domain> [wordlist] [options]"
    echo ""
    echo -e "${BOLD_WHITE}ARGUMENTS:${NC}"
    echo -e "  ${CYAN}<company-name>${NC}          Target or company name (used for the output directory)"
    echo -e "  ${CYAN}<target-domain>${NC}         Root domain to enumerate (e.g., example.com)"
    echo -e "  ${CYAN}[wordlist]${NC}              Optional path to a custom wordlist for active bruteforcing"
    echo ""
    echo -e "${BOLD_WHITE}OPTIONS:${NC}"
    echo -e "  ${CYAN}-oos, -oos-exact${NC} <domain>     Exclude an exact subdomain and its children"
    echo -e "                                (e.g., -oos dev.example.com blocks dev.example.com & *.dev.example.com)"
    echo -e "  ${CYAN}-oos-keyword, -oos-kw${NC} <word>  Exclude any subdomain containing the specified keyword"
    echo -e "                                (e.g., -oos-keyword test blocks *test*.example.com)"
    echo -e "  ${CYAN}-h, --h, -help, --help${NC}        Show this help message and exit"
    echo ""
    echo -e "${BOLD_WHITE}EXAMPLES:${NC}"
    echo -e "  ./reccoon.sh \"Reccoon Corp\" example.com"
    echo -e "  ./reccoon.sh \"Reccoon Corp\" example.com /path/to/wordlist.txt"
    echo -e "  ./reccoon.sh \"Reccoon Corp\" example.com -oos staging.example.com"
    echo -e "  ./reccoon.sh \"Reccoon Corp\" example.com -oos-keyword legacy"
    echo -e "  ./reccoon.sh \"Reccoon Corp\" example.com -oos staging.example.com -oos-keyword legacy"
    echo ""
}