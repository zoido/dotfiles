#!/bin/bash

# Lets the user who is logged in configure the NuPhy Air60 V2 keyboard with VIA
# in Chromium.
#
# VIA works only when the keyboard is connected with a USB cable. It does not
# work through the 2.4 GHz dongle or Bluetooth.

set -eo pipefail

[[ ${EUID} -eq 0 ]] || exec sudo -- "$0" "$@"

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
rules_file="/etc/udev/rules.d/70-nuphy-via.rules"
vendor_id="19f5"
product_id="3255"
definition="${script_dir}/nuphy-via/nuphy-air60-v2-via.json"

# VIA talks to the keyboard through WebHID, which needs write access to the
# hidraw device. The uaccess tag gives this access to the user who is logged in.
install -Dm644 /dev/stdin "${rules_file}" <<EOF
KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="${vendor_id}", ATTRS{idProduct}=="${product_id}", TAG+="uaccess"
EOF

udevadm control --reload-rules
udevadm trigger --subsystem-match=hidraw --action=change

