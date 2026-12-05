#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Elegast707
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Runs qmllint on every QML/JS file in package/.
# CI runners don't have the Plasma/KDE QML modules, so unresolved-import and
# unqualified-access warnings are expected: those are printed but never fail
# the job. Only "critical" messages (syntax/parse errors) fail it.
set -euo pipefail

QMLLINT="${QMLLINT:-}"
if [[ -z "$QMLLINT" ]]; then
    for candidate in qmllint6 qmllint /usr/lib/qt6/bin/qmllint /usr/lib64/qt6/bin/qmllint; do
        if command -v "$candidate" >/dev/null 2>&1; then
            QMLLINT="$candidate"
            break
        fi
    done
fi
if [[ -z "$QMLLINT" ]]; then
    echo "qmllint not found; skipping QML lint."
    exit 0
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mapfile -t files < <(find package -type f \( -name '*.qml' -o -name '*.js' \) | sort)
if [[ ${#files[@]} -eq 0 ]]; then
    echo "No QML files found."
    exit 0
fi

failed=0
for f in "${files[@]}"; do
    "$QMLLINT" --json "$tmp/out.json" "$f" >/dev/null 2>&1 || true
    if [[ ! -s "$tmp/out.json" ]]; then
        echo "::error file=$f::qmllint produced no output"
        failed=1
        continue
    fi
    criticals="$(jq -r --arg f "$f" '.files[].warnings[]
        | select(.type == "critical")
        | "::error file=\($f),line=\(.line // 1),col=\(.column // 1)::\(.message)"' "$tmp/out.json")"
    warnings="$(jq '[.files[].warnings[] | select(.type != "critical")] | length' "$tmp/out.json")"
    if [[ -n "$criticals" ]]; then
        echo "$criticals"
        failed=1
    else
        echo "OK   $f ($warnings non-fatal warnings, mostly unresolved Plasma imports)"
    fi
    rm -f "$tmp/out.json"
done

exit "$failed"
