# PDS

Welcome to the repository for the official Bluesky PDS (Personal Data Server). This repository includes container images and documentation designed to assist technical people with hosting a Bluesky PDS.

Head over to the [ATProto Touchers Discord](https://discord.atprotocol.dev/) to chat with other folks hosting instances and get important updates about the PDS distribution!

## Table of Contents

<!-- markdown-toc -i README.md -->

<!-- toc -->

- [PDS](#pds)
  - [Table of Contents](#table-of-contents)
  - [FAQ](#faq)
    - [What is Bluesky?](#what-is-bluesky)
    - [What is AT Protocol?](#what-is-at-protocol)
    - [Where is the code?](#where-is-the-code)
    - [What is the current status of federation?](#what-is-the-current-status-of-federation)
  - [Self-hosting a PDS](#self-hosting-a-pds)
    - [Deploying a PDS onto a VPS](#deploying-a-pds-onto-a-vps)
    - [Open your cloud firewall for HTTP and HTTPS](#open-your-cloud-firewall-for-http-and-https)
    - [Configure DNS for your domain](#configure-dns-for-your-domain)
    - [Check that DNS is working as expected](#check-that-dns-is-working-as-expected)
    - [Installing on Ubuntu 22.04/24.04/26.04 and Debian 11/12/13](#installing-on-ubuntu-220424042604-and-debian-111213)
    - [Verifying that your PDS is online and accessible](#verifying-that-your-pds-is-online-and-accessible)
    - [goat CLI](#goat-cli)
    - [Creating an account](#creating-an-account)
    - [Creating an account using an invite code](#creating-an-account-using-an-invite-code)
    - [Why invite codes are required](#why-invite-codes-are-required)
    - [Using the Bluesky app with your PDS](#using-the-bluesky-app-with-your-pds)
    - [Setting up SMTP](#setting-up-smtp)
      - [Common SMTP issues](#common-smtp-issues)
    - [Logging](#logging)
    - [Monitoring and metrics](#monitoring-and-metrics)
    - [Updating your PDS](#updating-your-pds)
    - [Environment Variables](#environment-variables)
    - [Storing blobs in S3](#storing-blobs-in-s3)
      - [Presigned downloads](#presigned-downloads)
    - [Customizing the appearance](#customizing-the-appearance)
    - [Migrating your PDS](#migrating-your-pds)
    - [Fixing a Relay desync](#fixing-a-relay-desync)
  - [License](#license)

<!-- tocstop -->

## FAQ

### What is Bluesky?

Bluesky is a social media application built on AT Protocol.

Please visit the [Bluesky website](https://bsky.social/) for more information.

### What is AT Protocol?

The Authenticated Transfer Protocol, aka atproto, is a protocol for large-scale distributed social applications.

Please visit the [AT Protocol docs](https://atproto.com/guides/overview) for additional information.

### Where is the code?

* [TypeScript code](https://github.com/bluesky-social/atproto/tree/main/packages/pds)
* [Go code](https://github.com/bluesky-social/indigo)

### What is the current status of federation?

The AT Protocol network is open to federation!

✅ Federated domain handles (e.g. `@nytimes.com`)

✅ Federated feed generators (custom algorithms)

✅ Federated relays (event firehose)

✅ Federated app views (API service)

✅ Federated data (PDS hosting)

✅ Federated moderation (labeling)

## Self-hosting a PDS

Self-hosting a Bluesky PDS means running your own Personal Data Server that is capable of federating with the wider Bluesky social network.

### Deploying a PDS onto a VPS

This README provides instructions for deploying a PDS using our install script onto a Virtual Private Server. [Digital Ocean](https://digitalocean.com/) and [Vultr](https://vultr.com/) are two popular choices for VPS hosting.

Ensure that you can ssh to your server and have root access.

**Server Requirements**
* Public IPv4 address
* Public DNS name
* Public inbound internet access permitted on port 80/tcp and 443/tcp

**Server Recommendations**
|                  |              |
| ---------------- | ------------ |
| Operating System | Ubuntu 24.04 |
| Memory (RAM)     | 1 GB         |
| CPU Cores        | 1            |
| Storage          | 20 GB SSD    |
| Architectures    | amd64, arm64 |
| Number of users  | 1-20         |

**Note:** It is a good security practice to restrict inbound ssh access (port 22/tcp) to your own computer's public IP address. You can check your current public IP address using [ifconfig.me](https://ifconfig.me/).

### Open your cloud firewall for HTTP and HTTPS

One of the most common sources of misconfiguration is not opening firewall ports correctly. Please be sure to double check this step.

In your cloud provider's console, the following ports should be open to inbound access from the public internet.

* 80/tcp (Used only for TLS certification verification)
* 443/tcp (Used for all application requests)

**Note:** there is no need to set up TLS or redirect requests from port 80 to 443 because the Caddy web server, included in the Docker compose file, will handle this for you.

### Configure DNS for your domain

From your DNS provider's control panel, set up a domain with records pointing to your server.

| Name            | Type | Value         | TTL |
| --------------- | ---- | ------------- | --- |
| `example.com`   | `A`  | `12.34.56.78` | 600 |
| `*.example.com` | `A`  | `12.34.56.78` | 600 |

**Note:**
* Replace `example.com` with your domain name.
* Replace `12.34.56.78` with your server's IP address.
* Some providers may use the `@` symbol to represent the root of your domain.
* The wildcard record is required when allowing users to create new accounts on your PDS.
* The TTL can be anything but 600 (10 minutes) is reasonable

### Check that DNS is working as expected

Use a service like [DNS Checker](https://dnschecker.org/) to verify that you can resolve domain names.

Examples to check (record type `A`):
* `example.com`
* `random.example.com`
* `test123.example.com`

These should all return your server's public IP.

### Installing on Ubuntu 22.04/24.04/26.04 and Debian 11/12/13

Note that this script assumes a relatively "fresh" VPS that is not also concurrently hosting a web server or anything else on port 80/443. If you intend to run a PDS alongside an existing webserver on the same VPS, you will not want to use this install script.

On your server, download the install script using `curl`:

```bash
curl https://raw.githubusercontent.com/bluesky-social/pds/main/installer.sh > installer.sh
```

And then run the installer using `bash`. You will need `sudo` permissions to continue:

```bash
sudo bash installer.sh
```

The install script is interactive and will prompt for input during the install process. You will need to provide your public DNS address, an admin email address (which does not need to be from the same domain), and be prompted to create a PDS user account with its own email address and handle. If you plan to reuse an existing AT handle, you can skip user account creation, though if it is your first time deploying a PDS you may want to create an account using your domain like `account.your-domain.net` for testing purposes.

Upon completion of a successful installation, you'll receive output similar to the following:

```
========================================================================
PDS installation successful!
------------------------------------------------------------------------

Check service status      : sudo systemctl status pds
Watch service logs        : sudo docker logs -f pds
Backup service data       : /pds
PDS Admin command         : docker exec pds goat pds admin

Required Firewall Ports
------------------------------------------------------------------------
Service                Direction  Port   Protocol  Source
-------                ---------  ----   --------  ----------------------
HTTP TLS verification  Inbound    80     TCP       Any
HTTP Control Panel     Inbound    443    TCP       Any

Required DNS entries
------------------------------------------------------------------------
Name                         Type       Value
-------                      ---------  ---------------
your-domain.net              A          your-ip-address
*.your-domain.net            A          your-ip-address

Detected public IP of this server: your-ip-address

To see pds admin commands, run "docker exec pds goat pds admin"

========================================================================
```

And, following account creation:

```
Account created successfully!
-----------------------------
Handle   : handle.your-domain.net
DID      : did:plc:your-did
Password : your-password
-----------------------------
Save this password, it will not be displayed again.
```

### Verifying that your PDS is online and accessible

> [!TIP]
> The most common problems with getting PDS content consumed in the live network usually result from users trying to port the provided Caddy configuration to Nginx, Apache, or other reverse proxies. Getting TLS certificates, WebSockets, and virtual server names provisioned can be challenging. We are not currently providing tech support for other configurations.

After installation, your PDS should be live and accessible on the web. You can check if your server is online and healthy by making a request to `https://your-domain.net/xrpc/_health` (the healthcheck endpoint). You should see a JSON response with a version, like:

```
{"version":"0.2.2-beta.2"}
```

The PDS container image also polls this endpoint with a Docker `HEALTHCHECK` every 30 seconds, so `docker ps` will show the `pds` container as `healthy` or `unhealthy`. You can see the results of recent checks with:

```bash
docker inspect --format '{{json .State.Health}}' pds
```

You'll also need to check that WebSockets are working, for the rest of the network to pick up content from your PDS. You can test by installing a tool like `wsdump` and running a command like:

```bash
wsdump "wss://example.com/xrpc/com.atproto.sync.subscribeRepos?cursor=0"
```

Note that there will be no events output on the WebSocket until they are created in the PDS, so the above command may continue to run with no output immediately post-installation.

### goat CLI

The PDS image includes [goat](https://github.com/bluesky-social/goat), our command line tool for performing admin functions. `goat` can be used locally with a `--pds-host` parameter or within the container installed by this script.

### Creating an account

You can run the `goat` command included in this container with `docker exec pds goat`.

Use `goat pds admin account create` to create an account if you haven't already:

```bash
docker exec pds goat pds admin account create --admin-password PDS_ADMIN_PASSWORD --handle newuser.pds.net --email new-user@email.com --password new-password
```

> [!NOTE]
> You can find `PDS_ADMIN_PASSWORD` in `/pds/pds.env` following installation. You can typically skip this arg when running `goat` from the `docker` container as `PDS_ADMIN_PASSWORD` should already be set.

### Creating an account using an invite code

If needed, use `goat` to create an invite code:

```bash
docker exec pds goat pds admin --admin-password PDS_ADMIN_PASSWORD create-invites
```

When creating an account using the app, enter this invite code.

### Why invite codes are required

A PDS that does not require invite codes will create an account for anyone who calls `com.atproto.server.createAccount`. Spammers look for these servers and use scripts to register large numbers of accounts on them. This harms the network, and it harms you: Relays notice hosts whose account counts grow abnormally fast, and may throttle or block them.

To let people sign up for your PDS, keep invite codes required and issue them from your own signup flow. For example, a small web app that you run can:

1. Intermediate signups using methods like email confirmation, a CAPTCHA, a waitlist, a payment, or manual approval.
2. Call `com.atproto.server.createInviteCode` on your PDS from your server, with `useCount` set to `1`. Keep `PDS_ADMIN_PASSWORD` on the server and never send it to the browser.
3. Use the code to call `com.atproto.server.createAccount`.

This keeps you in control of who can create accounts on your PDS and how fast.

### Using the Bluesky app with your PDS

You can use the Bluesky app to connect to your PDS.

1. Get the Bluesky app
    * [Bluesky for Web](https://bsky.app/)
    * [Bluesky for iPhone](https://apps.apple.com/us/app/bluesky-social/id6444370199)
    * [Bluesky for Android](https://play.google.com/store/apps/details?id=xyz.blueskyweb.app)
1. Enter the URL of your PDS (e.g. `https://example.com/`)

_Note: because the subdomain TLS certificate is created on-demand, it may take 10-30s for your handle to be accessible. If you aren't seeing your first post/profile, wait 30s and try to make another post._

### Setting up SMTP

To be able to verify users' email addresses and send other emails, you need to set up an SMTP server.

As an alternative to running your own SMTP server, you can use an email service. [Resend](https://resend.com/) and [SendGrid](https://sendgrid.com/) are two popular choices.

Create an account and API key on an email service, ensure your server allows access on the required ports, and then you can add these configuration variables to `/pds/pds.env` on your server (example with Resend):

```
PDS_EMAIL_SMTP_URL=smtps://resend:<your api key here>@smtp.resend.com:465/
PDS_EMAIL_FROM_ADDRESS=admin@your.domain
```

If you prefer to use a standard SMTP server (a local one or from your email provider), put your account's username and password in the URL:

```
PDS_EMAIL_SMTP_URL=smtps://username:password@smtp.example.com/
```

Alternatively, if you're running a local sendmail-compatible mail service like Postfix or Exim on the same host, you can configure the PDS to use the sendmail transport by using such URL:

```
PDS_EMAIL_SMTP_URL=smtp:///?sendmail=true
```

_Note: Your PDS will need to be restarted with those variables. This varies depending on your setup. If you followed this installation guide, run `systemctl restart pds`. You might need to restart the server or recreate the container, depending on what you are using._

#### Common SMTP issues

If you find that your test messages using cURL or other sources go out correctly, but you are not receiving emails from your PDS, you may need to URL encode your username and password on `/pds/pds.env` and restart the PDS service.

If the username and/or password contain special characters, the special characters will need to be [percent encoded](https://en.wikipedia.org/wiki/Percent-encoding).  For some email services, the username will contain an extra `@` symbol that will also need to be percent encoded. For example, the URL `user&name@oci:p@ssword@smtphost:465` after percent encoding for the username and password fields would become `user%26name%40oci:p%40ssword@smtphost:465`.

If you are migrating an account, Bluesky's UI will ask you to confirm your email address. The confirmation code email is meant to come from your PDS. If you are encountering issues with SMTP and want to confirm the address before solving it, you can find the confirmation code on the `email_token` table on `accounts.sqlite`.

### Logging

By default, logs from the PDS are printed to `stdout` and end up in Docker's log. You can browse them by running:

```
[sudo] docker logs pds
```

Note: these logs are not persisted, so they will be lost after server reboot.

Alternatively, you can configure the logs to be printed to a file by setting `LOG_DESTINATION`:

```
LOG_DESTINATION=/pds/pds.log
```

You can also change the minimum level of logs to be printed (default: `info`):

```
LOG_LEVEL=debug
```

### Monitoring and metrics

The PDS can report metrics over [OpenTelemetry](https://opentelemetry.io/): host-level things like CPU, memory and disk, alongside PDS-level things like accounts created, sign-ins, OAuth grants, and XRPC request rate and latency.

The [`monitoring/`](./monitoring) directory in this repo contains a self-contained Prometheus + Grafana + node_exporter stack and a ready-made Grafana dashboard. It is entirely optional, runs separately from the main PDS stack, and is not affected by PDS updates.

```bash
curl -sL https://github.com/bluesky-social/pds/archive/refs/heads/main.tar.gz \
  | tar xz --strip-components=1 pds-main/monitoring
cd monitoring && docker compose up --detach
```

You then add some `OTEL_*` variables to `/pds/pds.env` and restart the PDS. Everything binds to `127.0.0.1`, so you can reach Grafana over an SSH tunnel rather than opening ports. See [monitoring/README.md](./monitoring/README.md) for a walkthrough.

### Updating your PDS

It is recommended that you keep your PDS up to date with new versions. This repo sets up [watchtower](https://github.com/nicholas-fedor/watchtower), which handles automatic updates. You can also update your PDS manually by pulling the latest image and recreating the container:

```bash
sudo docker compose --file /pds/compose.yaml pull
sudo docker compose --file /pds/compose.yaml up --detach
```

Occasionally the `compose.yaml` in this repo changes as well. To pick up those changes, download the latest version before running the commands above. This overwrites any local edits you have made to `/pds/compose.yaml`:

```bash
sudo curl --fail --silent --show-error --output /pds/compose.yaml \
  https://raw.githubusercontent.com/bluesky-social/pds/main/compose.yaml
```

### Environment Variables

| Environment Variable                        | Default                            |
| ------------------------------------------- | ---------------------------------- |
| `PDS_HOSTNAME`                              | None                               |
| `PDS_PORT`                                  | `3000`                             | 
| `PDS_JWT_SECRET`                            | None                               |
| `PDS_ADMIN_PASSWORD`                        | None                               |
| `PDS_PLC_ROTATION_KEY_K256_PRIVATE_KEY_HEX` | None                               |
| `PDS_DATA_DIRECTORY`                        | `/pds`                             |
| `PDS_BLOBSTORE_DISK_LOCATION`               | `/pds/blocks`                      |
| `PDS_BLOB_UPLOAD_LIMIT`                     | `314572800` (300MB)                |
| `PDS_DID_PLC_URL`                           | `https://plc.directory`            |
| `PDS_BSKY_APP_VIEW_URL`                     | `https://api.bsky.app`             |
| `PDS_BSKY_APP_VIEW_DID`                     | `did:web:api.bsky.app`             |
| `PDS_REPORT_SERVICE_URL`                    | `https://mod.bsky.app`             |
| `PDS_REPORT_SERVICE_DID`                    | `did:plc:ar7c4by46qjdydhdevvrndac` |
| `PDS_CRAWLERS`                              | `https://bsky.network`             |
| `LOG_ENABLED`                               | `true`                             |
| `PDS_EMAIL_SMTP_URL`                        | None                               |
| `PDS_EMAIL_FROM_ADDRESS`                    | None                               |
| `PDS_CONTACT_EMAIL_ADDRESS`                 | None                               |
| `PDS_RATE_LIMITS_ENABLED`                   | `true`                             |

### Storing blobs in S3

By default the PDS stores blobs (images, video, and other media) on disk under `PDS_BLOBSTORE_DISK_LOCATION`. To store them in an S3-compatible bucket instead (AWS S3, Cloudflare R2, MinIO, etc.), remove `PDS_BLOBSTORE_DISK_LOCATION` from `pds.env` and set:

| Environment Variable                   | Description                                                                 |
| -------------------------------------- | --------------------------------------------------------------------------- |
| `PDS_BLOBSTORE_S3_BUCKET`              | Bucket name.                                                                |
| `PDS_BLOBSTORE_S3_REGION`              | Bucket region. Use `auto` for Cloudflare R2.                                |
| `PDS_BLOBSTORE_S3_ENDPOINT`            | Endpoint URL for non-AWS providers, e.g. `https://<account-id>.r2.cloudflarestorage.com`. |
| `PDS_BLOBSTORE_S3_FORCE_PATH_STYLE`    | `true` if your provider requires path-style URLs (common for MinIO).        |
| `PDS_BLOBSTORE_S3_ACCESS_KEY_ID`       | Access key ID.                                                              |
| `PDS_BLOBSTORE_S3_SECRET_ACCESS_KEY`   | Secret access key.                                                          |
| `PDS_BLOBSTORE_S3_PRESIGNED_DOWNLOADS` | Redirect blob downloads to the bucket (see below). Defaults to `false`.     |

Switching blob storage does not move existing blobs. Copy them over before switching a PDS that already has accounts.

#### Presigned downloads

With S3 storage, the PDS normally streams every blob download through itself. If you set `PDS_BLOBSTORE_S3_PRESIGNED_DOWNLOADS=true`, it instead answers `com.atproto.sync.getBlob` with a redirect to a short-lived presigned URL, so clients download straight from the bucket and the PDS uses less bandwidth. Only enable it when all of the following are true:

- **The bucket is not publicly readable.** Blobs should only be served through presigned URLs, which the PDS issues after checking that the account and blob are still available.
- **Clients can reach the bucket's endpoint.** Leave it disabled for a MinIO container on a private network or a VPC-only endpoint. The Bluesky AppView only follows redirects to public `https:` URLs.
- **The bucket's CORS rules allow any origin, `GET`, and any request header.** After the redirect, browsers send `Origin: null` rather than the web app's origin, so listing specific app origins breaks web clients. Browsers also resend the app's request headers (all but `Authorization`), so those must be allowed too.

For example, as an S3 CORS configuration:

```json
[
  {
    "AllowedOrigins": ["*"],
    "AllowedMethods": ["GET"],
    "AllowedHeaders": ["*"]
  }
]
```

### Customizing the appearance

Your PDS serves the sign-in, sign-up, authorization, and account-management screens. You can brand them with your service's name, logo, colors, and background by adding any of these to `pds.env`. **All are optional.** Unset colors fall back to the stock palette in the table below (a `#8338ec` primary), the service name defaults to `<hostname> PDS`, and the logo, footer links, and background simply don't appear.

**Name, logo & footer links**

| Environment Variable       | Description                                                 |
| -------------------------- | ----------------------------------------------------------- |
| `PDS_SERVICE_NAME`         | Name shown on the auth screens (defaults to `<hostname> PDS`). |
| `PDS_LOGO_URL`             | URL of a logo image shown above the sign-in card.           |
| `PDS_HOME_URL`             | "Home" footer link.                                         |
| `PDS_PRIVACY_POLICY_URL`   | "Privacy Policy" footer link.                               |
| `PDS_TERMS_OF_SERVICE_URL` | "Terms of Service" footer link.                             |
| `PDS_SUPPORT_URL`          | "Support" footer link.                                      |

**Colors.** Each accepts any CSS color, e.g. `#1083fe` or `rgb(16 131 254)`.

| Environment Variable | Description                                 | Default   |
| -------------------- | ------------------------------------------- | --------- |
| `PDS_PRIMARY_COLOR`  | Accent for buttons and focus rings.         | `#8338ec` |
| `PDS_ERROR_COLOR`    | Error states.                               | `#dc2626` |
| `PDS_WARNING_COLOR`  | Warnings.                                   | `#ffab0f` |
| `PDS_INFO_COLOR`     | Informational notices.                      | `#007aff` |
| `PDS_SUCCESS_COLOR`  | Success states.                             | `#17cc88` |

**Background images**

| Environment Variable       | Description                                               |
| -------------------------- | -------------------------------------------------------- |
| `PDS_BACKGROUND_LIGHT_URL` | Image URL painted behind the auth card in **light** mode. |
| `PDS_BACKGROUND_DARK_URL`  | Image URL painted behind the auth card in **dark** mode.  |

The image fills the area behind the card (`cover`, centered) and is chosen by the visitor's light/dark preference. The card keeps its own opaque surface, so text stays legible over any image.

**Tips:** Any common web image format works (WebP, AVIF, JPEG, PNG, SVG). Host it at a public **HTTPS** URL; like `PDS_LOGO_URL`, the auth pages only load images over `https:`. It loads on every sign-in and is scaled to fill the screen. Use a well-compressed image around 2000px wide and comfortably under 1 MB (a few hundred KB is ideal). Keep important detail away from the edges, since the image is cropped to fill.

**Example**

```bash
# Appearance
PDS_SERVICE_NAME="Alice's PDS"
PDS_LOGO_URL="https://example.com/logo.png"
PDS_PRIMARY_COLOR="#1083fe"
PDS_BACKGROUND_LIGHT_URL="https://example.com/bg-light.jpg"
PDS_BACKGROUND_DARK_URL="https://example.com/bg-dark.jpg"
```

### Migrating your PDS

Once you've deployed a PDS, it will automatically begin broadcasting events to Relay servers.

This means that if you wipe and reinstall your PDS on the same hostname, or move it to a new hostname without performing the appropriate cutover steps, the PDS and Relay can go out of sync.

To avoid this, you should always [migrate accounts individually](https://atproto.com/guides/account-migration) from one PDS to another when updating your PDS host configuration.

### Fixing a Relay desync

If you become desynced from the Relay due to migration issues — i.e., new records created on your PDS aren't being picked up by other applications — you can fix it with these steps:

1. Look up the last known sequence number for your PDS host. You can use `goat` to retrieve the last observed cursor from the `bsky.network` relay:

```bash
docker exec pds sh -c 'goat relay host status "$PDS_HOSTNAME" --json'
```

```
{"hostname":"justdothings.net","seq":12,"status":"active"}
```

2. Stop the `pds` service:

```bash
systemctl stop pds
```

3. Set the cursor sequence on your PDS to the value of `seq` from step 1, incremented by 1:

```bash
sqlite3 /pds/sequencer.sqlite "UPDATE sqlite_sequence SET seq = {new_sequence_number} WHERE name = 'repo_seq';"
```

4. Restart your `pds` service:

```bash
systemctl start pds
```

New records should now be indexed as normal.

## License

This project is dual-licensed under MIT and Apache 2.0 terms:

- MIT license ([LICENSE-MIT.txt](https://github.com/bluesky-social/pds/blob/main/LICENSE-MIT.txt) or http://opensource.org/licenses/MIT)
- Apache License, Version 2.0, ([LICENSE-APACHE.txt](https://github.com/bluesky-social/pds/blob/main/LICENSE-APACHE.txt) or http://www.apache.org/licenses/LICENSE-2.0)

Downstream projects and end users may choose either license individually, or both together, at their discretion. The motivation for this dual-licensing is the additional software patent assurance provided by Apache 2.0.
