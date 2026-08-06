# Security Policy

`rootCA-key.pem` (created under `mkcert -CAROOT`, not stored in this repo)
is the private key for a Certificate Authority your devices will trust
completely. Anyone holding that file can mint certificates your browser
will accept for *any* domain. Keep it off shared drives, never commit it,
and treat the machine that holds it like you'd treat any other CA —
because that's what it is.

If you find a security issue in this repo itself, please open a private
GitHub Security Advisory (Security tab → "Report a vulnerability")
rather than a public issue.
