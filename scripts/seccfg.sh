#!/bin/sh

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ANTUMBRA="${SCRIPT_DIR}/bin/antumbra"
DA="${SCRIPT_DIR}/bin/DA_MT6886.bin"
AUTH="${SCRIPT_DIR}/bin/auth_sv6.auth"
PRELOADER_IMG="${SCRIPT_DIR}/bin/preloader_raw.img"

if [ $# -lt 1 ]; then
    printf "Enter seccfg action (lock/unlock): " >&2
    IFS= read -r ACTION
else
    ACTION="$1"
fi

if [ -z "${ACTION}" ]; then
    printf "Error: action is required.\n" >&2
    printf "Usage: %s <lock|unlock>\n" "$0" >&2
    exit 1
fi

case "$ACTION" in
    lock|unlock) ;;
    *) printf "Error: invalid action '%s' (use lock or unlock)\n" "$ACTION" >&2; exit 1 ;;
esac

if [ ! -f "${DA}" ]; then
    printf "Error: %s not found\n" "${DA}" >&2
    exit 1
fi

if [ ! -f "${AUTH}" ]; then
    printf "Error: %s not found\n" "${AUTH}" >&2
    exit 1
fi

if [ ! -x "${ANTUMBRA}" ]; then
    chmod +x "${ANTUMBRA}"
fi

"${ANTUMBRA}" -v seccfg --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" "${ACTION}"

printf "Rebooting device...\n"
"${ANTUMBRA}" -v reboot --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}"

printf "Done.\n"