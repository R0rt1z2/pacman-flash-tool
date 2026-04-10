#!/bin/sh

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ANTUMBRA="${SCRIPT_DIR}/bin/antumbra"
DA="${SCRIPT_DIR}/bin/DA_MT6886.bin"
AUTH="${SCRIPT_DIR}/bin/auth_sv6.auth"
PRELOADER_IMG="${SCRIPT_DIR}/bin/preloader_raw.img"

if [ ! -f "${ANTUMBRA}" ]; then
    printf "Error: %s not found\n" "${ANTUMBRA}" >&2
    exit 1
fi

if [ ! -f "${DA}" ]; then
    printf "Error: %s not found\n" "${DA}" >&2
    exit 1
fi

if [ ! -f "${AUTH}" ]; then
    printf "Error: %s not found\n" "${AUTH}" >&2
    exit 1
fi

if [ ! -f "${PRELOADER_IMG}" ]; then
    printf "Error: %s not found\n" "${PRELOADER_IMG}" >&2
    exit 1
fi

if [ ! -x "${ANTUMBRA}" ]; then
    chmod +x "${ANTUMBRA}"
fi

printf "Flashing preloader from %s...\n" "${PRELOADER_IMG}"
"${ANTUMBRA}" -v download --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" preloader "${PRELOADER_IMG}" "$@"

printf "Flashing preloader_backup from %s...\n" "${PRELOADER_IMG}"
"${ANTUMBRA}" -v download --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" preloader_backup "${PRELOADER_IMG}" "$@"

printf "Rebooting device...\n"
"${ANTUMBRA}" -v reboot --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" "$@"

printf "Done.\n"
