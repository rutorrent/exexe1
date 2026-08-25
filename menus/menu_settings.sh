#!/bin/sh


menu_settings() {
    while true; do
        header; printf "${W}  Settings & Tweaks${R}\n"; div
        printf "  ${G}1${R} Fast I/O Mode [Current: %s]\n" "$([ "$FAST_IO" = "1" ] && echo ON || echo OFF)"
        printf "  ${G}2${R} USB Fix & Reset\n"
        printf "  ${G}3${R} FastBoot Fix\n"
        printf "  ${G}4${R} Toggle Debug Mode [Current: %s]\n" "$([ "$DEBUG" = "1" ] && echo ON || echo OFF)"
        printf "  ${G}5${R} Clear Debug Logs\n"
        printf "\n  ${G}0${R} Back\n\n  > "; read -r SPICK

        case "$SPICK" in
            1) [ "$FAST_IO" = "1" ] && FAST_IO=0 || FAST_IO=1
               printf "DEBUG=%d\nFAST_IO=%d\n" "$DEBUG" "$FAST_IO" > "$CONFIG_FILE"
               ok "Fast I/O set to $FAST_IO"; pause ;;
            2) usb_fix; pause ;;
            3) fastboot_fix; pause ;;
            4) [ "$DEBUG" = "1" ] && DEBUG=0 || DEBUG=1
               printf "DEBUG=%d\nFAST_IO=%d\n" "$DEBUG" "$FAST_IO" > "$CONFIG_FILE"
               ok "Debug set to $DEBUG"; pause ;;
            5) rm -f "$LOG_FILE"; ok "Logs cleared."; pause ;;
            0) break ;;
        esac
    done
}
