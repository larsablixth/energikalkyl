#!/usr/bin/env bash
# Build the controller check from the two private repositories.
#
#   bash controller/sync.sh ../norvi-energy-controller ../energy-scheduler-sim
#
# energikalkyl is public, the NORVI firmware and the simulator are not: only
# the compiled, stripped program is committed here (controller/bin/), never
# their source files. It contains the firmware's own controller, planner and
# Deye driver, run by the simulator's period runner (see README.md).
# After building: python3 -m pytest -q -k "Controller or EnergyFlows"
set -eu
FW="$(cd "${1:?firmware repo path}" && pwd)"
SIM="$(cd "${2:?simulator repo path}" && pwd)"
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/bin/controller_check-linux-x86_64"
[ "$(uname -sm)" = "Linux x86_64" ] || { echo "build on 64-bit Intel/AMD Linux (as Streamlit Cloud)" >&2; exit 1; }
for r in "$FW" "$SIM"; do
    [ -z "$(git -C "$r" status --porcelain)" ] || { echo "$r has uncommitted changes" >&2; exit 1; }
done
FW_SRC="$(make -s -C "$SIM" print-fw-sources ESP_SRC=src | xargs -n1 basename)"
SRCS=()
for f in $FW_SRC; do SRCS+=("$FW/src/$f"); done
for f in runner world controller_hal deye_sim hal_stubs reference; do SRCS+=("$SIM/wasm/$f.cpp"); done
mkdir -p "$HERE/bin"
${CXX:-g++} -std=c++14 -O2 -w -static -s -ffunction-sections -fdata-sections -Wl,--gc-sections \
    -include "$SIM/wasm/sim_overrides.h" -I"$SIM/wasm/native" -I"$SIM/wasm/stubs" -I"$SIM/wasm" \
    -I"$FW/include" -o "$OUT" "${SRCS[@]}" "$HERE/check_main.cpp"
{
    echo "firmware $(git -C "$FW" rev-parse HEAD)"
    echo "simulator $(git -C "$SIM" rev-parse HEAD)"
} > "$HERE/VERSION"
cat "$HERE/VERSION"; ls -la "$OUT"
