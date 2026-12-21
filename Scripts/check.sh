#!/bin/zsh
set -euo pipefail

root=${0:A:h:h}
cd "$root"

scratch=()
[[ -n "${SINEA_SCRATCH_PATH:-}" ]] && scratch=(--scratch-path "$SINEA_SCRATCH_PATH")

echo "==> swift format lint"
swift format lint --strict -r -p Package.swift Sources Tests

echo "==> no comments"
if grep -rnE '(^|[^:"])//|/\*' Sources Tests Scripts/*.swift; then
    echo "error: comments are not allowed" >&2
    exit 1
fi

echo "==> swift build"
log=$(mktemp)
trap 'rm -f "$log"' EXIT
swift build "${scratch[@]}" --build-tests 2>&1 | tee "$log"
if grep -E ' warning: ' "$log"; then
    echo "error: the build has warnings" >&2
    exit 1
fi

echo "==> swift test"
swift test "${scratch[@]}" --skip-build

echo "==> ruff"
cd Training
uv run --locked --only-group dev ruff check .
uv run --locked --only-group dev ruff format --check .
