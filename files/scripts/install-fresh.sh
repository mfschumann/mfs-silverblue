#!/usr/bin/env bash
set -euo pipefail

# Resolve the latest release tag via the releases/latest redirect instead of
# the REST API. The unauthenticated API is rate-limited on shared CI runner
# IPs and intermittently returns an error body with no download URL.
latest_url=$(curl -fsSL -o /dev/null -w '%{url_effective}' \
    https://github.com/sinelaw/fresh/releases/latest)
tag=${latest_url##*/}

if [[ ! $tag =~ ^v[0-9] ]]; then
    echo "Could not determine latest fresh release from: $latest_url" >&2
    exit 1
fi

arch=$(uname -m)
rpm_url="https://github.com/sinelaw/fresh/releases/download/${tag}/fresh-editor-${tag#v}-1.${arch}.rpm"

curl -fsSL --retry 5 --retry-delay 2 "$rpm_url" -o /tmp/fresh.rpm
dnf install -y /tmp/fresh.rpm
rm -f /tmp/fresh.rpm
