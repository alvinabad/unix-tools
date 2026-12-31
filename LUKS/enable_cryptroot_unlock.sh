#!/bin/bash

set -euo pipefail

usage() {
    cat <<EOF
Usage:
    $(basename $0) options
EOF
	exit 1
}

abort() {
    echo "ERROR: $*"
	exit 1
}

# check is running as root
[ `id -u` -eq 0 ] || abort "Must run as root"

# check Ubuntu 26.04
LSB_RELEASE=$(lsb_release -r | awk '{print $2}')

[ "${LSB_RELEASE}" = "26.04" ] || abort "Only Ubuntu 26.04 is supported"

# Install packages
echo "Installing packages..."
apt update
apt install -y dropbear dropbear-initramfs busybox

# Create authorized_keys
[ -d /etc/dropbear/initramfs ] || abort "Not found: /etc/dropbear/initramfs"
echo
echo "Cut and paste public key below and hit crtl-d when done."
echo

cat > /etc/dropbear/initramfs/authorized_keys

[ -n /etc/dropbear/initramfs/authorized_keys ] || abort "Missing /etc/dropbear/initramfs/authorized_keys"

# validate public key
ssh-keygen -l -f /etc/dropbear/initramfs/authorized_keys

# copy hooks
[ -d /usr/share/initramfs-tools/hooks ] || abort "Not found: /usr/share/initramfs-tools/hooks"

cp hooks/misc-tools /usr/share/initramfs-tools/hooks/misc-tools
chmod +x /usr/share/initramfs-tools/hooks/misc-tools

# Create a boot script to start vmtoolsd in early userspace
[ -d /etc/initramfs-tools/scripts/init-premount ] || abort "Not found: /etc/initramfs-tools/scripts/init-premount"
cp open-vm-tools /etc/initramfs-tools/scripts/init-premount/open-vm-tools
chmod +x /etc/initramfs-tools/scripts/init-premount/open-vm-tools

echo "ALL DONE."
echo "Run 'sudo update-initramfs -u' for changes to take effect"
