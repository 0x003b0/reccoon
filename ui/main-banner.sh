#!/bin/bash

# ==============================================================================
# Banner Responsive ASCII
# ==============================================================================

ASCII_L1="                                 ⠀⠀⠀⢠⠤⣄⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣀⣄⠀⠀"
ASCII_L2="                                 ⠀⠀⠀⢸⣿⣎⢛⡶⠤⣤⣤⣤⣀⣀⡴⠞⣩⣵⣾⡇⠀"
ASCII_L3="                                 ⠀⠀⠀⠘⣞⡟⠁⠀⠘⠉⠀⠀⠀⠙⠁⣾⣿⣿⣹⠀⠀"
ASCII_L4="█▀▄ █▀▀ ▄▀▀ ▄▀▀ ▄▀▄ ▄▀▄ █▄ █     ⠀⠀⣴⢋⣦⡄⠀⢀⣀⣀⠀⠀⠀⢀⠙⢿⣡⠃⠀⠀"
ASCII_L5=" █▀▄ █▀▀ █   █   █ █ █ █ █ ▀█     ⠀⣠⡞⣡⣿⠟⣻⡆⣠⣾⠿⠿⣷⣍⠀⠀⠈⢳⡄⠀⠀"
ASCII_L6=" ▀ ▀ ▀▀▀ ▀▀▀ ▀▀▀ ▀▄▀ ▀▄▀ █  ▀     ⢾⣯⠘⣿⡿⣿⣿⡿⢿⣿⣀⣿⣿⣿⣿⡦⠀⠀⠹⣆⠀"
ASCII_L7="                                 ⠀⠙⢧⣿⣿⣿⠀⠀⠈⠻⢿⣿⣿⣿⡿⠋⠀⠀⢀⣘⣧"
ASCII_L8=" Target Enumeration & Probing     ⠀⠀⠈⠻⣯⣅⠀⠀⣐⣤⠀⠉⠉⠉⠀⢀⣠⡴⠟⠋⠁"
ASCII_L9="       by @0x003b0               ⠀⠀⠀⠀⠈⢿⣭⣉⣁⣤⠴⠾⠶⠒⠛⠉⠁⠀⠀⠀⠀"
ASCII_L10="                                                            "


get_vis_len() {
    echo -n "$1" | wc -m
}

ASCII_LEN=$(get_vis_len "$ASCII_L1")

MAX_VAL_LEN=${#CLIENTE}
[ ${#DOMAIN} -gt $MAX_VAL_LEN ] && MAX_VAL_LEN=${#DOMAIN}
[ ${#WORDLIST} -gt $MAX_VAL_LEN ] && MAX_VAL_LEN=${#WORDLIST}
[ ${#DIR_RECON} -gt $MAX_VAL_LEN ] && MAX_VAL_LEN=${#DIR_RECON}

FIELD_REQ_WIDTH=$((16 + MAX_VAL_LEN))

INNER_WIDTH=$FIELD_REQ_WIDTH
[ $ASCII_LEN -gt $INNER_WIDTH ] && INNER_WIDTH=$ASCII_LEN
INNER_WIDTH=$((INNER_WIDTH + 4))

BORDER_LINE=$(printf '─'%.0s $(seq 1 $INNER_WIDTH))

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

print_row() {
    local text="$1"
    local vis_len="$2"
    local pad_len=$((INNER_WIDTH - vis_len))
    local pad=""
    [ $pad_len -gt 0 ] && pad=$(printf '%*s' "$pad_len" '')
    echo -e "${BOLD_CYAN}│${NC}${text}${pad}${BOLD_CYAN}│${NC}"
}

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