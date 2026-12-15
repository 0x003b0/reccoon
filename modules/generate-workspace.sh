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

    # Verifica se sudo ha già le credenziali in cache (0 = già autenticato, 1 = chiederà password)
    if sudo -n true 2>/dev/null; then
        NEED_CLEAR=false
    else
        NEED_CLEAR=true
    fi

    # Chiede la password (se necessario) e crea/assegna la cartella
    if ! sudo -p "${MAGENTA}[?] Sudo password: ${NC}" mkdir -p "$DIR_TARGET" || ! sudo chown -R "$USER:$USER" "$BASE_DIR"; then
        echo -e "${RED}[-] Error: Failed to create directory $DIR_TARGET even with sudo.${NC}" >&2
        exit 1
    fi

    # Se ha mostrato il prompt della password, risale di 1 riga e la cancella
    if [ "$NEED_CLEAR" = true ]; then
        printf "\033[1A\033[2K"
    fi
fi
