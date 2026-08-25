#!/bin/sh


check_root() {
    if [ "$(id -u)" != "0" ]; then
        err "Root access required. Run via su."
        exit 1
    fi
}

init_dir() { mkdir -p "$IMG_DIR"; touch "$HISTORY_FILE"; }

free_mb() {
    VAL=$(df "$IMG_DIR" 2>/dev/null | awk 'NR==2{print $4}')
    NUM=$(printf '%s' "$VAL" | tr -d ' ' | sed 's/[^0-9KkMmGg]//g')
    UNIT=$(printf '%s' "$NUM" | sed 's/[0-9]//g' | tr '[:lower:]' '[:upper:]')
    DIGITS=$(printf '%s' "$NUM" | sed 's/[^0-9]//g')
    case "$UNIT" in
        G) DIGITS=$((DIGITS * 1024)) ;;
        K) DIGITS=$((DIGITS / 1024)) ;;
        M) ;;
        *) [ -n "$DIGITS" ] && DIGITS=$((DIGITS / 1024)) ;;
    esac
    [ -z "$DIGITS" ] && DIGITS=0
    printf '%s' "$DIGITS"
}

add_history() {
    FPATH="$1"
    [ -z "$FPATH" ] || [ ! -f "$FPATH" ] && return
    grep -vFx "$FPATH" "$HISTORY_FILE" 2>/dev/null > "$HISTORY_FILE.tmp"
    printf "%s\n" "$FPATH" >> "$HISTORY_FILE.tmp"
    tail -n 10 "$HISTORY_FILE.tmp" > "$HISTORY_FILE"
    rm -f "$HISTORY_FILE.tmp"
}
