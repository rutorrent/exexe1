#!/bin/sh


apply_fast_io() {
    if [ "$FAST_IO" = "1" ]; then
        log "Applying Fast I/O optimizations..."
        for lun_dir in "$GADGET_G1/functions/mass_storage.usb0/lun."*; do
            [ -d "$lun_dir" ] && echo "0" > "$lun_dir/nofua" 2>/dev/null
        done
    fi
}

usb_fix() {
    info "Executing USB Fix & Reset..."
    log "Executing usb_fix"
    setprop sys.usb.config none 2>/dev/null
    sleep 1
    [ -d "$GADGET_G1" ] && rm -f "$GADGET_G1/configs/b.1/f"* 2>/dev/null
    setprop sys.usb.config mass_storage,adb 2>/dev/null
    ok "USB subsystem re-initialized."
}

fastboot_fix() {
    info "Applying FastBoot Fix..."
    log "Executing fastboot_fix"
    setprop sys.usb.config none 2>/dev/null
    sleep 1
    if [ -d "$GADGET_G1" ]; then
        echo "" > "$GADGET_G1/UDC" 2>/dev/null
        sleep 1
        UDC_NAME=$(ls /sys/class/udc 2>/dev/null | head -n 1)
        [ -n "$UDC_NAME" ] && echo "$UDC_NAME" > "$GADGET_G1/UDC" 2>/dev/null
    fi
    setprop sys.usb.config adb 2>/dev/null
    ok "FastBoot fix applied."
}

setup_multilun() {
    log "setup_multilun called"
    [ ! -d "$GADGET_G1/functions/mass_storage.usb0" ] && { err "mass_storage.usb0 missing."; return 1; }

    CURR_FN=$(ls -la "$GADGET_G1/configs/b.1/" 2>/dev/null | awk '/->/{print $NF}' | xargs basename 2>/dev/null | head -1)
    printf "%s" "$CURR_FN" > "$SAVED_FN_FILE"

    for lun in 0 1 2 3; do
        [ -d "$GADGET_G1/functions/mass_storage.usb0/lun.$lun" ] &&
            printf "" > "$GADGET_G1/functions/mass_storage.usb0/lun.$lun/file" 2>/dev/null
    done

    shift
    IMG0="$1"; ROT0="${2:-0}"
    if [ -n "$IMG0" ]; then
        printf "" > "$GADGET_G1/functions/mass_storage.usb0/lun.0/file" 2>/dev/null
        printf "%s" "$IMG0" > "$GADGET_G1/functions/mass_storage.usb0/lun.0/file" 2>/dev/null
        printf "%s" "$ROT0" > "$GADGET_G1/functions/mass_storage.usb0/lun.0/cdrom" 2>/dev/null
        printf "%s" "$ROT0" > "$GADGET_G1/functions/mass_storage.usb0/lun.0/ro" 2>/dev/null
        printf "1"           > "$GADGET_G1/functions/mass_storage.usb0/lun.0/removable" 2>/dev/null
    fi

    shift 2
    while [ "$#" -ge 2 ]; do
        LUN_IMG="$1"; LUN_ID="$2"; LUN_ROT="${3:-0}"
        if [ -d "$GADGET_G1/functions/mass_storage.usb0/lun.$LUN_ID" ]; then
            printf "%s" "$LUN_IMG" > "$GADGET_G1/functions/mass_storage.usb0/lun.$LUN_ID/file"   2>/dev/null
            printf "%s" "$LUN_ROT" > "$GADGET_G1/functions/mass_storage.usb0/lun.$LUN_ID/cdrom"  2>/dev/null
            printf "%s" "$LUN_ROT" > "$GADGET_G1/functions/mass_storage.usb0/lun.$LUN_ID/ro"     2>/dev/null
            printf "1"             > "$GADGET_G1/functions/mass_storage.usb0/lun.$LUN_ID/removable" 2>/dev/null
        fi
        shift 3
    done

    rm -f "$GADGET_G1/configs/b.1/f"* 2>/dev/null
    ln -s "$GADGET_G1/functions/mass_storage.usb0" "$GADGET_G1/configs/b.1/f1" 2>/dev/null
    setprop sys.usb.config mass_storage 2>/dev/null
    apply_fast_io
    ok "Multi-LUN / Storage active!"
}

teardown_gadget() {
    log "teardown_gadget"
    for lun in 0 1 2 3; do
        [ -f "$GADGET_G1/functions/mass_storage.usb0/lun.$lun/file" ] &&
            printf "" > "$GADGET_G1/functions/mass_storage.usb0/lun.$lun/file" 2>/dev/null
    done
    rm -f "$GADGET_G1/configs/b.1/f"* 2>/dev/null
    PREV_FN=$(cat "$SAVED_FN_FILE" 2>/dev/null)
    if [ -n "$PREV_FN" ] && [ -e "$GADGET_G1/functions/$PREV_FN" ]; then
        ln -s "$GADGET_G1/functions/$PREV_FN" "$GADGET_G1/configs/b.1/f1" 2>/dev/null
        case "$PREV_FN" in
            ffs.adb) setprop sys.usb.config adb 2>/dev/null ;;
            ffs.mtp) setprop sys.usb.config mtp 2>/dev/null ;;
        esac
    fi
    rm -f "$SAVED_FN_FILE" 2>/dev/null
    ok "Safe disconnect complete."
}

do_hotswap() {
    header
    printf "${W}  Hot Swap / Mount New Image${R}\n"; div
    pick_image "Select new image for LUN 0 (Hot Swap):" || return
    HIMG="$SELECTED_IMG"
    IS_CDROM=0
    case "$HIMG" in *.iso|*.ISO) IS_CDROM=1 ;; esac
    info "Swapping image on the fly..."
    echo ""         > "$GADGET_G1/functions/mass_storage.usb0/lun.0/file"  2>/dev/null
    echo "$HIMG"    > "$GADGET_G1/functions/mass_storage.usb0/lun.0/file"  2>/dev/null
    echo "$IS_CDROM"> "$GADGET_G1/functions/mass_storage.usb0/lun.0/cdrom" 2>/dev/null
    echo "$IS_CDROM"> "$GADGET_G1/functions/mass_storage.usb0/lun.0/ro"    2>/dev/null
    apply_fast_io
    ok "Hot Swap completed! Mounted: $(basename "$HIMG")"
    pause
}
