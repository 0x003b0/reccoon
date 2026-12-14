#!/bin/bash

# ==============================================================================
# Network Rate Limiting
# ==============================================================================

IFACE=$(ip route | grep default | awk '{print $5}' | head -n1)
KEEPALIVE_PID=""

cleanup() {
    if [ -n "$KEEPALIVE_PID" ]; then
        kill "$KEEPALIVE_PID" 2>/dev/null
    fi
    
    if [ -n "$IFACE" ]; then
        sudo tc qdisc del dev "$IFACE" root 2>/dev/null
    fi
}

trap cleanup EXIT

if [ -n "$IFACE" ] && command -v tc >/dev/null 2>&1; then
    echo -e "${GRAY}[*] Applying network rate limit on $IFACE (1.5 Mbit/s) to prevent traffic congestion...${NC}\n"
    
    if sudo -v; then
        sudo tc qdisc replace dev "$IFACE" root tbf rate 1500kbit burst 32kbit latency 400ms 2>/dev/null
        
        ( while true; do sudo -n true 2>/dev/null; sleep 60; done ) &
        KEEPALIVE_PID=$!
    else
        echo -e "${YELLOW}[!] Warning: sudo authentication failed. Skipping network rate limit.${NC}\n"
    fi
fi