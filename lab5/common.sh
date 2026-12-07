#!/usr/bin/env bash
# Shared settings and helpers for the Lab 5 scripts.
umask 077

lab_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pki_dir="$lab_dir/pki"
config="$lab_dir/openssl.cnf"
root_cert="$pki_dir/ca.crt"
crl="$pki_dir/ca.crl"

fail() {
    printf '%s\n' "$1" >&2
    exit 1
}

set_user_paths() {
    [[ -s "$root_cert" ]] || fail "Run init_ca.sh first."
    name="$1"
    case "$name" in
        ''|*[!a-zA-Z0-9_-]*) fail "Use letters, digits, underscores or hyphens in USER." ;;
    esac
    cert="$pki_dir/users/$name.crt"
    key="$pki_dir/users/$name.key"
}

ca() (
    cd "$pki_dir" || exit
    openssl ca -config "$config" "$@"
)

lock_ca() {
    mkdir -p "$pki_dir"
    mkdir "$pki_dir/.lock" || fail "Another CA command is running."
    trap 'rmdir "$pki_dir/.lock"' EXIT
}

publish_crl() {
    ca -gencrl -out "$crl.new"
    mv -f "$crl.new" "$crl"
}

verify_certificate() {
    openssl verify -trusted "$root_cert" -CRLfile "$crl" -crl_check "$1"
}
