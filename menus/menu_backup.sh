#!/bin/sh


menu_backup_restore() {
    header; printf "${W}  Backup & Restore (.tar.gz in IMG_DIR)${R}\n"; div
    printf "  ${G}1${R} Create Archive of All Images\n"
    printf "  ${G}2${R} Restore / Extract Archive\n"
    printf "\n  > "; read -r BRAC

    if [ "$BRAC" = "1" ]; then
        info "Archiving $IMG_DIR..."
        tar -czf "$IMG_DIR/backup_$(date +%Y%m%d_%H%M%S).tar.gz" -C "$IMG_DIR" --exclude="*.tar.gz" .
        ok "Archive created."
    elif [ "$BRAC" = "2" ]; then
        TMPLIST="$IMG_DIR/.tarlist"
        find "$IMG_DIR" -maxdepth 1 -name "*.tar.gz" > "$TMPLIST"
        pick_image "Select backup archive:" || { rm -f "$TMPLIST"; pause; return; }
        tar -xzf "$SELECTED_IMG" -C "$IMG_DIR"
        ok "Archive restored."
        rm -f "$TMPLIST"
    fi
    pause
}
