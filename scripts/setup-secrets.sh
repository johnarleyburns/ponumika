#!/usr/bin/env bash
# Sets the GitHub Actions secrets the TestFlight job needs, from local files.
# Run as a repo admin, after `gh auth login`. Everything is checked first; secret
# values are never printed and go only to GitHub's encrypted secret store.
#
#   scripts/setup-secrets.sh --check            # check the files, set nothing
#   scripts/setup-secrets.sh \
#     --p12 ~/Downloads/distribution.p12 \      # or: --key private.key
#     --api-key ~/Downloads/AuthKey_ABC123DEF4.p8 \
#     --api-issuer 00000000-0000-0000-0000-000000000000
#
#   --dir DIR   where the four Ponumika_*.mobileprovision are (default ~/Downloads);
#               the certificate they were made with is read from them
#   --p12 FILE  certificate with private key; password from $P12_PASSWORD or a prompt
#   --key FILE  the certificate's unencrypted private key (PEM); a .p12 is built from it
# Parts may be left out and set by a later run.
set -euo pipefail
REPO="${REPO:-johnarleyburns/ponumika}"
usage() { sed -n '2,16p' "$0" >&2; exit 2; }
die() { echo "error: $*" >&2; exit 1; }

DIR="$HOME/Downloads"; P12=""; KEY=""; API_KEY=""; ISSUER=""; CHECK=""
while [[ $# -gt 0 ]]; do
  case "$1" in --check) CHECK=1; shift; continue;; esac
  [[ $# -ge 2 ]] || usage
  case "$1" in
    --dir) DIR="$2";; --p12) P12="$2";; --key) KEY="$2";;
    --api-key) API_KEY="$2";; --api-issuer) ISSUER="$2";; *) usage;;
  esac; shift 2
done
[[ -z "$P12" || -z "$KEY" ]] || die "give --p12 or --key, not both"
[[ -n "$API_KEY" && -n "$ISSUER" || -z "$API_KEY$ISSUER" ]] || die "--api-key and --api-issuer go together"

APP="$DIR/Ponumika_App_Store.mobileprovision"
WATCH="$DIR/Ponumika_Watch_App_Store.mobileprovision"
WIDGETS="$DIR/Ponumika_Widgets_App_Store.mobileprovision"
WATCH_WIDGETS="$DIR/Ponumika_Watch_Widgets_App_Store.mobileprovision"
for f in "$APP" "$WATCH" "$WIDGETS" "$WATCH_WIDGETS" ${P12:+"$P12"} ${KEY:+"$KEY"} ${API_KEY:+"$API_KEY"}; do
  [[ -f "$f" ]] || die "no such file: $f"
done

umask 077
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
CER="$TMP/cert.der"

# Each must be a current App Store profile for its bundle, all with one shared certificate.
TEAM="$(python3 -I - "$CER" \
    "$APP" "Ponumika App Store" guru.parso.ponumika \
    "$WATCH" "Ponumika Watch App Store" guru.parso.ponumika.watchkitapp \
    "$WIDGETS" "Ponumika Widgets App Store" guru.parso.ponumika.widgets \
    "$WATCH_WIDGETS" "Ponumika Watch Widgets App Store" guru.parso.ponumika.watchkitapp.widgets <<'PY'
import datetime, plistlib, sys
args, teams, bad, certs = sys.argv[2:], set(), [], []
now = datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)
for path, name, bundle in zip(args[0::3], args[1::3], args[2::3]):
    raw = open(path, "rb").read()
    p = plistlib.loads(raw[raw.index(b"<?xml"):raw.index(b"</plist>") + 8])
    team = p["TeamIdentifier"][0]
    teams.add(team)
    if p["Name"] != name: bad.append(f"{path}: named {p['Name']!r}, expected {name!r}")
    if p["Entitlements"]["application-identifier"] != f"{team}.{bundle}": bad.append(f"{path}: not for {bundle}")
    if "ProvisionedDevices" in p or p["Entitlements"].get("get-task-allow"): bad.append(f"{path}: not an App Store profile")
    if p["ExpirationDate"] <= now: bad.append(f"{path}: expired")
    certs.append(set(p["DeveloperCertificates"]))
if len(teams) != 1: bad.append(f"profiles are from different teams: {sorted(teams)}")
shared = set.intersection(*certs)
if len(shared) != 1: bad.append(f"the profiles share {len(shared)} certificates, expected exactly 1")
if bad: sys.exit("\n".join("error: " + b for b in bad))
open(sys.argv[1], "wb").write(shared.pop())
print(teams.pop())
PY
)"
CERT_NAME="the profiles' certificate ($(openssl x509 -inform DER -in "$CER" -noout -enddate | sed 's/notAfter=/expires /'))"
echo "ok: four profiles for team $TEAM share one certificate"

