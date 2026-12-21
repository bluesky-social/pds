#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail

PDS_ENV_FILE=${PDS_ENV_FILE:-"/pds/pds.env"}
source "${PDS_ENV_FILE}"

# pdsadmin is deprecated. Point to the equivalent goat command.
cat <<DEPRECATION >&2

*****************************************************************
* WARNING: pdsadmin is deprecated and will be removed in a future
* release. Use goat, which is included in the PDS container:
*
*   docker exec pds goat pds admin create-invites
*****************************************************************

DEPRECATION

curl \
  --fail \
  --silent \
  --show-error \
  --request POST \
  --user "admin:${PDS_ADMIN_PASSWORD}" \
  --header "Content-Type: application/json" \
  --data '{"useCount": 1}' \
  "https://${PDS_HOSTNAME}/xrpc/com.atproto.server.createInviteCode" | jq --raw-output '.code'
