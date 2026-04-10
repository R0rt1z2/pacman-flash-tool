#!/bin/sh

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ANTUMBRA="${SCRIPT_DIR}/bin/antumbra"
DA="${SCRIPT_DIR}/bin/DA_MT6886.bin"
AUTH="${SCRIPT_DIR}/bin/auth_sv6.auth"
PRELOADER_IMG="${SCRIPT_DIR}/bin/preloader_raw.img"

if [ ! -f "${DA}" ]; then
    printf "Error: %s not found\n" "${DA}" >&2
    exit 1
fi

if [ ! -f "${AUTH}" ]; then
    printf "Error: %s not found\n" "${AUTH}" >&2
    exit 1
fi

if [ $# -lt 1 ]; then
    printf "Enter partition to read: " >&2
    IFS= read -r PARTITION
else
    PARTITION="$1"
fi

if [ -z "${PARTITION}" ]; then
    printf "Error: partition is required.\n" >&2
    printf "Usage: %s <partition> [output_file]\n" "$0" >&2
    exit 1
fi

if [ $# -lt 2 ]; then
    printf "Enter output file [default: %s.bin]: " "${PARTITION}" >&2
    IFS= read -r OUTPUT_FILE
    OUTPUT_FILE="${OUTPUT_FILE:-${PARTITION}.bin}"
else
    OUTPUT_FILE="$2"
fi

if [ ! -x "${ANTUMBRA}" ]; then
    chmod +x "${ANTUMBRA}"
fi

"${ANTUMBRA}" -v upload --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" "${PARTITION}" "${OUTPUT_FILE}"