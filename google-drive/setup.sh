#!/bin/bash
# Show a Google Drive as a folder in Files on Linux, using rclone and a systemd user service.
# Run once per account. Later accounts reuse the Google app saved for the first one.
# Codes and tokens stay in ~/.config/rclone/rclone.conf, mode 600. Never commit that file.
set -euo pipefail
umask 077

RCLONE_VERSION="v1.76.1"
usage() {
  echo "Usage: setup.sh <name> <folder> <label> [expected-email]" >&2
  echo "Example: setup.sh gdrive GoogleDrive \"Google Drive\"" >&2
  exit 2
}
[ $# -ge 3 ] || usage
[ "$(uname -s)" = "Linux" ] || { echo "google-drive: Linux only" >&2; exit 1; }
NAME="$1" FOLDER="$2" LABEL="$3" WANT="${4:-}"
[[ "$NAME" =~ ^[a-z0-9-]+$ && "$FOLDER" =~ ^[A-Za-z0-9_-]+$ ]] || usage

BIN="$HOME/.local/bin/rclone"
CONF="$HOME/.config/rclone/rclone.conf"
UNIT="$HOME/.config/systemd/user/$NAME.service"
MARKS="$HOME/.config/gtk-3.0/bookmarks"

command -v fusermount3 >/dev/null 2>&1 || { echo "Missing fuse3. Run: sudo apt-get install -y fuse3" >&2; exit 1; }

# Ubuntu's own rclone package is far behind, so use the official build and check its hash.
if [ ! -x "$BIN" ]; then
  case "$(uname -m)" in
    x86_64) arch=amd64 ;;
    aarch64) arch=arm64 ;;
    *) echo "google-drive: unsupported CPU $(uname -m)" >&2; exit 1 ;;
  esac
  tmp="$(mktemp -d)"
  zip="rclone-$RCLONE_VERSION-linux-$arch.zip"
  base="https://downloads.rclone.org/$RCLONE_VERSION"
  curl -fsSL "$base/$zip" -o "$tmp/$zip"
  curl -fsSL "$base/SHA256SUMS" -o "$tmp/SHA256SUMS"
  (cd "$tmp" && grep " $zip\$" SHA256SUMS | sha256sum -c -)
  python3 -I -m zipfile -e "$tmp/$zip" "$tmp/out"
  mkdir -p "$HOME/.local/bin"
  install -m 755 "$tmp/out/rclone-$RCLONE_VERSION-linux-$arch/rclone" "$BIN"
fi

mkdir -p "$HOME/$FOLDER" "$(dirname "$CONF")" "$(dirname "$UNIT")" "$(dirname "$MARKS")"
cat > "$UNIT" <<UNIT_EOF
[Unit]
Description=$LABEL folder (rclone)
ConditionPathExists=%h/.config/rclone/rclone.conf
StartLimitIntervalSec=0

[Service]
Type=notify
ExecStart=%h/.local/bin/rclone mount $NAME: %h/$FOLDER --vfs-cache-mode full --vfs-cache-max-size 10G --dir-cache-time 1h --poll-interval 30s
Restart=on-failure
RestartSec=30

[Install]
WantedBy=default.target
UNIT_EOF
systemctl --user daemon-reload

# Add the account. Prompt for the Google app codes only when no saved account has them.
if [ ! -f "$CONF" ] || ! grep -qx "\[$NAME\]" "$CONF"; then
  id="" secret=""
  if [ ! -f "$CONF" ] || ! grep -q '^client_secret = .' "$CONF"; then
    read -rp "Paste the Client ID, then Enter: " id
    read -rsp "Paste the Client secret (it stays hidden), then Enter: " secret; echo
  fi
  CID="$id" CSECRET="$secret" python3 -I - "$CONF" "$NAME" <<'PY_EOF'
import configparser, os, sys
path, name = sys.argv[1:]
cfg = configparser.RawConfigParser()
cfg.read(path)
cid, sec = os.environ["CID"].strip(), os.environ["CSECRET"].strip()
if not cid:
    for s in cfg.sections():
        if cfg[s].get("type") == "drive" and cfg[s].get("client_id") and cfg[s].get("client_secret"):
            cid, sec = cfg[s]["client_id"], cfg[s]["client_secret"]
            break
if not cid.endswith(".apps.googleusercontent.com") or not sec:
    sys.exit("The Client ID must end in .apps.googleusercontent.com and the secret must not be empty.")
with open(path, "a") as f:
    f.write(f"\n[{name}]\ntype = drive\nclient_id = {cid}\nclient_secret = {sec}\nscope = drive\n")
PY_EOF
fi
chmod 600 "$CONF"

systemctl --user stop "$NAME.service" 2>/dev/null || true
echo "Your browser will open. Choose ${WANT:-the right account} and click Allow."
"$BIN" config reconnect "$NAME:" --auto-confirm
"$BIN" lsf "$NAME:" --max-depth 1 >/dev/null || { echo "Google sign-in did not work. Nothing was mounted." >&2; exit 1; }

if [ -n "$WANT" ]; then
  got="$(python3 -I - "$CONF" "$NAME" <<'PY_EOF'
import configparser, json, sys, urllib.request
cfg = configparser.RawConfigParser()
cfg.read(sys.argv[1])
token = json.loads(cfg[sys.argv[2]]["token"])["access_token"]
req = urllib.request.Request("https://www.googleapis.com/drive/v3/about?fields=user(emailAddress)",
                             headers={"Authorization": "Bearer " + token})
print(json.load(urllib.request.urlopen(req, timeout=20))["user"]["emailAddress"])
PY_EOF
)"
  [ "${got,,}" = "${WANT,,}" ] || { echo "You signed in as $got, not $WANT. Run this again and pick the other account." >&2; exit 1; }
fi

grep -Fq "file://$HOME/$FOLDER " "$MARKS" 2>/dev/null || printf 'file://%s/%s %s\n' "$HOME" "$FOLDER" "$LABEL" >> "$MARKS"
systemctl --user enable "$NAME.service"
systemctl --user restart "$NAME.service"
echo "Done. $LABEL is in the $FOLDER folder in Files."
