#!/bin/sh


menu_create_blank() {
    header
    printf "${W}  Create Blank Image${R}\n"; div
    FREE=$(free_mb)
    info "Free space: ${FREE} MB"

    printf "\n${G}  File name (without extension):${R}\n  > "
    read -r BNAME
    [ -z "$BNAME" ] && { err "Name cannot be empty."; pause; return; }

    BFILE="$IMG_DIR/${BNAME}.img"
    [ -f "$BFILE" ] && { err "File already exists."; pause; return; }

    printf "\n${G}  Size in MB (free: ${FREE} MB):${R}\n  > "
    read -r BSIZE

    if ! printf '%s' "$BSIZE" | grep -qE '^[0-9]+$' || [ "$BSIZE" -lt 1 ]; then
        err "Invalid size."; pause; return
    fi
    [ "$BSIZE" -gt "$FREE" ] && { err "Not enough space."; pause; return; }

    printf "\n${W}  Filesystem:${R}\n"
    printf "  ${G}1${R} FAT32\n  ${G}2${R} exFAT\n  ${G}3${R} None (Raw)\n\n  > "
    read -r FMT

    header; printf "${W}  Creating...${R}\n"; div; printf "\n"
    info "Creating ${BNAME}.img (${BSIZE} MB)..."
    log "Creating: $BFILE size=$BSIZE fmt=$FMT"

    if command -v pv >/dev/null 2>&1; then
        dd if=/dev/zero bs=1M count="$BSIZE" 2>>"$LOG_FILE" | pv -s "${BSIZE}M" > "$BFILE"
    else
        dd if=/dev/zero of="$BFILE" bs=1M count="$BSIZE" status=progress 2>>"$LOG_FILE"
    fi

    [ $? -ne 0 ] && { err "DD error."; pause; return; }
    ok "File created."
    format_image_fs "$FMT" "$BFILE"
    checksum_image "$BFILE"
    add_history "$BFILE"
    printf "\n"; ok "Done -> ${BNAME}.img  [${BSIZE} MB]"
    log "Blank OK: $BFILE"
    pause
}
