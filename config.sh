#!/bin/sh
IMG_DIR="/storage/emulated/0/exexex1"
GADGET_G1="/config/usb_gadget/g1"
SAVED_FN_FILE="/data/local/tmp/.exexex1_fn"
HISTORY_FILE="$IMG_DIR/.history"
LOG_FILE="$IMG_DIR/debug.log"
CONFIG_FILE="$IMG_DIR/settings.cfg"

DEBUG=0
FAST_IO=1
[ -f "$CONFIG_FILE" ] && . "$CONFIG_FILE"

R="\033[0m"
W="\033[97m"
G="\033[90m"
B="\033[1m"
OK="\033[92m"
ER="\033[91m"
