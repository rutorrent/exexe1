#!/bin/sh


menu_emulate() {
    header
    printf "${W}  Emulation Mode${R}\n"; div
    printf "  ${G}1${R} Single Image (Standard / Fedora Live ISO)\n"
    printf "  ${G}2${R} Multi-LUN (Multiple drives simultaneously)\n"
    printf "\n  > "; read -r EMODE

    if [ "$EMODE" = "2" ]; then
        header; printf "${W}  Multi-LUN Setup (Up to 2 images)${R}\n"; div
        pick_image "Select Image for LUN 0:" || { pause; return; }
        IMG0="$SELECTED_IMG"
        printf "\n"
        pick_image "Select Image for LUN 1:" || { pause; return; }
        IMG1="$SELECTED_IMG"
        setup_multilun "multi" "$IMG0" 0 "$IMG1" 1
    else
        pick_image "Select image:" || { pause; return; }
        IMG="$SELECTED_IMG"
        IS_CDROM=0
        case "$IMG" in *.iso|*.ISO) IS_CDROM=1 ;; esac
        setup_multilun "single" "$IMG" "$IS_CDROM"
    fi

    while true; do
        printf "\n"; div
        printf "  ${G}1${R} Hot Swap (Change Image on the fly)\n"
        printf "  ${G}2${R} Disconnect & Stop Emulation\n"
        printf "\n  > "; read -r ACT
        case "$ACT" in
            1) do_hotswap ;;
            2) teardown_gadget; break ;;
            *) err "Invalid option." ;;
        esac
    done
    pause
}
