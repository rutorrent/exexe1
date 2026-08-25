#!/bin/sh


menu_file_ops() {
    while true; do
        header; printf "${W}  File Manager & Management${R}\n"; div
        pick_image "Select image to manage:" || { pause; return; }
        TARGET="$SELECTED_IMG"
        FNAME=$(basename "$TARGET")

        header; printf "${W}  Managing: $FNAME${R}\n"
        info "Type: $(detect_image_type "$TARGET")"; div
        printf "  ${G}1${R} Rename image\n"
        printf "  ${G}2${R} Clone image (copy)\n"
        printf "  ${G}3${R} Resize image (truncate)\n"
        printf "  ${G}4${R} Checksum (MD5/SHA256)\n"
        printf "  ${G}5${R} Backup image to archive\n"
        printf "  ${G}6${R} Delete image\n"
        printf "\n  ${G}0${R} Back\n\n  > "; read -r FOP

        case "$FOP" in
            1) printf "\n${G}  New filename (without ext):${R}\n  > "; read -r NEWN
               [ -n "$NEWN" ] && mv "$TARGET" "$IMG_DIR/${NEWN}.img" && ok "Renamed."; pause ;;
            2) printf "\n${G}  Clone name (without ext):${R}\n  > "; read -r CLONEN
               [ -n "$CLONEN" ] && cp "$TARGET" "$IMG_DIR/${CLONEN}.img" && ok "Cloned."; pause ;;
            3) printf "\n${G}  New size in MB:${R}\n  > "; read -r NEWMB
               printf '%s' "$NEWMB" | grep -qE '^[0-9]+$' && truncate -s "${NEWMB}M" "$TARGET" && ok "Resized."; pause ;;
            4) checksum_image "$TARGET"; pause ;;
            5) tar -czf "${TARGET}.tar.gz" -C "$IMG_DIR" "$FNAME" && ok "Backup: ${FNAME}.tar.gz"; pause ;;
            6) rm -f "$TARGET" && ok "Deleted."; pause ;;
            0) break ;;
        esac
    done
}
