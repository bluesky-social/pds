#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail

PDS_DATADIR="/pds"
COMPOSE_FILE="${PDS_DATADIR}/compose.yaml"
COMPOSE_URL="https://raw.githubusercontent.com/bluesky-social/pds/main/compose.yaml"

# TODO: allow the user to specify a version to update to.
TARGET_VERSION="${1:-}"

COMPOSE_TEMP_FILE="${COMPOSE_FILE}.tmp"

echo "* Downloading PDS compose file"
curl \
  --silent \
  --show-error \
  --fail \
  --output "${COMPOSE_TEMP_FILE}" \
  "${COMPOSE_URL}"

sed --in-place "s|/pds|${PDS_DATADIR}|g" "${COMPOSE_TEMP_FILE}"

if ! cmp --quiet "${COMPOSE_FILE}" "${COMPOSE_TEMP_FILE}"; then
  echo "* Updating PDS compose file"
  mv "${COMPOSE_TEMP_FILE}" "${COMPOSE_FILE}"
else
  rm --force "${COMPOSE_TEMP_FILE}"
fi

echo "* Pulling latest PDS image"
docker compose --project-directory "${PDS_DATADIR}" pull

echo "* Restarting PDS"
systemctl restart pds

PDS_ENV_FILE="${PDS_DATADIR}/pds.env"
if grep --quiet --extended-regexp '^\s*(PDS_INVITE_REQUIRED=(false|0)|PDS_UNSAFE_DISABLE_INVITE_CODES=(true|1))\s*$' "${PDS_ENV_FILE}" 2>/dev/null; then
  cat <<WARNING >&2

*****************************************************************
* WARNING: invite codes are disabled in ${PDS_ENV_FILE}
*
* Anyone on the internet can create accounts on this PDS with an
* automated script. This is only safe for local development and
* testing. To allow public signups, keep invite codes required
* and issue them from your own signup flow. See:
* https://github.com/bluesky-social/pds#why-invite-codes-should-stay-enabled
*****************************************************************

WARNING
fi

cat <<MESSAGE
PDS has been updated
---------------------
Check systemd logs: journalctl --unit pds
Check container logs: docker logs pds

MESSAGE

# pdsadmin is deprecated. Point to the equivalent docker commands.
cat <<DEPRECATION >&2
*****************************************************************
* WARNING: pdsadmin is deprecated and will be removed in a future
* release. Your PDS updates automatically via watchtower. To
* update manually, run:
*
*   docker compose --file ${COMPOSE_FILE} pull
*   docker compose --file ${COMPOSE_FILE} up --detach
*
* For account management, use goat, which is included in the PDS
* container: docker exec pds goat pds admin --help
*****************************************************************

DEPRECATION