pubkey() { openssl x509 -inform DER -in "$CER" -noout -pubkey; }
# Apple's `security import` reads only the older PKCS#12 ciphers, which OpenSSL 3
# hides behind -legacy; LibreSSL (macOS) has no such flag and needs none.
LEGACY=(); if openssl version | grep -q '^OpenSSL [3-9]'; then LEGACY=(-legacy); fi
if [[ -n "$KEY" ]]; then
  [[ "$(openssl pkey -in "$KEY" -passin pass: -pubout 2>/dev/null)" == "$(pubkey)" ]] \
    || die "$KEY is not the private key of $CERT_NAME"
  P12_PASSWORD="$(openssl rand -hex 24)"; export P12_PASSWORD
  openssl x509 -inform DER -in "$CER" -out "$TMP/cert.pem"
  P12="$TMP/distribution.p12"
  openssl pkcs12 -export ${LEGACY[@]+"${LEGACY[@]}"} -inkey "$KEY" -in "$TMP/cert.pem" \
    -name "Apple Distribution" -macalg sha1 -passout env:P12_PASSWORD -out "$P12"
elif [[ -n "$P12" && -z "${P12_PASSWORD:-}" ]]; then
  read -rsp "Password of $P12: " P12_PASSWORD; echo; export P12_PASSWORD
fi
if [[ -n "$P12" ]]; then
  export P12_PASSWORD
  got="$(openssl pkcs12 ${LEGACY[@]+"${LEGACY[@]}"} -in "$P12" -passin env:P12_PASSWORD -nocerts -nodes 2>/dev/null \
    | openssl pkey -pubout 2>/dev/null || true)"
  [[ -n "$got" ]] || die "cannot read a private key from $P12 (wrong password, or exported without the key)"
  [[ "$got" == "$(pubkey)" ]] || die "$P12 is not for $CERT_NAME"
  echo "ok: private key matches $CERT_NAME"
fi

if [[ -n "$API_KEY" ]]; then
  KID="$(basename "$API_KEY" .p8)"; KID="${KID#AuthKey_}"
  [[ "$KID" =~ ^[A-Z0-9]{10}$ ]] || die "expected a file named AuthKey_<KEY ID>.p8, got $API_KEY"
  [[ "$ISSUER" =~ ^[0-9a-fA-F-]{36}$ ]] || die "--api-issuer must be a UUID"
  openssl pkey -in "$API_KEY" -noout 2>/dev/null || die "$API_KEY is not a private key"
  echo "ok: App Store Connect key $KID"
fi
[[ -z "$CHECK" ]] || exit 0

# Values go through stdin so they never appear in the process list.
set_secret() { gh secret set "$1" --repo "$REPO" >/dev/null; echo "set $1"; }
b64() { base64 < "$1" | tr -d '\n'; }

printf '%s' "$TEAM" | set_secret TEAM_ID
openssl rand -hex 24 | tr -d '\n' | set_secret KEYCHAIN_PASSWORD
b64 "$APP" | set_secret APP_PROVISIONING_PROFILE_BASE64
b64 "$WATCH" | set_secret WATCH_PROVISIONING_PROFILE_BASE64
b64 "$WIDGETS" | set_secret WIDGETS_PROVISIONING_PROFILE_BASE64
b64 "$WATCH_WIDGETS" | set_secret WATCH_WIDGETS_PROVISIONING_PROFILE_BASE64
if [[ -n "$P12" ]]; then
  b64 "$P12" | set_secret APPLE_CERTIFICATE_BASE64
  printf '%s' "$P12_PASSWORD" | set_secret APPLE_CERTIFICATE_PASSWORD
fi
if [[ -n "$API_KEY" ]]; then
  printf '%s' "$KID" | set_secret APPSTORE_API_KEY_ID
  printf '%s' "$ISSUER" | set_secret APPSTORE_API_ISSUER_ID
  set_secret APPSTORE_API_PRIVATE_KEY < "$API_KEY"
fi

have="$(gh secret list --repo "$REPO" | cut -f1)"
missing=""
for n in APPLE_CERTIFICATE_BASE64 APPLE_CERTIFICATE_PASSWORD APPSTORE_API_KEY_ID APPSTORE_API_ISSUER_ID APPSTORE_API_PRIVATE_KEY; do
  grep -qx "$n" <<<"$have" || missing+=" $n"
done
if [[ -n "$missing" ]]; then
  echo "Still missing:$missing"
else
  echo "All set. The next merge to main uploads to TestFlight."
fi
