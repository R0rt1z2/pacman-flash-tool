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
    printf "Enter partition to write: " >&2
    IFS= read -r PARTITION
else
    PARTITION="$1"
fi

if [ $# -lt 2 ]; then
    printf "Enter input file path: " >&2
    IFS= read -r INPUT_FILE
else
    INPUT_FILE="$2"
fi

if [ -z "${PARTITION}" ]; then
    printf "Error: partition is required.\n" >&2
    printf "Usage: %s <partition> <input_file>\n" "$0" >&2
    exit 1
fi

if [ -z "${INPUT_FILE}" ]; then
    printf "Error: input_file is required.\n" >&2
    printf "Usage: %s <partition> <input_file>\n" "$0" >&2
    exit 1
fi

if [ ! -f "${INPUT_FILE}" ]; then
    printf "Error: %s not found\n" "${INPUT_FILE}" >&2
    exit 1
fi

if [ ! -x "${ANTUMBRA}" ]; then
    chmod +x "${ANTUMBRA}"
fi

"${ANTUMBRA}" -v download --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" "${PARTITION}" "${INPUT_FILE}"