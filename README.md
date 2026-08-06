# mkcert-setup

A small script to bootstrap a locally-trusted Certificate Authority and a
SAN-compliant wildcard certificate for a home network / homelab domain,
using [mkcert](https://github.com/FiloSottile/mkcert).

## Why

Self-signed certs without a SAN (Subject Alternative Name) extension are
hard-rejected by modern browsers and OSes (Safari, Chrome, iOS) regardless
of manual "trust this certificate" settings. mkcert solves this properly:
it creates a real local CA and issues SAN-compliant leaf certs, so once
the CA is trusted on a device, every cert it issues just works — no
per-site exceptions, no random padlock warnings.

## What this does

1. Installs mkcert if it isn't already present (macOS via Homebrew, Linux
   via the official static binary)
2. Creates and trusts a local CA on the machine you run it on
3. Issues a wildcard cert (`*.yourdomain`) covering both the wildcard and
   the bare domain

## Requirements

- macOS (with Homebrew) or Linux
- sudo access (Linux binary install only)

## Install & run

```bash
git clone <this-repo-url> mkcert-setup
cd mkcert-setup
cp config.env.example config.env
$EDITOR config.env   # set DOMAIN to your homelab domain, e.g. lab.internal
chmod +x setup-local-ca.sh
./setup-local-ca.sh
```

## What you get

- `certs/<domain>.pem` / `certs/<domain>-key.pem` — the wildcard cert +
  key, ready to upload into your reverse proxy (Nginx Proxy Manager,
  Traefik, Caddy, etc.)
- The CA root at `$(mkcert -CAROOT)/rootCA.pem` — this is what you
  distribute and trust on *every other device* (other computers, phones)
  that needs to see your services as trusted. **Never** distribute
  `rootCA-key.pem` — that's the private key for the whole CA.

## Trusting the CA on other devices

- **Another Mac/Linux machine**: copy `rootCA.pem` over and run
  `mkcert -install` there too (or import the .pem into the system trust
  store directly).
- **iOS**: AirDrop or email `rootCA.pem` to the device, install the
  profile via Settings → General → VPN & Device Management, then
  separately enable full trust for it under Settings → General → About →
  Certificate Trust Settings. Both steps are required — installing the
  profile alone isn't enough.
- **Reverse proxy**: upload `<domain>.pem` and `<domain>-key.pem` as a
  custom certificate against your proxy hosts.

## Renewing

mkcert certs don't expire quickly by default, but if you ever need a
fresh one, just re-run `./setup-local-ca.sh` — it's idempotent and will
happily overwrite the previous cert/key pair.

## License

MIT — see [LICENSE](LICENSE).
