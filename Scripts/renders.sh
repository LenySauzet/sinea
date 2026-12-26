#!/bin/zsh
set -euo pipefail

root=${0:A:h:h}
cd "$root"

mode=${1:-compare}
filter=${2:-Rehearsal}
renders=build/renders
reference=$renders/reference
latest=$renders/latest
diffs=$renders/diffs

scratch=()
[[ -n "${SINEA_SCRATCH_PATH:-}" ]] && scratch=(--scratch-path "$SINEA_SCRATCH_PATH")

case $mode in
    record | compare) ;;
    *)
        echo "usage: Scripts/renders.sh [record|compare] [test filter]" >&2
        exit 2
        ;;
esac

rm -rf "$latest"
mkdir -p "$latest" "$reference"
SINEA_FRAMES=$latest swift test "${scratch[@]}" --no-parallel --filter "$filter"

if [[ $mode == record ]]; then
    cp "$latest"/*.png "$reference"/
    echo "recorded $(ls "$latest" | wc -l | tr -d ' ') renders as the reference"
    exit 0
fi

tool=$renders/compare-renders
if [[ ! -x $tool || Scripts/compare-renders.swift -nt $tool ]]; then
    swiftc -O -o "$tool" Scripts/compare-renders.swift
fi
"$tool" "$reference" "$latest" "$diffs"
