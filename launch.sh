#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export CX_BOTTLE_PATH="$PWD/local/bottles"
wine="$PWD/local/runtime/bin/wine"
cd "$CX_BOTTLE_PATH/Promilia/drive_c/YostarGames/AZUPRO_JP_Gamelauncher"
if [[ "${1:-}" == --retina ]]; then
    "$wine" --bottle Promilia reg.exe add 'HKCU\Software\Wine\Mac Driver' /v RetinaMode /d Y /f
elif [[ "${1:-}" == --standard ]]; then
    "$wine" --bottle Promilia reg.exe add 'HKCU\Software\Wine\Mac Driver' /v RetinaMode /d N /f
elif [[ $# -gt 0 ]]; then
    echo "Usage: ./launch.sh [--retina|--standard]" >&2
    exit 1
fi
exec "$wine" --bottle Promilia AZUPRO_JP_Gamelauncher.exe --disable-gpu
