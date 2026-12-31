#!/usr/bin/env bash
# Build an unattended Ubuntu 26.04 server ISO without disk encryption.
# Usage: ./build-iso-noluks.sh [source.iso] [output.iso]
# The output ISO contains your login password hash: keep it private.
set -euo pipefail
umask 077
cd "$(dirname "$(readlink -f "$0")")"

ISO=${1:-ubuntu-26.04.1-live-server-amd64.iso}
OUT=${2:-ubuntu-26-auto-noluks.iso}
URL=https://releases.ubuntu.com/26.04

for c in xorriso openssl python3 curl; do
  command -v "$c" >/dev/null || { echo "Missing $c (sudo apt install $c)" >&2; exit 1; }
done
[[ "$(readlink -f "$ISO")" != "$(readlink -f "$OUT")" ]] || { echo "Source and output are the same file" >&2; exit 1; }

if [[ ! -f $ISO ]]; then
  [[ $# -eq 0 ]] || { echo "No such file: $ISO" >&2; exit 1; }
  curl -fL -C - -o "$ISO.part" "$URL/$ISO"
  sum=$(curl -fsSL "$URL/SHA256SUMS" | awk -v f="*$ISO" '$2 == f {print $1}')
  [[ -n $sum ]] || { echo "No published checksum for $ISO" >&2; exit 1; }
  echo "$sum  $ISO.part" | sha256sum -c -
  mv "$ISO.part" "$ISO"
fi

ask() {  # ask VAR "label": prompt twice, without echo
  local a b
  read -rsp "$2: " a; echo
  read -rsp "$2 (again): " b; echo
  [[ -n $a && $a == "$b" ]] || { echo "Empty or mismatched" >&2; exit 1; }
  printf -v "$1" %s "$a"
}
ask login "Login/sudo password"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

hash=$(printf '%s\n' "$login" | openssl passwd -6 -stdin)
# JSON strings are valid YAML, so any special characters are quoted safely.
HASH=$hash python3 -c '
import json, os, sys
t = sys.stdin.read()
for k, v in (("@PASSWORD_HASH@", "HASH"),):
    assert t.count(k) == 1, k + " must appear exactly once"
    t = t.replace(k, json.dumps(os.environ[v]))
sys.stdout.write(t)' < autoinstall-noluks.yaml.in > "$work/autoinstall.yaml"

xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$work/grub.cfg"
chmod u+w "$work/grub.cfg"
sed -i '/vmlinuz/s| ---| autoinstall ---|' "$work/grub.cfg"
grep -q 'vmlinuz.* autoinstall ---' "$work/grub.cfg" || { echo "Could not patch grub.cfg" >&2; exit 1; }

rm -f "$OUT"
xorriso -indev "$ISO" -outdev "$OUT" \
  -map "$work/autoinstall.yaml" /autoinstall.yaml \
  -map "$work/grub.cfg" /boot/grub/grub.cfg \
  -boot_image any replay
echo "Built $OUT. Booting it ERASES the VM's largest disk without asking."
