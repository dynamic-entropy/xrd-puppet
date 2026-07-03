#!/usr/bin/env bash
# install-issuer-key.sh
#
# Copy the locally generated issuer private key to xrdmetaman.
#
# Usage:
#   ./scripts/install-issuer-key.sh
#
# Environment:
#   METAMAN    target host (default: xrdmetaman.cern.ch)
#   SSH_USER   ssh user     (default: root)
#   SSH_PROXY  jump host    (optional)

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ISSUER_DIR="${ISSUER_DIR:-${REPO_ROOT}/modules/profile/files/xrootd/cluster/scitokens-issuer}"
ISSUER_KEY="${ISSUER_KEY:-${ISSUER_DIR}/issuer_key.pem}"
REMOTE_DIR="${REMOTE_DIR:-/etc/xrootd/scitokens-issuer}"

METAMAN="${METAMAN:-xrdmetaman.cern.ch}"
SSH_USER="${SSH_USER:-root}"
SSH_PROXY="${SSH_PROXY:-}"

SSH_OPTS=(-o BatchMode=yes -o StrictHostKeyChecking=no)
SCP_OPTS=(-q -o BatchMode=yes -o StrictHostKeyChecking=no)
if [[ -n "${SSH_PROXY}" ]]; then
    SSH_OPTS+=(-J "${SSH_PROXY}")
    SCP_OPTS+=(-J "${SSH_PROXY}")
fi

if [[ ! -f "${ISSUER_KEY}" ]]; then
    echo "ERROR: ${ISSUER_KEY} not found.  Run ./scripts/generate-issuer-keys.sh first." >&2
    exit 1
fi

echo "==> Copying private key to ${SSH_USER}@${METAMAN}:${REMOTE_DIR}/issuer_key.pem"
scp "${SCP_OPTS[@]}" "${ISSUER_KEY}" "${SSH_USER}@${METAMAN}:${REMOTE_DIR}/issuer_key.pem"

ssh "${SSH_OPTS[@]}" "${SSH_USER}@${METAMAN}" "
    chown root:xrootd '${REMOTE_DIR}/issuer_key.pem'
    chmod 0640 '${REMOTE_DIR}/issuer_key.pem'
"

echo "Done."
