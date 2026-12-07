#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

[[ $# -eq 2 ]] || fail "Usage: $0 USER FILE"
set_user_paths "$1"
[[ -s "$cert" ]] || fail "No certificate for $name."

file="$2"
[[ -f "$file" ]] || fail "File not found: $file"
signature="$file.$name.sig"

verify_certificate "$cert"
openssl dgst -sha256 -verify <(openssl x509 -in "$cert" -pubkey -noout) \
    -signature "$signature" < "$file"
