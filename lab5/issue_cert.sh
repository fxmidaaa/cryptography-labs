#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

[[ $# -eq 1 ]] || fail "Usage: $0 USER"
set_user_paths "$1"
lock_ca
[[ ! -s "$cert" ]] || fail "A certificate already exists for $name."

request="$pki_dir/users/$name.csr"
openssl genrsa -out "$key" 2048
openssl req -new -sha256 -config "$config" -key "$key" \
    -subj "/CN=$name" -out "$request"
ca -batch -notext -in "$request" -out "$cert"
rm "$request"
