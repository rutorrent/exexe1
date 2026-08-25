#!/bin/sh


apply_vendor_preset() {
    PRESET="$1"
    STR_VENDOR="Android"; STR_PROD="Mass Storage"; STR_SN="1234567890"
    case "$PRESET" in
        1) STR_VENDOR="Samsung";  STR_PROD="Portable SSD";       STR_SN="SMS987654321" ;;
        2) STR_VENDOR="SanDisk";  STR_PROD="Ultra USB 3.0";      STR_SN="SDS321456789" ;;
        3) STR_VENDOR="Kingston"; STR_PROD="DataTraveler 3.0";   STR_SN="KNG987123654" ;;
        4)
            printf "\n${G}  Enter Vendor Name:${R}\n  > "; read -r STR_VENDOR
            printf "${G}  Enter Product Name:${R}\n  > "; read -r STR_PROD
            printf "${G}  Enter Serial Number:${R}\n  > "; read -r STR_SN ;;
    esac
    if [ -d "$GADGET_G1" ]; then
        printf "%s" "$STR_VENDOR" > "$GADGET_G1/strings/0x409/manufacturer" 2>/dev/null
        printf "%s" "$STR_PROD"   > "$GADGET_G1/strings/0x409/product"      2>/dev/null
        printf "%s" "$STR_SN"     > "$GADGET_G1/strings/0x409/serialnumber" 2>/dev/null
        ok "Vendor preset applied: $STR_VENDOR $STR_PROD"
    else
        err "USB Gadget config path not found."
    fi
}

menu_vendor() {
    header
    printf "${W}  USB Vendor / Device Presets${R}\n"; div
    printf "  ${G}1${R} Samsung Portable SSD\n"
    printf "  ${G}2${R} SanDisk Ultra USB 3.0\n"
    printf "  ${G}3${R} Kingston DataTraveler\n"
    printf "  ${G}4${R} Custom Name...\n"
    printf "\n  > "; read -r VPICK
    apply_vendor_preset "$VPICK"
    pause
}
