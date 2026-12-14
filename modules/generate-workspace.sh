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
        echo -e "${GRAY}[*] Current directory is not writable. Requesting sudo to create workspace...${NC}"
        if ! sudo mkdir -p "$DIR_TARGET" || ! sudo chown -R "$USER:$USER" "$BASE_DIR"; then
            echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET even with sudo.${NC}" >&2
            exit 1
        fi
    fi