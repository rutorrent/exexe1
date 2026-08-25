#!/bin/sh


log()  { [ "$DEBUG" = "1" ] && printf "[%s] %s\n" "$(date '+%H:%M:%S')" "$*" >> "$LOG_FILE"; }
err()  { printf "${ER}  X  %s${R}\n" "$*"; }
ok()   { printf "${OK}  >  %s${R}\n" "$*"; }
info() { printf "${G}  -  %s${R}\n" "$*"; }
div()  { printf "${G}  --------------------------------------${R}\n"; }

pause() {
    printf "\n${G}  [ press enter to continue ]${R}\n"
    read -r _PAUSE
}

header() {
    clear
    printf "${W}  %s${B}exexex1${R} ${G}v1.0 ${R}\n"
    printf "${G}  USB Image Emulator & Multi-LUN${R}\n\n"
}
