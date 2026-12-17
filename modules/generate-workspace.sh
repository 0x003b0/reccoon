#!/bin/bash

# ==============================================================================
# Create the output workspace
# ==============================================================================

if [ -w "." ]; then
    if ! mkdir -p "$DIR_TARGET"; then
        echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET${NC}" >&2
        exit 1
    fi
else
    echo -e "${YELLOW}[*] Current directory is not writable. Requesting sudo to create workspace...${NC}"

    # Check if sudo credentials are already cached (0 = already authenticated, 1 = will prompt for password)
    if sudo -n true 2>/dev/null; then
        NEED_CLEAR=false
    else
        NEED_CLEAR=true
    fi

    # Ask for password (if needed) and create/assign the folder
    if ! sudo -p "$(printf '%b' "${MAGENTA}[?] Sudo password: ${NC}")" mkdir -p "$DIR_TARGET" || ! sudo chown -R "$USER:$USER" "$BASE_DIR"; then
        echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET even with sudo.${NC}" >&2
        exit 1
    fi

    # Clear both the sudo prompt line (if shown) and the initial message
    if [ "$NEED_CLEAR" = true ]; then
        printf "\033[1A\033[2K\033[1A\033[2K"
    else
        printf "\033[1A\033[2K"
    fi
fi
