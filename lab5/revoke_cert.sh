#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

[[ $# -eq 1 ]] || fail "Usage: $0 USER"
set_user_paths "$1"
lock_ca
[[ -s "$cert" ]] || fail "No certificate for $name."

# Block certificate checks until the updated CRL is published.
rm -f "$crl"
status=0
ca -revoke "$cert" || status=$?
publish_crl
exit "$status"
