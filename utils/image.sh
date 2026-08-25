#!/bin/sh


pick_image() {
    PROMPT="${1:-Select image}"
    TMPLIST="$IMG_DIR/.imglist_tmp"
    find "$IMG_DIR" -maxdepth 1 \( -name "*.img" -o -name "*.iso" -o -name "*.bin" \) 2>/dev/null | sort > "$TMPLIST"

    COUNT=0
    while IFS= read -r _LINE; do COUNT=$((COUNT + 1)); done < "$TMPLIST"

    if [ "$COUNT" = "0" ]; then
        err "No images found in $IMG_DIR"
        rm -f "$TMPLIST"; return 1
    fi

    printf "${W}  %s${R}\n" "$PROMPT"; div
    I=1
    while IFS= read -r FPATH; do
        FNAME=$(basename "$FPATH")
        SZ=$(du -m "$FPATH" 2>/dev/null | cut -f1)
        printf "  ${G}%d${R}  %s  ${G}[%s MB]${R}\n" "$I" "$FNAME" "$SZ"
        I=$((I + 1))
    done < "$TMPLIST"

    printf "\n  > "; read -r PICK

    if ! printf '%s' "$PICK" | grep -qE '^[0-9]+$' || [ "$PICK" -lt 1 ] || [ "$PICK" -gt "$COUNT" ]; then
        err "Invalid selection."; rm -f "$TMPLIST"; return 1
    fi

    SELECTED_IMG=$(awk "NR==$PICK" "$TMPLIST")
    rm -f "$TMPLIST"
    add_history "$SELECTED_IMG"
    return 0
}

detect_image_type() {
    FPATH="$1"
    [ ! -f "$FPATH" ] && { printf "Unknown"; return; }
    if command -v file >/dev/null 2>&1; then
        RES=$(file -b "$FPATH" 2>/dev/null)
        case "$RES" in
            *ISO*|*iso*) printf "ISO 9660 Image"; return ;;
            *FAT*|*fat*) printf "FAT Filesystem"; return ;;
            *ext*|*EXT*) printf "Linux EXT FS"; return ;;
        esac
    fi
    case "$FPATH" in
        *.iso|*.ISO) printf "ISO / Fedora Live Image"; return ;;
    esac
    printf "Raw / Disk Image"
}

checksum_image() {
    FPATH="$1"
    [ ! -f "$FPATH" ] && return
    info "Calculating checksums..."
    command -v md5sum    >/dev/null 2>&1 && info "MD5:    $(md5sum    "$FPATH" | awk '{print $1}')"
    command -v sha256sum >/dev/null 2>&1 && info "SHA256: $(sha256sum "$FPATH" | awk '{print $1}')"
    log "Checksum checked for $FPATH"
}

format_image_fs() {
    FMT="$1"; BFILE="$2"
    MFORMAT_BIN="/data/data/com.termux/files/usr/bin/mformat"
    case "$FMT" in
        1)
            info "Formatting FAT32..."
            if   [ -x "$MFORMAT_BIN" ]; then "$MFORMAT_BIN" -i "$BFILE" :: >>"$LOG_FILE" 2>&1
            elif command -v mformat   >/dev/null 2>&1; then mformat -i "$BFILE" :: >>"$LOG_FILE" 2>&1
            elif command -v mkfs.vfat >/dev/null 2>&1; then mkfs.vfat -F 32 "$BFILE" >>"$LOG_FILE" 2>&1
            else err "mformat/mkfs.vfat not found."; return 1; fi
            ok "FAT32 ready."; return 0 ;;
        2)
            info "Formatting exFAT..."
            command -v mkfs.exfat >/dev/null 2>&1 || { err "mkfs.exfat not found."; return 1; }
            mkfs.exfat "$BFILE" >>"$LOG_FILE" 2>&1 && ok "exFAT ready." && return 0
            return 1 ;;
        3)
            ok "Blank raw image ready."; return 0 ;;
    esac
    return 1
}
