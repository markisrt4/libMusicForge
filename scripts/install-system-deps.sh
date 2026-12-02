#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Install the native packages for selected optional features.
set -euo pipefail

usage() {
    printf '%s\n' +        'Usage: bash scripts/install-system-deps.sh [--mpd] [--analysis]' +        '  --mpd       Install a local MPD daemon on Debian, Ubuntu, or Termux.' +        '  --analysis  Install the native NumPy package on Termux.' +        'The base libMusicForge library needs no native system packages.'
}

mpd=false
analysis=false
for option in "$@"; do
    case "$option" in
        --mpd) mpd=true ;;
        --analysis) analysis=true ;;
        -h|--help) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
if ! "$mpd" && ! "$analysis"; then
    usage
    exit 0
fi

packages=()
if [[ -n ${TERMUX_VERSION:-} || ${PREFIX:-} == */com.termux/files/usr ]]; then
    if "$mpd"; then packages+=(mpd); fi
    if "$analysis"; then packages+=(python-numpy); fi
    pkg install "${packages[@]}"
    exit 0
fi

if "$analysis"; then
    printf '%s\n' "Install the Python analysis extra on Linux: python -m pip install '.[analysis]'"
fi
if "$mpd"; then
    if [[ $(uname -s) != Linux ]] || ! command -v apt-get >/dev/null 2>&1; then
        printf '%s\n' 'Install MPD with your system package manager.' >&2
        exit 1
    fi
    apt=(apt-get)
    if (( EUID != 0 )); then apt=(sudo apt-get); fi
    "${apt[@]}" update
    "${apt[@]}" install mpd
fi
