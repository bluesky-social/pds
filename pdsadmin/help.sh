#!/usr/bin/env bash
set -o errexit
set -o nounset
set -o pipefail

# This script is used to display help information for the pdsadmin command.
cat <<HELP
pdsadmin help
--
WARNING: pdsadmin is deprecated and will be removed in a future release.
Use goat, which is included in the PDS container, for account management,
and docker compose to update manually. Equivalents are shown below.

update
  Update to the latest PDS version.
    e.g. pdsadmin update
    instead: docker compose --file /pds/compose.yaml pull
             docker compose --file /pds/compose.yaml up --detach

account
  list
    List accounts
    e.g. pdsadmin account list
    instead: docker exec pds goat pds admin account list
  create <EMAIL> <HANDLE>
    Create a new account
    e.g. pdsadmin account create alice@example.com alice.example.com
    instead: docker exec pds goat pds admin account create --email alice@example.com --handle alice.example.com --password <PASSWORD>
  delete <DID>
    Delete an account specified by DID.
    e.g. pdsadmin account delete did:plc:xyz123abc456
    instead: docker exec pds goat pds admin account delete did:plc:xyz123abc456
  takedown <DID>
    Takedown an account specified by DID.
    e.g. pdsadmin account takedown did:plc:xyz123abc456
    instead: docker exec pds goat pds admin account takedown did:plc:xyz123abc456
  untakedown <DID>
    Remove a takedown from an account specified by DID.
    e.g. pdsadmin account untakedown did:plc:xyz123abc456
    instead: docker exec pds goat pds admin account takedown --reverse did:plc:xyz123abc456
  reset-password <DID>
    Reset a password for an account specified by DID.
    e.g. pdsadmin account reset-password did:plc:xyz123abc456
    instead: docker exec pds goat pds admin account reset-password did:plc:xyz123abc456

request-crawl [<RELAY HOST>]
    Request a crawl from a relay host.
    e.g. pdsadmin request-crawl bsky.network
    instead: docker exec pds goat relay host request-crawl <PDS HOSTNAME>

create-invite-code
  Create a new invite code.
    e.g. pdsadmin create-invite-code
    instead: docker exec pds goat pds admin create-invites

help
    Display this help information.
    instead: docker exec pds goat pds admin --help

HELP
