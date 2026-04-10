#!/bin/sh

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ANTUMBRA="${SCRIPT_DIR}/bin/antumbra"
DA="${SCRIPT_DIR}/bin/DA_MT6886.bin"
AUTH="${SCRIPT_DIR}/bin/auth_sv6.auth"
PRELOADER_IMG="${SCRIPT_DIR}/bin/preloader_raw.img"
NOTICES_FILE="${SCRIPT_DIR}/THIRD_PARTY_NOTICES.txt"

C_RESET=""
C_HEADER=""
C_INFO=""
C_WARN=""
C_ERR=""

init_colors() {
    if [ -t 1 ] && command -v tput >/dev/null 2>&1; then
        colors="$(tput colors 2>/dev/null || printf 0)"
        if [ "${colors}" -ge 8 ] 2>/dev/null; then
            C_RESET="$(tput sgr0)"
            C_HEADER="$(tput setaf 6)"
            C_INFO="$(tput setaf 4)"
            C_WARN="$(tput setaf 3)"
            C_ERR="$(tput setaf 1)"
        fi
    fi
}

clear_screen() {
    if command -v clear >/dev/null 2>&1; then
        clear
    else
        printf "\n"
    fi
}

wait_and_clear() {
    printf "Press Enter to continue..."
    IFS= read -r _
    clear_screen
}

cleanup_state() {
    rm -f .antumbra_state
}

check_common() {
    if [ ! -f "${ANTUMBRA}" ]; then
        printf "%sError: %s not found%s\n" "${C_ERR}" "${ANTUMBRA}" "${C_RESET}" >&2
        exit 1
    fi
    if [ ! -f "${DA}" ]; then
        printf "%sError: %s not found%s\n" "${C_ERR}" "${DA}" "${C_RESET}" >&2
        exit 1
    fi
    if [ ! -f "${AUTH}" ]; then
        printf "%sError: %s not found%s\n" "${C_ERR}" "${AUTH}" "${C_RESET}" >&2
        exit 1
    fi
    if [ ! -x "${ANTUMBRA}" ]; then
        chmod +x "${ANTUMBRA}"
    fi
}

run_read() {
    printf "Partition to read: "
    IFS= read -r partition
    if [ -z "${partition}" ]; then
        printf "Error: partition is required\n" >&2
        return 1
    fi

    printf "Output file [%s.bin]: " "${partition}"
    IFS= read -r output_file
    output_file="${output_file:-${partition}.bin}"

    "${ANTUMBRA}" -v upload --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" "${partition}" "${output_file}"
}

run_flash() {
    printf "Partition to flash: "
    IFS= read -r partition
    if [ -z "${partition}" ]; then
        printf "Error: partition is required\n" >&2
        return 1
    fi

    printf "Input file path: "
    IFS= read -r input_file
    if [ -z "${input_file}" ]; then
        printf "Error: input file is required\n" >&2
        return 1
    fi
    if [ ! -f "${input_file}" ]; then
        printf "Error: %s not found\n" "${input_file}" >&2
        return 1
    fi

    "${ANTUMBRA}" -v download --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" "${partition}" "${input_file}"
}

run_reboot() {
    "${ANTUMBRA}" -v reboot --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}"
}

run_flash_preloader() {
    if [ ! -f "${PRELOADER_IMG}" ]; then
        printf "Error: %s not found\n" "${PRELOADER_IMG}" >&2
        return 1
    fi

    "${ANTUMBRA}" -v download --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" preloader "${PRELOADER_IMG}"
    "${ANTUMBRA}" -v download --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" preloader_backup "${PRELOADER_IMG}"
    "${ANTUMBRA}" -v reboot --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}"
}

run_unlock_bootloader() {
    "${ANTUMBRA}" -v seccfg --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" unlock
    "${ANTUMBRA}" -v reboot --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}"
}

run_relock_bootloader() {
    "${ANTUMBRA}" -v seccfg --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}" lock
    "${ANTUMBRA}" -v reboot --da "${DA}" --auth "${AUTH}" --pl "${PRELOADER_IMG}"
}

run_show_notices() {
    if [ ! -f "${NOTICES_FILE}" ]; then
        printf "Error: %s not found\n" "${NOTICES_FILE}" >&2
        return 1
    fi
    clear_screen
    cat "${NOTICES_FILE}"
    printf "\n\n"
}

init_colors
check_common

while :; do
    clear_screen
    printf "%sIncludes Penumbra by shomy and r0rt1z2.%s\n" "${C_INFO}" "${C_RESET}"
    printf "%sSee option 8 for licensing and third-party notices.%s\n\n" "${C_INFO}" "${C_RESET}"
    printf "%sChoose action:%s\n" "${C_HEADER}" "${C_RESET}"
    printf "1) Read partition\n"
    printf "2) Flash partition\n"
    printf "3) Reboot device\n"
    printf "4) Flash preloader\n"
    printf "5) Unlock bootloader\n"
    printf "6) Relock bootloader\n"
    printf "8) About and Licenses\n"
    printf "0) Exit\n"
    printf "Selection: "
    IFS= read -r choice

    case "${choice}" in
        1) clear_screen; run_read || true ;;
        2) clear_screen; run_flash || true ;;
        3) clear_screen; run_reboot || true; cleanup_state ;;
        4) clear_screen; run_flash_preloader || true; cleanup_state ;;
        5) clear_screen; run_unlock_bootloader || true; cleanup_state ;;
        6) clear_screen; run_relock_bootloader || true; cleanup_state ;;
        8) clear_screen; run_show_notices || true ;;
        0) exit 0 ;;
        *) printf "%sInvalid selection%s\n" "${C_ERR}" "${C_RESET}" ;;
    esac

    wait_and_clear
done