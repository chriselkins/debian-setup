#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
# Load definitions without the interactive entry point.
# shellcheck source=/dev/null
source <(sed '/^# When piped into bash/,$d' "$root/setup.sh")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

expect_rejected() {
  if validate_ssh_keys "$1" 2>/dev/null; then
    printf 'FAIL: accepted %s\n' "$2" >&2
    exit 1
  fi
}

ssh-keygen -q -t ed25519 -N '' -f "$tmp/ed25519"
ssh-keygen -q -t ecdsa -b 256 -N '' -f "$tmp/p256"
ssh-keygen -q -t ecdsa -b 384 -N '' -f "$tmp/p384"
ssh-keygen -q -t rsa -b 3072 -N '' -f "$tmp/rsa"
p384=$(cat "$tmp/p384.pub")
# Older ssh-keygen versions cannot make an ML-DSA key, so take mine.
mldsa=$(grep '^ssh-mldsa44-ed25519 ' <<<"$DEFAULT_SSH_KEYS")

validate_ssh_keys "$DEFAULT_SSH_KEYS"
validate_ssh_keys "$p384"$'\n'"$mldsa"
validate_ssh_keys "$mldsa"$'\n\n'"$p384"$'\n'
expect_rejected "$p384" 'a P-384 key alone'
expect_rejected "$mldsa" 'an ML-DSA key alone'
expect_rejected "$DEFAULT_SSH_KEYS"$'\n'"$(cat "$tmp/ed25519.pub")" 'an Ed25519 key'
expect_rejected "$DEFAULT_SSH_KEYS"$'\n'"$(cat "$tmp/p256.pub")" 'a P-256 key'
expect_rejected "$DEFAULT_SSH_KEYS"$'\n'"$(cat "$tmp/rsa.pub")" 'an RSA key'
expect_rejected "$DEFAULT_SSH_KEYS"$'\n'"$OLD_SSH_KEY" 'a security key'
expect_rejected "$p384"$'\n'"${mldsa:0:200}" 'a key that was cut off'
expect_rejected "ecdsa-sha2-nistp384 ${mldsa#* }"$'\n'"$mldsa" 'a key of another type than it says'
expect_rejected "$mldsa"$'\n''ecdsa-sha2-nistp384 invalid' 'a malformed key'
expect_rejected "restrict $p384"$'\n'"$mldsa" 'options in front of a key'
expect_rejected '' 'empty input'
expect_rejected 'not a key' 'non-key input'

ssh-keygen -q -s "$tmp/ed25519" -I review -n review "$tmp/p384.pub"
expect_rejected "$(cat "$tmp/p384-cert.pub")"$'\n'"$mldsa" 'certificate requiring separate trust validation'

# At the prompt: Enter keeps mine, otherwise one key per line until an empty one.
[[ $(ask_ssh_keys <<<'') == "$DEFAULT_SSH_KEYS" ]] || { echo 'FAIL: Enter did not keep my keys' >&2; exit 1; }
[[ $(printf '%s\n%s\n\nleft alone\n' "$p384" "$mldsa" | ask_ssh_keys) == "$p384"$'\n'"$mldsa" ]] ||
  { echo 'FAIL: two typed keys did not come out as two lines' >&2; exit 1; }
echo 'SSH key validation tests passed'
