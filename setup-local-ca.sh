#!/usr/bin/env bash
#
# setup-local-ca.sh — bootstrap a local CA + SAN-compliant wildcard cert
# using mkcert (https://github.com/FiloSottile/mkcert).
#
# Copy config.env.example to config.env and set DOMAIN first.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF_FILE="${SCRIPT_DIR}/config.env"

if [[ ! -f "$CONF_FILE" ]]; then
  echo "Missing config: $CONF_FILE (copy config.env.example -> config.env and edit it)" >&2
  exit 1
fi
# shellcheck source=/dev/null
source "$CONF_FILE"

DOMAIN="${DOMAIN:?Set DOMAIN in config.env}"
OUTPUT_DIR="${OUTPUT_DIR:-./certs}"
mkdir -p "$OUTPUT_DIR"

if ! command -v mkcert >/dev/null 2>&1; then
  echo "mkcert not found — installing..."
  if [[ "$(uname)" == "Darwin" ]] && command -v brew >/dev/null 2>&1; then
    brew install mkcert nss
  elif [[ "$(uname)" == "Linux" ]]; then
    sudo apt-get update && sudo apt-get install -y libnss3-tools || true
    curl -JLO "https://dl.filippo.io/mkcert/latest?for=linux/amd64"
    chmod +x mkcert-v*-linux-amd64
    sudo mv mkcert-v*-linux-amd64 /usr/local/bin/mkcert
  else
    echo "Unsupported platform — install mkcert manually: https://github.com/FiloSottile/mkcert" >&2
    exit 1
  fi
fi

echo "== Creating and trusting the local CA on this machine =="
mkcert -install

echo "== Issuing a SAN-compliant wildcard cert for *.${DOMAIN} =="
mkcert -cert-file "${OUTPUT_DIR}/${DOMAIN}.pem" -key-file "${OUTPUT_DIR}/${DOMAIN}-key.pem" "*.${DOMAIN}" "${DOMAIN}"

CAROOT="$(mkcert -CAROOT)"
echo
echo "Done."
echo "  Cert:    ${OUTPUT_DIR}/${DOMAIN}.pem"
echo "  Key:     ${OUTPUT_DIR}/${DOMAIN}-key.pem"
echo "  Root CA: ${CAROOT}/rootCA.pem  (share this — NEVER rootCA-key.pem)"
echo
echo "Next: upload the cert+key to your reverse proxy, and trust rootCA.pem"
echo "on every other device — see README.md."
