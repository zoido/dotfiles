#!/bin/bash

# Installs fprintd and configures fingerprint authentication for polkit and sudo.
#
# Login in ly stays password-only so the oo7 keyring unlocks at login. In sudo,
# remote SSH sessions skip the fingerprint prompt and ask for a password.

set -eo pipefail

[[ ${EUID} -eq 0 ]] || exec sudo -- "$0" "$@"

polkit_pam="/etc/pam.d/polkit-1"
sudo_pam="/etc/pam.d/sudo"
remote_check="/usr/local/lib/pam-is-remote-session"

pacman -S --needed --noconfirm fprintd

# Helper for pam_exec.so in /etc/pam.d/sudo. It exits with 0 when the caller
# runs inside an SSH session and 1 for a local session.
install -Dm755 /dev/stdin "${remote_check}" <<'EOF'
#!/bin/bash

# Exits with 0 if the calling PAM session is over SSH, or 1 if it is local.

set -eo pipefail

if [[ -r /proc/${PPID}/environ ]] && grep -qzE '^SSH_(CONNECTION|CLIENT|TTY)=' "/proc/${PPID}/environ"; then
    exit 0
fi

pid="${PPID}"
while [[ -n ${pid} && ${pid} -gt 1 ]]; do
    comm="$(ps -o comm= -p "${pid}" 2>/dev/null || true)"
    if [[ ${comm} == sshd || ${comm} == sshd-session ]]; then
        exit 0
    fi
    pid="$(ps -o ppid= -p "${pid}" 2>/dev/null | tr -d ' ' || true)"
done

exit 1
EOF

# Create /etc/pam.d/polkit-1 as an override of /usr/lib/pam.d/polkit-1 so
# polkit prompts for a fingerprint first and falls back to a password.
install -Dm644 /dev/stdin "${polkit_pam}" <<'EOF'
#%PAM-1.0

auth       sufficient   pam_fprintd.so
auth       include      system-auth
account    include      system-auth
password   include      system-auth
session    include      system-auth
EOF

# Insert lines before the first matching anchor line in a PAM file if
# pam_fprintd.so is not already present.
prepend_before_anchor() {
    local file="$1"
    local anchor="$2"
    shift 2

    if [[ ! -f ${file} ]]; then
        echo "Warning: ${file} does not exist, skipping." >&2
        return
    fi

    if grep -q 'pam_fprintd\.so' "${file}"; then
        return
    fi

    local line_no
    line_no="$(grep -nE "${anchor}" "${file}" | head -n 1 | cut -d: -f1)"
    if [[ -z ${line_no} ]]; then
        echo "Error: ${file} has no line matching ${anchor}." >&2
        exit 1
    fi

    local tmp
    tmp="$(mktemp)"
    {
        head -n "$((line_no - 1))" "${file}"
        printf '%s\n' "$@"
        tail -n "+${line_no}" "${file}"
    } > "${tmp}"
    install -m644 "${tmp}" "${file}"
    rm -f "${tmp}"
}

# In sudo, skip pam_fprintd.so when the session is over SSH so remote sudo
# prompts for a password without waiting for the fingerprint reader.
prepend_before_anchor "${sudo_pam}" '^auth[[:space:]]+include[[:space:]]+system-auth' \
    "auth       [success=1 default=ignore]  pam_exec.so          quiet ${remote_check}" \
    "auth       sufficient                  pam_fprintd.so"

echo "Run 'fprintd-enroll' as your regular user to enroll a fingerprint."
echo "Run 'fprintd-verify' to test the reader."
