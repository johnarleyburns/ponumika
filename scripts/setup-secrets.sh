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
declare -A a
while [[ $# -gt 0 ]]; do
  case "$1" in
    --team-id) a[team]="$2";; --cert) a[cert]="$2";; --cert-password) a[certpw]="$2";;
    --api-key-id) a[kid]="$2";; --api-issuer) a[iss]="$2";; --api-key) a[key]="$2";;
    --app-profile) a[app]="$2";; --watch-profile) a[watch]="$2";; *) usage;;
  esac; shift 2
done
for k in team cert certpw kid iss key app watch; do [[ -n "${a[$k]:-}" ]] || { echo "missing: $k" >&2; usage; }; done
for f in cert key app watch; do [[ -f "${a[$f]}" ]] || { echo "no such file: ${a[$f]}" >&2; exit 1; }; done

set_secret() { gh secret set "$1" --repo "$REPO" --body "$2" >/dev/null && echo "set $1"; }
b64() { base64 < "$1" | tr -d '\n'; }

set_secret TEAM_ID "${a[team]}"
set_secret APPLE_CERTIFICATE_BASE64 "$(b64 "${a[cert]}")"
set_secret APPLE_CERTIFICATE_PASSWORD "${a[certpw]}"
set_secret KEYCHAIN_PASSWORD "$(openssl rand -base64 24)"
set_secret APPSTORE_API_KEY_ID "${a[kid]}"
set_secret APPSTORE_API_ISSUER_ID "${a[iss]}"
set_secret APPSTORE_API_PRIVATE_KEY "$(cat "${a[key]}")"
set_secret APP_PROVISIONING_PROFILE_BASE64 "$(b64 "${a[app]}")"
set_secret WATCH_PROVISIONING_PROFILE_BASE64 "$(b64 "${a[watch]}")"
echo "Done. Merge to main to build and upload to TestFlight."
