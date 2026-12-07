#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

[[ $# -eq 0 ]] || fail "Usage: $0"
lock_ca

if [[ ! -s "$root_cert" ]]; then
    mkdir -p "$pki_dir/issued" "$pki_dir/users"
    : > "$pki_dir/index.txt"
    printf '1000\n' > "$pki_dir/serial"

    openssl genrsa -out "$pki_dir/ca.key" 4096
    openssl req -new -x509 -sha256 -days 3650 -config "$config" \
        -key "$pki_dir/ca.key" -subj "/CN=Lab 5 Root CA" -out "$root_cert.new"
    mv "$root_cert.new" "$root_cert"
fi

publish_crl
printf 'CA ready.\n'
