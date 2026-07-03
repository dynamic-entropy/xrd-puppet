#!/usr/bin/env bash
# generate-issuer-keys.sh
#
# Generate a SciTokens issuer key pair locally.  The private key stays in the
# working tree (gitignored); public key and JWKS are written into the puppet
# module so they can be committed and deployed by puppet.
#
# Usage:
#   ./scripts/generate-issuer-keys.sh
#
# After generating:
#   1. Commit issuer_pub.pem and .well-known/issuer.jwks
#   2. Apply puppet on the cluster (JWKS → /var/www/issuer/ on metaman; scitokens.cfg on all nodes)
#   3. ./scripts/install-issuer-key.sh   # copy private key to metaman

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISSUER_DIR="${ISSUER_DIR:-${REPO_ROOT}/modules/profile/files/xrootd/cluster/scitokens-issuer}"
KID="${KID:-xrd-cluster}"

if [[ -z "${XRDSCITOKENS_CREATE_JWKS:-}" ]]; then
    XRDSCITOKENS_CREATE_JWKS="$(command -v xrdscitokens-create-jwks 2>/dev/null || true)"
    if [[ -z "${XRDSCITOKENS_CREATE_JWKS}" && -x "${HOME}/dev/xrootd/build/bin/xrdscitokens-create-jwks" ]]; then
        XRDSCITOKENS_CREATE_JWKS="${HOME}/dev/xrootd/build/bin/xrdscitokens-create-jwks"
    fi
fi

if [[ -z "${XRDSCITOKENS_CREATE_JWKS}" || ! -x "${XRDSCITOKENS_CREATE_JWKS}" ]]; then
    echo "ERROR: xrdscitokens-create-jwks not found.  Build XRootD with scitokens support" >&2
    echo "       or set XRDSCITOKENS_CREATE_JWKS." >&2
    exit 1
fi

mkdir -p "${ISSUER_DIR}/.well-known"

if [[ -f "${ISSUER_DIR}/issuer_key.pem" ]]; then
    echo "ERROR: ${ISSUER_DIR}/issuer_key.pem already exists; remove it first to regenerate." >&2
    exit 1
fi

if [[ -f "${ISSUER_DIR}/issuer_pub.pem" ]]; then
    echo "NOTE: replacing existing issuer_pub.pem and JWKS with a new key pair."
fi

openssl ecparam -name prime256v1 -genkey -noout -out "${ISSUER_DIR}/issuer_key.pem"
chmod 0600 "${ISSUER_DIR}/issuer_key.pem"
openssl ec -in "${ISSUER_DIR}/issuer_key.pem" -pubout -out "${ISSUER_DIR}/issuer_pub.pem"
"${XRDSCITOKENS_CREATE_JWKS}" \
    "${ISSUER_DIR}/issuer_pub.pem" \
    "${ISSUER_DIR}/.well-known/issuer.jwks" \
    "${KID}"

echo "Generated:"
echo "  ${ISSUER_DIR}/issuer_key.pem          (local only, gitignored)"
echo "  ${ISSUER_DIR}/issuer_pub.pem          (commit + puppet deploy)"
echo "  ${ISSUER_DIR}/.well-known/issuer.jwks (commit + puppet deploy)"
echo ""
echo "Next:"
echo "  git add modules/profile/files/xrootd/cluster/scitokens-issuer/issuer_pub.pem"
echo "  git add modules/profile/files/xrootd/cluster/scitokens-issuer/.well-known/issuer.jwks"
echo "  ./scripts/install-issuer-key.sh"
