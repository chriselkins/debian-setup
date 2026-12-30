#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
me=$(id -un)

# gather VARS...: run gather_answers in a fresh shell with only the given
# DEBIAN_SETUP_* assignments, without a terminal, and print what it decided.
gather() {
  # shellcheck disable=SC2016  # the script below is for the inner shell
  env -i PATH="$PATH" HOME="$HOME" "$@" timeout 20 bash -c '
    set -euo pipefail
    # Load definitions without the interactive entry point.
    # shellcheck source=/dev/null
    source <(sed "/^# When piped into bash/,\$d" "$0")
    # Both depend on the box: sshd may be missing, and nobody holds the key.
    sshd_listens_only_on_22() { return 0; }
    key_holders() { :; }
    gather_answers </dev/null
    # Only set when mail has a user; print its length, never the password.
    password=${MAIL_PASSWORD:-}
    printf "%s\n" "COMET=$INSTALL_COMET" "KEYS=$(cut -d" " -f1 <<<"$SSH_KEYS" | paste -sd " ")" "USERS=${KEY_USERS[*]}" \
      "SSHD=$APPLY_SSHD" "GROUP=${SSH_GROUP_USERS[*]}" "FW=$INSTALL_FIREWALL" \
      "BOOT=$HARDEN_BOOTLINE" "REBOOT=$AUTO_REBOOT" "JMAX=$JOURNAL_MAX_USE" \
      "JRET=$JOURNAL_RETENTION" "FIM=$ENABLE_FIM" "MAIL=$ENABLE_MAIL" \
      "TO=${MAIL_TO:-}" "HOST=${MAIL_HOST:-}" "PORT=${MAIL_PORT:-}" \
      "USER=${MAIL_USER:-}" "PWLEN=${#password}" "FROM=${MAIL_FROM:-}"
  ' "$root/setup.sh"
}

base=(
  DEBIAN_SETUP_NONINTERACTIVE=1
  DEBIAN_SETUP_INSTALL_COMET=n
  DEBIAN_SETUP_SSH_KEY=
  "DEBIAN_SETUP_KEY_USERS=$me"
  DEBIAN_SETUP_INSTALL_FIREWALL=n
  DEBIAN_SETUP_HARDEN_BOOTLINE=y
  DEBIAN_SETUP_AUTO_REBOOT=n
  DEBIAN_SETUP_JOURNAL_MAX_USE=4G
  DEBIAN_SETUP_JOURNAL_RETENTION=
  DEBIAN_SETUP_ENABLE_FIM=yes
)

expect() {
  if [[ $1 != "$2" ]]; then
    printf 'FAIL %s:\n--- expected\n%s\n--- got\n%s\n' "$3" "$2" "$1" >&2
    exit 1
  fi
}

expect_stop() {
  local what=$1 message=$2 out
  shift 2
  if out=$(gather "$@" 2>&1); then
    printf 'FAIL: %s was accepted\n' "$what" >&2
    exit 1
  fi
  if [[ $out != *"$message"* ]]; then
    printf 'FAIL: %s stopped without naming the problem:\n%s\n' "$what" "$out" >&2
    exit 1
  fi
}

# Every answer from the environment, an empty value keeping the default.
expect "$(gather "${base[@]}" DEBIAN_SETUP_ENABLE_MAIL=n)" "COMET=n
KEYS=ecdsa-sha2-nistp384 ecdsa-sha2-nistp384 ssh-mldsa44-ed25519
USERS=$me
SSHD=y
GROUP=$me
FW=n
BOOT=y
REBOOT=n
JMAX=4G
JRET=30day
FIM=y
MAIL=n
TO=
HOST=
PORT=
USER=
PWLEN=0
FROM=" 'answers without mail'

mail=(
  DEBIAN_SETUP_ENABLE_MAIL=y
  DEBIAN_SETUP_MAIL_TO=me@example.org
  DEBIAN_SETUP_MAIL_HOST=smtp.example.org
  DEBIAN_SETUP_MAIL_PORT=
  DEBIAN_SETUP_MAIL_USER=relay
  DEBIAN_SETUP_MAIL_FROM=server@example.org
)
out=$(gather "${base[@]}" "${mail[@]}" 'DEBIAN_SETUP_MAIL_PASSWORD=s3cret word')
[[ $out == *"MAIL=y
TO=me@example.org
HOST=smtp.example.org
PORT=465
USER=relay
PWLEN=11
FROM=server@example.org" ]] || { printf 'FAIL answers with mail:\n%s\n' "$out" >&2; exit 1; }

# A missing answer stops the run and names the variable.
expect_stop 'a missing answer' 'set DEBIAN_SETUP_ENABLE_MAIL' "${base[@]}"
# A rejected answer stops instead of asking the same thing forever.
expect_stop 'a bad journal size' 'DEBIAN_SETUP_JOURNAL_MAX_USE was not accepted' \
  "${base[@]}" DEBIAN_SETUP_ENABLE_MAIL=n DEBIAN_SETUP_JOURNAL_MAX_USE=lots
expect_stop 'an SSH key sshd does not take' 'DEBIAN_SETUP_SSH_KEY was not accepted' \
  "${base[@]}" DEBIAN_SETUP_ENABLE_MAIL=n 'DEBIAN_SETUP_SSH_KEY=ssh-ed25519 AAAA me'
expect_stop 'an unknown user' 'DEBIAN_SETUP_KEY_USERS was not accepted' \
  "${base[@]}" DEBIAN_SETUP_ENABLE_MAIL=n DEBIAN_SETUP_KEY_USERS=no-such-user-here
expect_stop 'a yes/no typo' 'DEBIAN_SETUP_ENABLE_MAIL must be y or n' \
  "${base[@]}" DEBIAN_SETUP_ENABLE_MAIL=maybe
expect_stop 'a password with a double quote' 'DEBIAN_SETUP_MAIL_PASSWORD was not accepted' \
  "${base[@]}" "${mail[@]}" 'DEBIAN_SETUP_MAIL_PASSWORD=bad"quote'
expect_stop 'a missing password' 'set DEBIAN_SETUP_MAIL_PASSWORD' "${base[@]}" "${mail[@]}"

echo "noninteractive-answers: ok"
