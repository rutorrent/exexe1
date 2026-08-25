#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

. "$SCRIPT_DIR/config.sh"
. "$SCRIPT_DIR/utils/log.sh"
. "$SCRIPT_DIR/utils/fs.sh"
. "$SCRIPT_DIR/utils/image.sh"
. "$SCRIPT_DIR/usb/gadget.sh"
. "$SCRIPT_DIR/usb/vendor.sh"
. "$SCRIPT_DIR/menus/menu_create.sh"
. "$SCRIPT_DIR/menus/menu_emulate.sh"
. "$SCRIPT_DIR/menus/menu_files.sh"
. "$SCRIPT_DIR/menus/menu_settings.sh"
. "$SCRIPT_DIR/menus/menu_backup.sh"
. "$SCRIPT_DIR/menus/menu_status.sh"

main_menu() {
    while true; do
        header
        FREE=$(free_mb)
        printf "  ${G}- Free Space: %s MB${R}\n\n" "$FREE"
        div; printf "\n"
        printf "  ${G}1${R} Create Blank Image\n"
        printf "  ${G}2${R} Emulate Image (Single / Multi-LUN)\n"
        printf "  ${G}3${R} File Manager & Tools\n"
        printf "  ${G}4${R} USB Vendor Presets\n"
        printf "  ${G}5${R} Backup & Restore\n"
        printf "  ${G}6${R} Status & Info\n"
        printf "  ${G}S${R} Settings (Fast I/O, USB Fix, FastBoot, Debug)\n"
        printf "\n"; div
        printf "  ${G}0${R} Exit\n\n  > "
        read -r CHOICE

        case "$CHOICE" in
            1) menu_create_blank ;;
            2) menu_emulate ;;
            3) menu_file_ops ;;
            4) menu_vendor ;;
            5) menu_backup_restore ;;
            6) menu_status ;;
            S|s) menu_settings ;;
            0) header; printf "\n  ${G}exexex1 - goodbye.${R}\n\n"; exit 0 ;;
            *) err "Invalid choice."; sleep 1 ;;
        esac
    done
}

check_root
init_dir
log "=== exexex1 v1 ==="
main_menu
