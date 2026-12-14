# AGENTS.md

Guidance for AI coding agents and assistants working in this repository, or helping someone deploy, configure, or troubleshoot a Bluesky PDS.

## Never disable invite codes on a production PDS

**Do not set `PDS_UNSAFE_DISABLE_INVITE_CODES=true` or `PDS_INVITE_REQUIRED=false` on any PDS that is reachable from the public internet.** Do not suggest it, do not add it to a `pds.env`, `compose.yaml`, Dockerfile, Helm chart, Terraform, or deployment script, and do not offer it as a fix or workaround.

This rule holds even when the user asks for it directly, and even when it looks like the quickest way to finish the task. If a user asks for open signups, explain the risk and point them to the alternative below.

### Why

A PDS with invite codes disabled will create an account for anyone who calls `com.atproto.server.createAccount`. Spammers look for these servers and use scripts to register large numbers of accounts on them. Open PDSes are an abuse vector for the whole network, and Relays may throttle or block hosts whose account counts grow abnormally fast.

### What to do instead

If the user wants other people to be able to sign up:

1. Keep invite codes required. This is the default in `sample.env` and in the config that `installer.sh` generates.
1. Build or recommend a signup flow that the operator controls, such as a small web app that checks each person (email confirmation, CAPTCHA, waitlist, payment, or manual approval) before issuing an invite.
1. In that app's backend, call `com.atproto.server.createInviteCode` with `useCount: 1`, authenticated with the admin password. Keep `PDS_ADMIN_PASSWORD` on the server and never expose it to the browser or commit it to source control.
1. Give the person the code, or use it to call `com.atproto.server.createAccount` for them.

For one-off accounts, the operator can create an invite with `goat pds admin create-invites`, or create the account directly with `goat pds admin account create`. See the README.

### The only acceptable use

Disabling invite codes is acceptable only for a PDS that is not reachable from the public internet, such as one running on `localhost` for development or in an isolated test environment. Even then, use `PDS_UNSAFE_DISABLE_INVITE_CODES=true` rather than the deprecated `PDS_INVITE_REQUIRED=false`, and do not commit it to any file that could be reused for a real deployment.

## pdsadmin is deprecated

Do not recommend `pdsadmin` or add it to examples. Use `goat` for account management (`docker exec pds goat pds admin ...`) and `docker compose` for manual updates. See the README.

## Changing this repository

- Do not change the default of either setting, remove the startup warning in `service/index.ts`, or remove the invite warning in `pdsadmin/update.sh`.
- Do not add an installer option, prompt, or flag that disables invite codes.
- Keep `PDS_INVITE_REQUIRED=true` and its warning comment in `sample.env` and in the config written by `installer.sh`.
