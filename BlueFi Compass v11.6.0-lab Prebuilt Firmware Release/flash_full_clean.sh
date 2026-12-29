#!/bin/sh
set -e
DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
PORT_ARGS=""
if [ -n "${1:-}" ]; then PORT_ARGS="--port $1"; fi
python3 -m esptool --chip esp32c5 $PORT_ARGS --baud 460800 write-flash 0x0 "$DIR/firmware.factory.bin" 0x410000 "$DIR/littlefs.bin"
