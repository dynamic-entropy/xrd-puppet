#!/usr/bin/env bash
# create-cluster-token.sh
#
# Create a SciToken for the xrootd test cluster using the locally kept issuer
# key pair.  Requires xrdscitokens-create-token from an XRootD build tree.
#
# Setup (once):
#   ./scripts/generate-issuer-keys.sh    # create key pair locally (private key gitignored)
#   puppet agent -t                      # scitokens.cfg on all nodes; JWKS on metaman
#   ./scripts/install-issuer-key.sh      # copy private key to metaman
#
# Usage:
#   ./scripts/create-cluster-token.sh [SCOPE...]
#
# Multiple scopes are joined into one token (space-separated), e.g.:
#   ./scripts/create-cluster-token.sh storage.modify:/ storage.create:/ storage.read:/
#
# Examples:
#   ./scripts/create-cluster-token.sh storage.read:/
#   ./scripts/create-cluster-token.sh storage.modify:/ storage.create:/ storage.read:/
#
# Environment:
#   XRDSCITOKENS_CREATE_TOKEN  path to xrdscitokens-create-token
#   ISSUER_DIR                 local issuer directory (default: puppet module path)
#   ISSUER_KEY                 private key PEM (default: ${ISSUER_DIR}/issuer_key.pem)
#   ISSUER_PUB                 public key PEM  (default: ${ISSUER_DIR}/issuer_pub.pem)
#   ISSUER_URL                 token issuer    (default: https://xrdmetaman.cern.ch/issuer)
#   KID                        key id          (default: xrd-cluster)
#   TOKEN_LIFETIME             token TTL (s)   (default: 86400)

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISSUER_DIR="${ISSUER_DIR:-${REPO_ROOT}/modules/profile/files/xrootd/cluster/scitokens-issuer}"
ISSUER_KEY="${ISSUER_KEY:-${ISSUER_DIR}/issuer_key.pem}"
ISSUER_PUB="${ISSUER_PUB:-${ISSUER_DIR}/issuer_pub.pem}"
ISSUER_URL="${ISSUER_URL:-https://xrdmetaman.cern.ch/issuer}"
KID="${KID:-xrd-cluster}"
TOKEN_LIFETIME="${TOKEN_LIFETIME:-86400}"

if [[ ! -f "${ISSUER_KEY}" ]]; then
    echo "ERROR: ${ISSUER_KEY} not found.  Run ./scripts/generate-issuer-keys.sh first." >&2
    exit 1
fi

if [[ ! -f "${ISSUER_PUB}" ]]; then
    echo "ERROR: ${ISSUER_PUB} not found.  Run ./scripts/generate-issuer-keys.sh first." >&2
    exit 1
fi

if [[ -z "${XRDSCITOKENS_CREATE_TOKEN:-}" ]]; then
    XRDSCITOKENS_CREATE_TOKEN="$(command -v xrdscitokens-create-token 2>/dev/null || true)"
    if [[ -z "${XRDSCITOKENS_CREATE_TOKEN}" && -x "${HOME}/dev/xrootd/build/bin/xrdscitokens-create-token" ]]; then
        XRDSCITOKENS_CREATE_TOKEN="${HOME}/dev/xrootd/build/bin/xrdscitokens-create-token"
    fi
fi

if [[ -z "${XRDSCITOKENS_CREATE_TOKEN}" || ! -x "${XRDSCITOKENS_CREATE_TOKEN}" ]]; then
    echo "ERROR: xrdscitokens-create-token not found.  Build XRootD with scitokens support" >&2
    echo "       or set XRDSCITOKENS_CREATE_TOKEN." >&2
    exit 1
fi

if [[ $# -eq 0 ]]; then
    SCOPE="storage.modify:/ storage.create:/ storage.read:/"
else
    SCOPE="$*"
fi

"${XRDSCITOKENS_CREATE_TOKEN}" \
    "${ISSUER_PUB}" "${ISSUER_KEY}" "${KID}" \
    "${ISSUER_URL}" "${SCOPE}" "${TOKEN_LIFETIME}"
