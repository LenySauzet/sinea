#!/bin/zsh
set -euo pipefail

name="Sinea Local Signing"
keychain="$HOME/Library/Keychains/sinea-signing.keychain-db"
password="sinea-local"

if [[ ! -f "$keychain" ]]; then
    workspace=$(mktemp -d)
    trap 'rm -rf "$workspace"' EXIT
    cat > "$workspace/certificate.cnf" <<CONFIG
[req]
distinguished_name = subject
x509_extensions = extensions
prompt = no
[subject]
CN = $name
[extensions]
basicConstraints = critical,CA:false
keyUsage = critical,digitalSignature
extendedKeyUsage = critical,codeSigning
CONFIG
    openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -config "$workspace/certificate.cnf" \
        -keyout "$workspace/key.pem" -out "$workspace/certificate.pem" 2>/dev/null
    openssl pkcs12 -export -legacy -inkey "$workspace/key.pem" -in "$workspace/certificate.pem" \
        -out "$workspace/identity.p12" -passout pass:$password
    security create-keychain -p $password "$keychain"
    security set-keychain-settings "$keychain"
    security unlock-keychain -p $password "$keychain"
    security import "$workspace/identity.p12" -k "$keychain" -P $password -T /usr/bin/codesign >/dev/null
    security set-key-partition-list -S apple-tool:,apple: -s -k $password "$keychain" >/dev/null
fi

security unlock-keychain -p $password "$keychain"
echo "$keychain"
