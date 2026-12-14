#!/bin/bash

# ==============================================================================
# Spinner Animation UI
# ==============================================================================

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