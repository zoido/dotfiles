#!/bin/bash

# Installs OpenSSH and lets only the user zoid log in, and only with an
# mldsa44-ed25519 or RSA (3072 bits or more) public key. Key exchange
# uses only the hybrid post-quantum mlkem768x25519-sha256 or
# sntrup761x25519-sha512 methods.

set -eo pipefail

[[ ${EUID} -eq 0 ]] || exec sudo -- "$0" "$@"

user="zoid"
conf_dir="/etc/ssh/sshd_config.d"
conf_file="${conf_dir}/10-hardening.conf"

pacman -S --needed --noconfirm openssh

# The main /etc/ssh/sshd_config file reads the files in sshd_config.d/ in name
# order. For most settings, sshd uses the first value that it finds. The file
# name starts with 10-, so its values come before the values in the Arch file
# 99-archlinux.conf.
mkdir -p "${conf_dir}"
cat > "${conf_file}" << EOF
PermitRootLogin no
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
AuthenticationMethods publickey
PubkeyAcceptedAlgorithms ssh-mldsa44-ed25519,rsa-sha2-512,rsa-sha2-256
RequiredRSASize 3072
KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512
AllowUsers ${user}
EOF
chmod 644 "${conf_file}"

# sshd -t fails if the host keys are missing, so the script creates them first.
systemctl start sshdgenkeys.service
sshd -t

systemctl enable --now sshd.service
systemctl reload sshd.service

sshd -T | grep -Ei '^(permitrootlogin|pubkeyauthentication|passwordauthentication|kbdinteractiveauthentication|authenticationmethods|pubkeyacceptedalgorithms|requiredrsasize|kexalgorithms|allowusers) '

authorized_keys="$(getent passwd "${user}" | cut -d: -f6)/.ssh/authorized_keys"
if [[ ! -s "${authorized_keys}" ]]; then
    echo "Warning: ${authorized_keys} is missing or empty. Add a public key before you log in over SSH." >&2
fi
