#!/usr/bin/env bash
# Builds the Temp2IoT firmware for the WeMos D1 mini and the D1 R1 (Linux x86_64).
# Usage: src/ci/build.sh [work directory]
# The binaries are written to <work directory>/out
set -euo pipefail

CLI_VERSION=1.1.1
CORE_VERSION=3.1.2

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="${1:-$REPO/build}"
mkdir -p "$WORK/bin" "$WORK/out"
WORK="$(cd "$WORK" && pwd)"

export ARDUINO_DIRECTORIES_DATA="$WORK/data"
export ARDUINO_DIRECTORIES_DOWNLOADS="$WORK/downloads"
export ARDUINO_DIRECTORIES_USER="$WORK/user"
export ARDUINO_BOARD_MANAGER_ADDITIONAL_URLS="https://github.com/esp8266/Arduino/releases/download/$CORE_VERSION/package_esp8266com_index.json"

fetch() { curl -fsSL --retry 3 "$1"; }

# library <GitHub repository> <tag>
library() {
	local dir="$WORK/user/libraries/${1#*/}"
	echo "Library $1 $2"
	rm -rf "$dir"
	mkdir -p "$dir"
	fetch "https://codeload.github.com/$1/tar.gz/refs/tags/$2" | tar xz --strip-components 1 -C "$dir"
}

library bblanchon/ArduinoJson v6.21.5
library tzapu/WiFiManager v2.0.17
library arduino-libraries/NTPClient 3.2.1
library DaleGia/ESPStringTemplate 1.2.0
library milesburton/Arduino-Temperature-Control-Library v4.1.0
library PaulStoffregen/OneWire v2.3.8

fetch "https://github.com/arduino/arduino-cli/releases/download/v$CLI_VERSION/arduino-cli_${CLI_VERSION}_Linux_64bit.tar.gz" \
	| tar xz -C "$WORK/bin" arduino-cli
CLI="$WORK/bin/arduino-cli"

"$CLI" core update-index
"$CLI" core install "esp8266:esp8266@$CORE_VERSION"

for board in d1_mini d1; do
	echo "Build $board"
	"$CLI" compile --fqbn "esp8266:esp8266:$board" --output-dir "$WORK/$board" "$REPO/src/Temp2IoT"
	cp "$WORK/$board/Temp2IoT.ino.bin" "$WORK/out/Temp2IoT.ino.$board.bin"
done

ls -l "$WORK/out"
