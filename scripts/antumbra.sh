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

if [ ! -x "${ANTUMBRA}" ]; then
    chmod +x "${ANTUMBRA}"
fi

"${ANTUMBRA}" -v --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" "$@"
