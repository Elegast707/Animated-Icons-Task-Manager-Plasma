#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Elegast707
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Validates package/metadata.json: must be valid JSON and contain the keys
# kpackagetool6 and the release workflow rely on.
set -euo pipefail

meta="package/metadata.json"
jq empty "$meta" || { echo "::error file=$meta::metadata.json is not valid JSON"; exit 1; }

status=0
for key in .KPackageStructure .KPlugin.Id .KPlugin.Name .KPlugin.Version .KPlugin.License .KPlugin.Website .KPlugin.BugReportUrl; do
    if [[ "$(jq -r "$key // empty" "$meta")" == "" ]]; then
        echo "::error file=$meta::missing required key $key"
        status=1
    fi
done

version="$(jq -r '.KPlugin.Version // empty' "$meta")"
if [[ -n "$version" && ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "::error file=$meta::KPlugin.Version '$version' is not MAJOR.MINOR.PATCH"
    status=1
fi

if [[ ! -f package/contents/ui/main.qml ]]; then
    echo "::error::package/contents/ui/main.qml is missing"
    status=1
fi

[[ $status -eq 0 ]] && echo "metadata.json OK: $(jq -r '.KPlugin.Id + " " + .KPlugin.Version' "$meta")"
exit $status
