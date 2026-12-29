#!/usr/bin/env bash
# Sets the nine GitHub Actions secrets the TestFlight job needs, from local files.
# Run once as a repo admin, after `gh auth login`. Nothing is printed or stored
# anywhere except GitHub's encrypted secret store.
#
#   scripts/setup-secrets.sh \
#     --team-id ABCDE12345 \
#     --cert ~/Desktop/distribution.p12 --cert-password 'p12 password' \
#     --api-key-id ABC123DEF4 --api-issuer 69a6de70-0000-0000-0000-000000000000 --api-key ~/Desktop/AuthKey_ABC123DEF4.p8 \
#     --app-profile ~/Desktop/Ponumika_App_Store.mobileprovision \
#     --watch-profile ~/Desktop/Ponumika_Watch_App_Store.mobileprovision
set -euo pipefail
REPO="${REPO:-johnarleyburns/ponumika}"
usage() { sed -n '2,12p' "$0"; exit 2; }
TEAM=""; CERT=""; CERTPW=""; KID=""; ISS=""; KEY=""; APP=""; WATCH=""
while [[ $# -gt 0 ]]; do
  [[ $# -ge 2 ]] || usage
  case "$1" in
    --team-id) TEAM="$2";; --cert) CERT="$2";; --cert-password) CERTPW="$2";;
    --api-key-id) KID="$2";; --api-issuer) ISS="$2";; --api-key) KEY="$2";;
    --app-profile) APP="$2";; --watch-profile) WATCH="$2";; *) usage;;
  esac; shift 2
done
for v in TEAM CERT CERTPW KID ISS KEY APP WATCH; do [[ -n "${!v}" ]] || { echo "missing: $v" >&2; usage; }; done
for f in "$CERT" "$KEY" "$APP" "$WATCH"; do [[ -f "$f" ]] || { echo "no such file: $f" >&2; exit 1; }; done

set_secret() { gh secret set "$1" --repo "$REPO" --body "$2" >/dev/null && echo "set $1"; }
b64() { base64 < "$1" | tr -d '\n'; }

set_secret TEAM_ID "$TEAM"
set_secret APPLE_CERTIFICATE_BASE64 "$(b64 "$CERT")"
set_secret APPLE_CERTIFICATE_PASSWORD "$CERTPW"
set_secret KEYCHAIN_PASSWORD "$(openssl rand -base64 24)"
set_secret APPSTORE_API_KEY_ID "$KID"
set_secret APPSTORE_API_ISSUER_ID "$ISS"
set_secret APPSTORE_API_PRIVATE_KEY "$(cat "$KEY")"
set_secret APP_PROVISIONING_PROFILE_BASE64 "$(b64 "$APP")"
set_secret WATCH_PROVISIONING_PROFILE_BASE64 "$(b64 "$WATCH")"
echo "Done. Merge to main to build and upload to TestFlight."
