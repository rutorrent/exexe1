#!/bin/sh


menu_status() {
    header; printf "${W}  Connection & Gadget Status${R}\n"; div
    ACTIVE0=$(cat "$GADGET_G1/functions/mass_storage.usb0/lun.0/file" 2>/dev/null)
    ACTIVE1=$(cat "$GADGET_G1/functions/mass_storage.usb0/lun.1/file" 2>/dev/null)
    printf "  ${G}LUN 0 Active:${R} %s\n" "${ACTIVE0:-None}"
    printf "  ${G}LUN 1 Active:${R} %s\n" "${ACTIVE1:-None}"
    printf "\n"
    printf "  ${G}Manufacturer:${R} $(cat "$GADGET_G1/strings/0x409/manufacturer"  2>/dev/null)\n"
    printf "  ${G}Product Name:${R}  $(cat "$GADGET_G1/strings/0x409/product"       2>/dev/null)\n"
    printf "  ${G}Serial Number:${R} $(cat "$GADGET_G1/strings/0x409/serialnumber"  2>/dev/null)\n"
    div; pause
}
