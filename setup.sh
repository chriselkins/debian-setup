#!/usr/bin/env bash
#
# Baseline provisioning for my Debian 13 servers.
#
# Bootstrap on a fresh install, as root:
#
#   wget -nv -O - https://get.chriselkins.io/setup.sh | bash
#
# Every step is idempotent, so re-run it at any time to check a server against
# the current baseline or to apply additions made to this script.

set -euo pipefail

# Set by release.sh; 0.0.0 means an unreleased checkout.
VERSION=2.0.0

# My keys. sshd wants two different ones at every login (see step_sshd): a P-384
# key, which I keep in my YubiKeys, and the ML-DSA key.
DEFAULT_SSH_KEYS='ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBKXvY6XcazMwN996WYRItWFfxPi551UJX7NjzmQM3JrkZuG5aEOLopI0ChwbhqCBLx6ebXSPDlldTHn5WTMAZIa81iCvF0y94oq82Q0XxuoXvp37J8qmuuAxKMXxu9+rxw== chris-personal-p384-1
ecdsa-sha2-nistp384 AAAAE2VjZHNhLXNoYTItbmlzdHAzODQAAAAIbmlzdHAzODQAAABhBPvOGhtUZzI6gOM3lZlKlqJ5bDXX+cswcgOs6Ad/WHRwFYnM7wprVcrSLmM/rt+aSl8c0RFF5d2x4TsKMu1TG5DxwKR076KQ4aP6Pd9bgufnC6XDpmU3IF1c6Er6NIV5Lg== chris-personal-p384-2
ssh-mldsa44-ed25519 AAAAE3NzaC1tbGRzYTQ0LWVkMjU1MTkAAAVAE9v7zzof0x6erHyzwvpNBdeEqNZytI8JX/EQjjJOeY2jBpuKjQHMh8k1NFtDkuRDHH5ObBZEHThLo0PFTIAMdCEuXFjFGBF+YvSQJizj8H4ZIuU8T9CwPQD/bjL0RcCiZIZDwYEGgkXd2ip11FzW7/C8OmMe5TSj6s707KqCNnmC5IP3bzqs6bHAneIqnVgHlsFF9uKqkKvPT0VC4XmqKNlkDGa1w+4tEy8BMlUF9O2kvh+F5WGGD/VAYklzN+MjyrWMYO1qk99KosD02Ax5aVipV8uIyOBujRL4KtbOmOGiJuVwhLTOsvyypltb/iUnfowIJK6WfKAlqgQ2qbUleb75D1ztTKRc7CyqE4+89FNtjid80w8YhI4h37Ijra/aABGjzMGEZeTQL/Xr8BbCJE6ZKKb/nRMGcCkxnCdASGk9HJ7uCAyKdoDoF1XpO6zBuJmn9LArHY7/RYmo0orFHQrs12fKIu871yUpna7qr9dJdDEfM7AQvcVQHnm6fm1bNLxDzdSDZ0Gzyr2XPVgqydgpRWTG6VDgsUvzrOx//KBC2OJgTNv0ybDwI8NqzzdTMcU6UvQZMKrfthXB/+eJX9tq8SfeiFmPF9Pn8kAzekr2IUXkkQ5Dw3NLPdoqanixNNrDJNWHg2L0te6RxRP3o2GwPFuQPjc9JfgT+1S4TcG+WA0H3u56SsydB/HWaBicUZ4gnrEBlELlJtWYXshmSZqK1dQliQtWKcwWNtuqfGf7JYJs3BqnfJaxLwHMYtwy501RgL/cbwOMBepLhOMvNGZN/HlMWZHgydRCDtcCjQ2yqKIv/7CwfrwtPMUQvXZ5w7D3e+ZCotBlrWlx66PiPSOKimq8EpCCSS7RcYLTlQheq8h9flO5e3dqDjXB9gQbUeFYz8GLJWIgRvWwlIR5/FRzFsJRNyX6pbqCAQIYLQbbITQvi2YhYiKaEQw8QdTE9zbHGQPn4zETtrJop+Cz/TyLb4Q4OCfN61u64JkPMerc0nbVb+20bkB6xkFxFxn4Rgi0LlaHq76N6RAV7hc5ODnJggtPs9Tshp42Ge5uftWU+TROOU1q6pjfxYhdfgH+nLkRTXfFgDOJBeViKfuPA4bG+u0DtcuDYE+uAn4Rm0V06Ge7AoNixkjsFHJ99XuzNnZEyJCx9YDZMDMojDBGfiqRk6+NEQsA8a2wrOtUvP2PWDKp3I5aHbYbv+LxrYXvQTZKCuI48IUtMhf6G/K9boXfSkQuIYPKqQmfFIvhgpcq2AsquoXqRRIhZJziIdmvFmYKah0phkEwgkFJarRTS7ohvvN13Qw5k0qtF2Z6db9MLFCNLBGg+q/wD/5nVAyqcd2UJeaCMK4weiXIjacrjszwpKXeNkcqad6SAuxIz8u0DScPBuBQzL+iNhGqRmu/Bkk5dYMc3JdMUQCAx63an3+5QOO1LltvD6xJnjWU4da8OvbVNmMU8Aeo0BppPBvMkFcTgEUVwF2aP2YAYmN1lLCDFgTFtDxNXqrdKLskV+xYsJXiAjTaAUyRu+S8CNaikP8ohTH2U2Ky1XtU53TKr/FD+IdEydlDgusPENWJuS7oblX9VLd1n1jdEHJTeBUXLVxcN583/6YNaE9n2NZ+2veP0VVi60Dg1mOkcAI/PKFxRBHVkDdLOTurIOL9qsVSI9S4hiCWKVGO04jvtD7N19lV8hM8rsOkTNpFAdRtV0GRzF/0h5rYqNR4ABrLUDqlaCYXKd0E4hQZpqoQfICKxDqjfMXXWW2wvtGRaCyQshxH0iUvIpNVs0N8LhCzbvZ+ xinix'

# My key up to version 1.4.1. sshd no longer accepts its type.
OLD_SSH_KEY='sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIFY06TgZyT7svTpIbitLw9x/1Dq85m58jDfwsbsN9wzlAAAABHNzaDo= xinix-yubikey'

COMET_URL='https://comet.adcmsp.com/api/v1/admin/branding/generate-client/by-platform'
COMET_POST_DATA='SelfAddress=https%3A%2F%2Fcomet.adcmsp.com%2F&Platform=21'

PACKAGES=(
  bash-completion bat bind9-dnsutils bind9-host bsdextrautils
  build-essential ca-certificates curl entr fd-find file fzf gh git git-lfs gnupg
  jq lsb-release moreutils ncdu needrestart openssh-server openssl p7zip-full
  pipx pkg-config python3-pip python3-venv ripgrep rsync shellcheck sqlite3 sudo
  systemd-timesyncd tmux tree unattended-upgrades unzip vim whois xxd yq zip zstd
  apparmor apparmor-utils apparmor-profiles
)

# --- helpers -----------------------------------------------------------------

log()  { printf '\n==> %s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*" >&2; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# Answers can be given up front as environment variables: DEBIAN_SETUP_<NAME>
# answers the question called NAME in gather_answers without prompting (an
# empty value keeps the default). With DEBIAN_SETUP_NONINTERACTIVE=1 there is
# no terminal: every question that comes up needs its variable, and a missing
# or rejected answer stops the run instead of asking again.
NONINTERACTIVE=n
[[ ${DEBIAN_SETUP_NONINTERACTIVE:-} == 1 ]] && NONINTERACTIVE=y

# preset NAME: print the answer given in DEBIAN_SETUP_NAME, or fail if that
# variable is not set.
preset() {
  local var=DEBIAN_SETUP_$1
  [[ -n ${!var+x} ]] || return 1
  printf '%s\n' "${!var}"
}

# unanswered NAME: NAME has no preset, so the question goes to the terminal,
# which a non-interactive run does not have.
unanswered() {
  [[ $NONINTERACTIVE == n ]] || die "no answer for $1: set DEBIAN_SETUP_$1"
}

# rejected NAME: the answer to NAME was not accepted. At a terminal the
# question is asked again; an answer from the environment would be the same
# next time, so the run stops.
rejected() {
  if [[ $NONINTERACTIVE == y ]] || preset "$1" >/dev/null; then
    die "the answer in DEBIAN_SETUP_$1 was not accepted"
  fi
}

# ask NAME PROMPT DEFAULT: print the answer, or DEFAULT if the user just hits
# Enter.
ask() {
  local reply hint=''
  if reply=$(preset "$1"); then
    printf '%s\n' "${reply:-$3}"
    return
  fi
  unanswered "$1"
  [[ -n $3 ]] && hint=" [$3]"
  read -r -p "$2$hint: " reply || true
  printf '%s\n' "${reply:-$3}"
}

# ask_ssh_keys: print the public keys to install, one per line: my own if the
# user just hits Enter, otherwise every line typed until an empty one.
ask_ssh_keys() {
  local reply keys='' hint='Enter keeps mine'
  if keys=$(preset SSH_KEY); then
    printf '%s\n' "${keys:-$DEFAULT_SSH_KEYS}"
    return
  fi
  unanswered SSH_KEY
  while read -r -p "SSH public key to install ($hint): " reply && [[ -n $reply ]]; do
    keys+=$reply$'\n'
    hint='another one, Enter when done'
  done
  printf '%s\n' "${keys:-$DEFAULT_SSH_KEYS}"
}

# ask_yn NAME PROMPT DEFAULT(y|n): print y or n.
ask_yn() {
  local hint reply
  if reply=$(preset "$1"); then
    case ${reply:-$3} in
      [Yy]|[Yy][Ee][Ss]) echo y; return ;;
      [Nn]|[Nn][Oo])     echo n; return ;;
    esac
    die "DEBIAN_SETUP_$1 must be y or n"
  fi
  unanswered "$1"
  if [[ $3 == y ]]; then hint='Y/n'; else hint='y/N'; fi
  while true; do
    read -r -p "$2 [$hint]: " reply || true
    case ${reply:-$3} in
      [Yy]|[Yy][Ee][Ss]) echo y; return ;;
      [Nn]|[Nn][Oo])     echo n; return ;;
    esac
  done
}

# ask_ports NAME PROMPT: print the port numbers typed, space separated, or
# nothing if the user just hits Enter, asking again while any of them is not
# a port.
ask_ports() {
  local reply ports port
  while true; do
    if ! reply=$(preset "$1"); then
      unanswered "$1"
      read -r -p "$2 (space separated, Enter for none): " reply || true
    fi
    read -r -a ports <<<"${reply//,/ }"
    for port in "${ports[@]}"; do
      if [[ ! $port =~ ^[1-9][0-9]{0,4}$ || $port -gt 65535 ]]; then
        warn "'$port' is not a port number (1-65535)"
        rejected "$1"
        continue 2
      fi
    done
    printf '%s\n' "${ports[*]}"
    return
  done
}

# install_file PATH MODE, with the content on stdin. Writes the file only when
# its content differs. Returns 0 if written and 1 if it was already up to date,
# so the caller can decide whether a service needs reloading.
install_file() {
  local path=$1 mode=$2 tmp
  mkdir -p "$(dirname "$path")"
  tmp=$(mktemp "$path.XXXXXX")
  cat >"$tmp"
  if cmp -s "$tmp" "$path" 2>/dev/null; then
    rm -f "$tmp"
    chmod "$mode" "$path"
    echo "$path is up to date"
    return 1
  fi
  chmod "$mode" "$tmp"
  mv -f "$tmp" "$path"
  echo "wrote $path"
}

# grub_cmdline NAME PARAMS: install /etc/default/grub.d/NAME.cfg, which appends
# PARAMS to the kernel command line, and run update-grub when it changed.
grub_cmdline() {
  local name=$1 params=$2
  if ! command -v update-grub >/dev/null; then
    warn "update-grub not found, skipped adding '$params' to the kernel command line"
    return 0
  fi
  # grub-mkconfig sources /etc/default/grub and then /etc/default/grub.d/*.cfg,
  # so this appends to whatever the installer put in GRUB_CMDLINE_LINUX.
  if install_file "/etc/default/grub.d/$name.cfg" 0644 <<EOF
# Managed by debian-setup; local edits are overwritten on the next run.
GRUB_CMDLINE_LINUX="\$GRUB_CMDLINE_LINUX $params"
EOF
  then
    update-grub
    BOOTLINE_CHANGED=y
  fi
}

# Non-root users whose authorized_keys already contains every one of the keys.
key_holders() {
  local name home key
  while IFS=: read -r name _ _ _ _ home _; do
    [[ $name != root && -f $home/.ssh/authorized_keys ]] || continue
    while read -r key; do
      [[ -z $key ]] || grep -qxF "$key" "$home/.ssh/authorized_keys" || continue 2
    done <<<"$SSH_KEYS"
    echo "$name"
  done </etc/passwd
  return 0
}

# --- preflight and questions -------------------------------------------------

# validate_ssh_keys KEYS: accept only the two key types the sshd configuration
# below takes, and at least one of each, because every login needs both.
# ssh-keygen in Debian 13 is too old for ML-DSA keys, so check the encoded key
# here: it starts with the name of its type and has a fixed size.
validate_ssh_keys() {
  local type key size p384=n mldsa=n
  while read -r type key _; do
    [[ -n $type ]] || continue
    case $type in
      ecdsa-sha2-nistp384) size=136; p384=y ;;
      ssh-mldsa44-ed25519) size=1371; mldsa=y ;;
      *) warn "use ECDSA P-384 and ML-DSA-44 public keys, sshd accepts no other type"; return 1 ;;
    esac
    if [[ $(base64 -d <<<"$key" 2>/dev/null | wc -c) -ne $size ||
      $(base64 -d <<<"$key" 2>/dev/null | tail -c +5 | head -c ${#type}) != "$type" ]]; then
      warn "expected a valid $type public key, such as the line in its .pub file"
      return 1
    fi
  done <<<"$1"
  if [[ $p384 == n || $mldsa == n ]]; then
    warn "every login needs two keys: give at least one ecdsa-sha2-nistp384 and one ssh-mldsa44-ed25519 key"
    return 1
  fi
}

# The firewall's SSH rule permits only port 22, so it would lock me out of an
# sshd that listens elsewhere. Check Port and the per-address ListenAddress
# overrides.
sshd_listens_only_on_22() {
  local config directive value found=n
  if ! config=$(sshd -T); then
    warn "cannot read the effective sshd configuration"
    return 1
  fi
  while read -r directive value; do
    # OpenSSH 10.6 prints "Port" where older versions print "port".
    case ${directive,,} in
      port|listenaddress)
        found=y
        if [[ ${value##*:} != 22 ]]; then
          warn "sshd listens on $value, but the firewall permits only port 22"
          return 1
        fi
        ;;
    esac
  done <<<"$config"
  [[ $found == y ]] && return 0
  warn "no SSH port found in the effective sshd configuration"
  return 1
}

# custom_ruleset PATH: whether PATH holds someone's own ruleset rather than the
# untouched conffile from the nftables package or the file from an earlier run.
custom_ruleset() {
  local shipped
  [[ -e $1 ]] || return 1
  grep -q '^# Managed by debian-setup' "$1" && return 1
  # dpkg records the md5 of every conffile as shipped, which is how it tells a
  # modified conffile from a pristine one.
  shipped=$(dpkg-query -W -f "\${Conffiles}" nftables 2>/dev/null | awk -v path="$1" '$1 == path { print $2 }')
  [[ -n $shipped && $(md5sum <"$1" | cut -d' ' -f1) == "$shipped" ]] && return 1
  return 0
}

preflight() {
  [[ $EUID -eq 0 ]] || die "this script must run as root"
  # shellcheck source=/dev/null
  . /etc/os-release
  [[ ${ID:-} == debian ]] || die "this script is for Debian, detected: ${PRETTY_NAME:-unknown}"
  if [[ ${VERSION_ID:-} != 13 ]]; then
    warn "this script targets Debian 13, detected: ${PRETTY_NAME:-unknown}"
    [[ $(ask_yn CONTINUE_ANYWAY "Continue anyway?" n) == y ]] || exit 1
  fi
  command -v ssh-keygen >/dev/null || die "ssh-keygen is missing, install openssh-client first"
}

# Everything is asked up front so the rest of the run needs no attention.
gather_answers() {
  local default_users answer user holders holder='' default_from

  INSTALL_COMET=$(ask_yn INSTALL_COMET "Download and install Comet Backup?" n)

  while true; do
    SSH_KEYS=$(ask_ssh_keys)
    validate_ssh_keys "$SSH_KEYS" && break
    rejected SSH_KEY
  done

  default_users=$(awk -F: '$3 >= 1000 && $3 < 60000 && $7 !~ /(nologin|false)$/ { print $1 }' /etc/passwd | paste -sd ' ')
  while true; do
    answer=$(ask KEY_USERS "Install the SSH keys for which users? (space-separated, 'none' to skip)" "${default_users:-none}")
    [[ $answer == none ]] && answer=''
    read -r -a KEY_USERS <<<"${answer//,/ }"
    for user in "${KEY_USERS[@]}"; do
      if ! getent passwd "$user" >/dev/null; then
        warn "user '$user' does not exist"
        rejected KEY_USERS
        continue 2
      fi
    done
    break
  done

  # Hardening sshd while no non-root user holds the keys would lock me out.
  mapfile -t holders < <(key_holders)
  for user in "${holders[@]}" "${KEY_USERS[@]}"; do
    [[ $user == root ]] || holder=$user
  done
  APPLY_SSHD=y
  if [[ -z $holder ]]; then
    warn "no non-root user will have the SSH keys; hardening sshd now (no root login, no passwords) would lock you out"
    APPLY_SSHD=$(ask_yn APPLY_SSHD "Apply the sshd hardening anyway?" n)
  fi

  # Everyone who holds or receives the keys goes into the ssh-users group, the
  # only one that may log in, so AllowGroups cannot lock me out.
  SSH_GROUP_USERS=()
  for user in "${holders[@]}" "${KEY_USERS[@]}"; do
    [[ $user == root ]] && continue
    [[ " ${SSH_GROUP_USERS[*]} " == *" $user "* ]] || SSH_GROUP_USERS+=("$user")
  done

  # Without sshd installed yet, step_packages installs it on the default port.
  INSTALL_FIREWALL=n
  if ! command -v sshd >/dev/null || sshd_listens_only_on_22; then
    INSTALL_FIREWALL=$(ask_yn INSTALL_FIREWALL "Enable the nftables firewall? (allows ICMP and the ports you choose in, drops everything else)" n)
  else
    warn "skipping the nftables firewall, which would lock you out"
  fi
  # Someone's own ruleset is replaced only when confirmed; the package's
  # untouched conffile and the file from an earlier run are just overwritten.
  if [[ $INSTALL_FIREWALL == y ]] && custom_ruleset /etc/nftables.conf; then
    warn "/etc/nftables.conf is neither the nftables package default nor written by this script"
    INSTALL_FIREWALL=$(ask_yn FIREWALL_OVERWRITE "Overwrite /etc/nftables.conf with the generated ruleset?" n)
    [[ $INSTALL_FIREWALL == y ]] || warn "keeping /etc/nftables.conf, skipping the nftables firewall"
  fi
  FIREWALL_SSH=n
  FIREWALL_TCP_PORTS=''
  FIREWALL_UDP_PORTS=''
  if [[ $INSTALL_FIREWALL == y ]]; then
    FIREWALL_SSH=$(ask_yn FIREWALL_SSH "Allow SSH in? (port 22, 3 new connections per minute per source address)" y)
    while true; do
      FIREWALL_TCP_PORTS=$(ask_ports FIREWALL_TCP_PORTS "Additional TCP ports to allow in")
      [[ " $FIREWALL_TCP_PORTS " != *' 22 '* ]] && break
      warn "port 22 is SSH, which the previous question covers"
      rejected FIREWALL_TCP_PORTS
    done
    FIREWALL_UDP_PORTS=$(ask_ports FIREWALL_UDP_PORTS "Additional UDP ports to allow in")
  fi

  HARDEN_BOOTLINE=$(ask_yn HARDEN_BOOTLINE "Harden the kernel command line? (lockdown=confidentiality, init_on_alloc, slab_nomerge, ...)" n)

  AUTO_REBOOT=$(ask_yn AUTO_REBOOT "Let unattended-upgrades reboot automatically at 03:00 when needed?" y)

  while true; do
    JOURNAL_MAX_USE=$(ask JOURNAL_MAX_USE "journald SystemMaxUse" 16G)
    [[ $JOURNAL_MAX_USE =~ ^[0-9]+[KMGT]?$ ]] && break
    warn "expected a size such as 16G or 500M"
    rejected JOURNAL_MAX_USE
  done
  while true; do
    JOURNAL_RETENTION=$(ask JOURNAL_RETENTION "journald MaxRetentionSec" 30day)
    [[ $JOURNAL_RETENTION =~ ^[0-9]+[[:space:]]*[a-z]*$ ]] && break
    warn "expected a time span such as 30day, 2week or 12h"
    rejected JOURNAL_RETENTION
  done

  ENABLE_FIM=$(ask_yn ENABLE_FIM "Enable file integrity monitoring? (AIDE, auditd watches, weekly debsums checks)" n)

  # AIDE, debsums, auditd, unattended-upgrades and the disk space check all
  # report to root by mail, which goes nowhere without a smarthost.
  ENABLE_MAIL=$(ask_yn ENABLE_MAIL "Set up outgoing mail so alerts (AIDE, debsums, auditd, upgrades, low disk space) reach you?" y)
  if [[ $ENABLE_MAIL == y ]]; then
    while true; do
      MAIL_TO=$(ask MAIL_TO "Deliver root's mail to" '')
      [[ $MAIL_TO == *@* ]] && break
      warn "expected an email address"
      rejected MAIL_TO
    done
    while true; do
      MAIL_HOST=$(ask MAIL_HOST "SMTP smarthost" '')
      [[ -n $MAIL_HOST ]] && break
      rejected MAIL_HOST
    done
    while true; do
      MAIL_PORT=$(ask MAIL_PORT "SMTP port (465 is TLS, anything else STARTTLS)" 465)
      [[ $MAIL_PORT =~ ^[0-9]+$ && $MAIL_PORT -ge 1 && $MAIL_PORT -le 65535 ]] && break
      warn "expected a port number"
      rejected MAIL_PORT
    done
    MAIL_USER=$(ask MAIL_USER "SMTP username ('none' for no authentication)" none)
    [[ $MAIL_USER == none ]] && MAIL_USER=''
    MAIL_PASSWORD=''
    if [[ -n $MAIL_USER ]]; then
      while true; do
        if ! MAIL_PASSWORD=$(preset MAIL_PASSWORD); then
          unanswered MAIL_PASSWORD
          read -r -s -p "SMTP password: " MAIL_PASSWORD || true
          echo
        fi
        [[ -n $MAIL_PASSWORD && $MAIL_PASSWORD != *\"* ]] && break
        warn "the password must not be empty or contain a double quote"
        rejected MAIL_PASSWORD
      done
    fi
    default_from=root@$(hostname -f 2>/dev/null || hostname)
    [[ $MAIL_USER == *@* ]] && default_from=$MAIL_USER
    while true; do
      MAIL_FROM=$(ask MAIL_FROM "From address for outgoing mail" "$default_from")
      [[ $MAIL_FROM == *@* ]] && break
      warn "expected an email address"
      rejected MAIL_FROM
    done
  fi
}

# --- steps -------------------------------------------------------------------

step_packages() {
  log "Installing baseline packages"
  apt-get update
  # Installed before the upgrade: unattended-upgrades ships the kernel hook
  # that creates /run/reboot-required, which finish() checks.
  apt-get install -y "${PACKAGES[@]}"
  log "Upgrading installed packages"
  apt-get full-upgrade -y
}

step_timesync() {
  log "Enabling time synchronisation"
  systemctl enable --now systemd-timesyncd
}

step_mail() {
  local changed=n fqdn starttls=on
  log "Configuring outgoing mail"
  # msmtp verifies the smarthost certificate against the system CA store (dma
  # cannot). bsd-mailx provides mail(1), which aide and unattended-upgrades use.
  # msmtp asks whether to enable its AppArmor profile (default no); answer yes
  # up front so the install does not stop at a prompt.
  echo 'msmtp msmtp/apparmor boolean true' | debconf-set-selections
  DEBIAN_FRONTEND=noninteractive apt-get install -y msmtp-mta bsd-mailx
  # msmtp-mta also ships msmtpd, a local SMTP listener that nothing here needs.
  systemctl disable --now msmtpd.service
  [[ $MAIL_PORT == 465 ]] && starttls=off
  fqdn=$(hostname -f 2>/dev/null || hostname)
  {
    cat <<EOF
# Managed by debian-setup; local edits are overwritten on the next run.
defaults
syslog on
aliases /etc/aliases
tls on
tls_trust_file system
tls_starttls $starttls
# Every message leaves from the same address, with the host as display name.
set_from_header on
from_full_name $fqdn

account default
host $MAIL_HOST
port $MAIL_PORT
from $MAIL_FROM
EOF
    if [[ -n $MAIL_USER ]]; then
      cat <<EOF
auth on
user $MAIL_USER
password "$MAIL_PASSWORD"
EOF
    fi
  } | install_file /etc/msmtprc 0640 && changed=y
  # The file holds the SMTP password; root:msmtp is what Debian recommends.
  chgrp msmtp /etc/msmtprc
  install_file /etc/aliases 0644 <<EOF && changed=y
# Managed by debian-setup; local edits are overwritten on the next run.
root: $MAIL_TO
default: $MAIL_TO
EOF
  # msmtp maps the envelope recipient through /etc/aliases, but the To header
  # still says "root", which a strict smarthost (AWS SES) refuses with
  # "Missing final '@domain'". mail(1) expands this alias in the header, so
  # everything that mails root through it (the daily AIDE check,
  # unattended-upgrades) addresses the real mailbox; cron, auditd and
  # unattended-upgrades are given the address in their own steps.
  if [[ $(grep -E '^alias root ' /etc/mail.rc 2>/dev/null) != "alias root $MAIL_TO" ]]; then
    sed -i '/^alias root /d' /etc/mail.rc 2>/dev/null || true
    printf 'alias root %s\n' "$MAIL_TO" >>/etc/mail.rc
    echo "set the root alias in /etc/mail.rc"
    changed=y
  fi
  # systemd-cron's generator only mails job output when it finds an MTA.
  systemctl daemon-reload
  if [[ $changed == y ]]; then
    if printf 'Subject: [%s] outgoing mail is configured\n\nSent by debian-setup on %s.\n' "$fqdn" "$fqdn" | sendmail root; then
      echo "sent a test mail to $MAIL_TO"
    else
      warn "the test mail could not be sent, see 'journalctl -t msmtp'"
    fi
  fi
}

step_disk_alert() {
  local changed=n
  log "Installing the daily disk space check"
  install_file /usr/local/sbin/check-disk-space 0755 <<'EOF' || true
#!/bin/bash
# Managed by debian-setup; local edits are overwritten on the next run.
# Mail root when a local filesystem is at or above the threshold.
set -euo pipefail
threshold=90
report=$(df -h --local --output=target,size,used,avail,pcent -x tmpfs -x devtmpfs -x squashfs -x overlay |
  awk -v t="$threshold" 'NR == 1 || $NF + 0 >= t')
[[ $(wc -l <<<"$report") -gt 1 ]] || exit 0
printf 'Subject: [%s] disk space low\n\n%s\n' "$(hostname -f 2>/dev/null || hostname)" "$report" | sendmail root
EOF
  install_file /etc/systemd/system/check-disk-space.service 0644 <<'EOF' && changed=y
# Managed by debian-setup; local edits are overwritten on the next run.
[Unit]
Description=Mail root when disk space is low

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/check-disk-space
EOF
  install_file /etc/systemd/system/check-disk-space.timer 0644 <<'EOF' && changed=y
# Managed by debian-setup; local edits are overwritten on the next run.
[Unit]
Description=Daily disk space check

[Timer]
OnCalendar=daily
Persistent=true

[Install]
WantedBy=timers.target
EOF
  if [[ $changed == y ]]; then
    systemctl daemon-reload
  fi
  systemctl enable --now check-disk-space.timer
}

step_comet() {
  local tmp deb name
  log "Installing Comet Backup"
  # The package prompts for the Comet username, password and server URL (debconf).
  tmp=$(mktemp -d)
  (cd "$tmp" && curl -f --progress-bar -O -J -d "$COMET_POST_DATA" -X POST "$COMET_URL")
  deb=$(find "$tmp" -maxdepth 1 -type f -name '*.deb' -print -quit)
  [[ -n $deb ]] || die "the Comet download did not produce a .deb in $tmp"
  name=$(basename "$deb")
  mv -f "$deb" "/$name"
  chmod 0644 "/$name"
  rmdir "$tmp"
  apt-get install -y "/$name"
  rm -f "/$name"
}

# The sshd configuration below needs OpenSSH 10.6. Debian 13 has 10.0, which
# would refuse it and not start, and the newer one in backports.
step_openssh() {
  local sources=/etc/apt/sources.list.d/debian-setup-backports.sources
  local suite=$VERSION_CODENAME-backports baseline=/etc/ssh/sshd_config.d/99-hardening.conf known
  log "Installing OpenSSH from $suite"
  # Only when no other file lists the suite: apt warns about duplicates.
  # shellcheck disable=SC2016  # apt-get expands $(RELEASE)
  known=$(apt-get indextargets --format '$(RELEASE)')
  if [[ -e $sources ]] || ! grep -qx "$suite" <<<"$known"; then
    install_file "$sources" 0644 <<EOF || true
# Managed by debian-setup; local edits are overwritten on the next run.
Types: deb
URIs: http://deb.debian.org/debian
Suites: $suite
Components: main
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
EOF
    apt-get update
  fi
  # Up to 1.4.1 the baseline named a GSSAPI key exchange that newer packages no
  # longer have. With it sshd would not start after the upgrade.
  if [[ -f $baseline ]]; then
    sed -i -e 's/,gss-curve25519-sha256-$//' -e '/^GSSAPIKexAlgorithms /d' "$baseline"
  fi
  # Without questions: files that were changed here (sshd_config, pam.d/sshd)
  # are kept.
  DEBIAN_FRONTEND=noninteractive apt-get install -y -t "$suite" \
    -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold \
    openssh-server openssh-client openssh-sftp-server
  # Updates install themselves, new OpenSSH versions from backports included.
  # One that no longer takes a line of the configuration would not start and
  # lock me out of the server, so apt asks here before it installs one.
  install_file /usr/local/sbin/check-openssh-update 0755 <<'EOF' || true
#!/bin/sh
# Managed by debian-setup; local edits are overwritten on the next run.
# apt passes the packages it is about to install, one file per line. Stop it if
# the new sshd refuses the configuration of this server.
deb=$(grep '/openssh-server_[^/]*\.deb$') || exit 0
[ -d /run/sshd ] || exit 0 # sshd has not run here since the boot
tmp=$(mktemp -d) || exit 0
trap 'rm -rf "$tmp"' EXIT
dpkg-deb -x "$deb" "$tmp" || exit 0
"$tmp/usr/sbin/sshd" -t
case $? in
  0|126|127) exit 0 ;; # it takes the configuration, or could not be asked
esac
echo "The new OpenSSH refuses the sshd configuration of this server, so it is not installed." >&2
exit 1
EOF
  install_file /etc/apt/apt.conf.d/70check-openssh-update 0644 <<'EOF' || true
// Managed by debian-setup; local edits are overwritten on the next run.
DPkg::Pre-Install-Pkgs { "/usr/local/sbin/check-openssh-update"; };
EOF
}

step_ssh_keys() {
  local user home ak key type comment
  [[ ${#KEY_USERS[@]} -gt 0 ]] || return 0
  log "Installing the SSH keys"
  for user in "${KEY_USERS[@]}"; do
    home=$(getent passwd "$user" | cut -d: -f6)
    [[ -d $home ]] || die "home directory $home of $user does not exist"
    install -d -m 0700 -o "$user" -g "$(id -gn "$user")" "$home/.ssh"
    ak=$home/.ssh/authorized_keys
    touch "$ak"
    chown "$user:" "$ak"
    chmod 0600 "$ak"
    # A missing trailing newline would glue the key onto the last line.
    [[ -s $ak && -n $(tail -c1 "$ak") ]] && echo >>"$ak"
    while read -r key; do
      [[ -n $key ]] || continue
      read -r type _ comment <<<"$key"
      if grep -qxF "$key" "$ak"; then
        echo "$user already has the key ${comment:-$type}"
      else
        printf '%s\n' "$key" >>"$ak"
        echo "added the key ${comment:-$type} for $user"
      fi
    done <<<"$SSH_KEYS"
  done
}

step_sshd() {
  local user file ak kept changed=n
  local old=/etc/ssh/sshd_config.d/99-hardening.conf new=/etc/ssh/sshd_config.d/01-hardening.conf
  log "Hardening sshd"
  if [[ ! -f /etc/ssh/ssh_host_mldsa44_ed25519_key ]]; then
    ssh-keygen -t mldsa44-ed25519 -f /etc/ssh/ssh_host_mldsa44_ed25519_key -N ""
  fi
  getent group ssh-users >/dev/null || groupadd --system ssh-users
  for user in "${SSH_GROUP_USERS[@]}"; do
    if [[ " $(id -nG "$user") " != *" ssh-users "* ]]; then
      usermod -aG ssh-users "$user"
      echo "added $user to ssh-users"
    fi
  done
  install_file /usr/local/sbin/ssh-require-both 0755 <<'EOF' || true
#!/bin/sh
# Allow a login only if one P-384 key and one ML-DSA key were both used.
has() { printf '%s\n' "$SSH_AUTH_INFO_0" | grep -q "^publickey $1 "; }
has 'ecdsa-sha2-nistp384' && has 'ssh-mldsa44-ed25519'
EOF
  install_file /etc/pam.d/sshd-two-keys 0644 <<'EOF' || true
# sshd uses this file because 01-hardening.conf sets PAMServiceName.
# It is Debian's own SSH setup plus the check that both keys were used.
@include sshd
session required pam_exec.so quiet /usr/local/sbin/ssh-require-both
EOF
  # The files of an earlier run (99- up to version 1.4.1) are kept under names
  # sshd does not read until the new one has passed the check.
  [[ -f $new ]] && cp -p "$new" "$new.replaced"
  if [[ -f $old ]]; then
    mv -f "$old" "$old.replaced"
    changed=y
  fi
  install_file "$new" 0644 <<'EOF' && changed=y
# Written for OpenSSH 10.6 on Debian 13 (from trixie-backports). Older versions
# reject this file and sshd will not start with it, so upgrade OpenSSH first.
#
# sshd keeps the first value it reads for most settings, and Debian loads this
# directory before the rest of sshd_config. The 01- prefix makes this file win
# over most other drop-ins, so keep it if you rename the file.


## Cryptography

# Post-quantum key exchange only: ML-KEM, plus sntrup761 as a second design.
# Each is combined with X25519, so an attacker has to break both halves. The
# last two names are the same algorithm; older clients only know the longer one.
KexAlgorithms mlkem768x25519-sha256,sntrup761x25519-sha512,sntrup761x25519-sha512@openssh.com

# 256-bit authenticated encryption only.
Ciphers aes256-gcm@openssh.com

# AES-GCM does its own integrity checking, so these go unused. They are set so
# that nothing weaker is advertised.
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com

# Repeat the post-quantum key exchange every hour or every gigabyte.
RekeyLimit 1G 1h

# Post-quantum host key: ML-DSA-44 combined with Ed25519. Clients need OpenSSH
# 10.6 or newer.
HostKey /etc/ssh/ssh_host_mldsa44_ed25519_key
HostKeyAlgorithms ssh-mldsa44-ed25519

# If a client is older than 10.6, replace the HostKeyAlgorithms line with these
# two until you have upgraded it:
#   HostKey /etc/ssh/ssh_host_rsa_key
#   HostKeyAlgorithms ssh-mldsa44-ed25519,rsa-sha2-512

# Every login needs two different keys, and neither is enough on its own:
#   1. An ECDSA P-384 key made inside a YubiKey (PIV) with a PIN and touch
#      policy, so the private key can't be copied.
#   2. A post-quantum ML-DSA key file with a passphrase, so breaking P-384 is
#      not enough.
# /usr/local/sbin/ssh-require-both, called from /etc/pam.d/sshd-two-keys, makes
# sure one of each was used. Without it, any two registered keys would get in.
#
# sshd can't tell where a key is stored, so only put P-384 keys that were made
# inside a YubiKey in authorized_keys.
PubkeyAcceptedAlgorithms ecdsa-sha2-nistp384,ssh-mldsa44-ed25519

# These checks only apply to FIDO2 keys, which are refused above. They are kept
# so that PIN and touch stay mandatory if you ever allow a FIDO2 type again.
PubkeyAuthOptions touch-required verify-required


## Login

AllowGroups ssh-users
PermitRootLogin no
AuthenticationMethods publickey,publickey
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
MaxAuthTries 3
LoginGraceTime 60

# Accept keys from this one file only.
AuthorizedKeysFile .ssh/authorized_keys
AuthorizedKeysCommand none

# Leave PAM on. It cannot log anyone in here, but it runs the check that both
# kinds of key were used, plus account checks and session setup. The check is in
# its own file, /etc/pam.d/sshd-two-keys, so package upgrades never touch it.
UsePAM yes
PAMServiceName sshd-two-keys

# At most 3 unfinished logins at a time per address (per /64 for IPv6).
PerSourceMaxStartups 3
PerSourceNetBlockSize 32:64


## Sessions

# No forwarding of any kind. The separate switches are a second layer, because
# DisableForwarding has missed some of these in past versions.
DisableForwarding yes
AllowAgentForwarding no
AllowTcpForwarding no
AllowStreamLocalForwarding no
X11Forwarding no
PermitTunnel no

# Keep this off: compression can leak session contents through packet sizes.
Compression no

# Drop a connection after about 10 minutes without a response from the client.
ClientAliveInterval 300
ClientAliveCountMax 2

# Log refused keys too: the fingerprint for an unknown key of an accepted type,
# or the algorithm for any other type.
LogLevel VERBOSE
EOF
  if [[ $changed == y ]]; then
    if ! sshd -t; then
      rm -f "$new"
      for file in "$old" "$new"; do
        [[ -f $file.replaced ]] && mv -f "$file.replaced" "$file"
      done
      die "sshd rejected the new configuration, so it was removed again"
    fi
    systemctl try-reload-or-restart ssh
  fi
  rm -f "$old.replaced" "$new.replaced"
  # My old key cannot log in any more, so it goes.
  for user in "${KEY_USERS[@]}"; do
    ak=$(getent passwd "$user" | cut -d: -f6)/.ssh/authorized_keys
    if grep -qxF "$OLD_SSH_KEY" "$ak"; then
      kept=$(grep -vxF "$OLD_SSH_KEY" "$ak" || true)
      printf '%s\n' "$kept" >"$ak"
      echo "removed my old key from $user"
    fi
  done
  echo "Every new SSH login needs OpenSSH 10.6 or newer and two keys. The host key to expect:"
  ssh-keygen -lf /etc/ssh/ssh_host_mldsa44_ed25519_key.pub
}

# nft_ports LIST: the space-separated ports as an nft port match, a set when
# there is more than one.
nft_ports() {
  if [[ $1 == *' '* ]]; then printf '{ %s }' "${1// /, }"; else printf '%s' "$1"; fi
}

# The ruleset for the answers gathered up front, on stdout.
firewall_ruleset() {
  cat <<'EOF'
#!/usr/sbin/nft -f
# Managed by debian-setup; local edits are overwritten on the next run.

flush ruleset

table inet filter {
EOF
  if [[ $FIREWALL_SSH == y ]]; then
    cat <<'EOF'
	# New SSH connections per source address, refreshed on every attempt.
	set ssh_ratelimit {
		type ipv4_addr
		flags dynamic
		timeout 60s
	}
	set ssh_ratelimit6 {
		type ipv6_addr
		flags dynamic
		timeout 60s
	}

EOF
  fi
  cat <<'EOF'
	chain input {
		type filter hook input priority filter; policy drop;

		ct state vmap { established : accept, related : accept, invalid : drop }
		iifname "lo" accept

		ip protocol icmp accept
		meta l4proto ipv6-icmp accept

EOF
  if [[ -n $FIREWALL_TCP_PORTS ]]; then
    printf '\t\ttcp dport %s ct state new accept\n' "$(nft_ports "$FIREWALL_TCP_PORTS")"
  fi
  if [[ -n $FIREWALL_UDP_PORTS ]]; then
    printf '\t\tudp dport %s accept\n' "$(nft_ports "$FIREWALL_UDP_PORTS")"
  fi
  if [[ $FIREWALL_SSH == y ]]; then
    cat <<'EOF'
		tcp dport 22 ct state new update @ssh_ratelimit { ip saddr limit rate 3/minute } accept
		tcp dport 22 ct state new update @ssh_ratelimit6 { ip6 saddr limit rate 3/minute } accept
EOF
  fi
  cat <<'EOF'
	}

	chain forward {
		type filter hook forward priority filter; policy drop;
	}

	chain output {
		type filter hook output priority filter; policy accept;
	}
}
EOF
}

step_firewall() {
  local changed=n
  log "Configuring the nftables firewall"
  apt-get install -y nftables
  # Loaded at boot before disable-modules.service locks module loading, so the
  # ruleset can still be reloaded afterwards.
  install_file /etc/modules-load.d/firewall.conf 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
nf_tables
nf_conntrack
nft_ct
nft_limit
EOF
  firewall_ruleset | install_file /etc/nftables.conf 0755 && changed=y
  systemctl enable --now nftables
  if [[ $changed == y ]]; then
    systemctl reload nftables
  fi
}

step_bootline() {
  local params='mitigations=auto lockdown=confidentiality randomize_kstack_offset=on init_on_alloc=1 slab_nomerge apparmor=1 page_alloc.shuffle=1 debugfs=off'
  log "Hardening the kernel command line"
  # The legacy vsyscall page only exists on x86-64.
  [[ $(uname -m) == x86_64 ]] && params+=' vsyscall=none'
  grub_cmdline 00-baseline "$params"
}

step_unattended_upgrades() {
  log "Configuring unattended upgrades"
  install_file /etc/apt/apt.conf.d/20auto-upgrades 0644 <<'EOF' || true
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOF
  {
    cat <<'EOF'
// Managed by debian-setup; local edits are overwritten on the next run.
// Every source apt knows: Debian, its backports (OpenSSH comes from there) and
// repositories from outside Debian, those added later included.
Unattended-Upgrade::Origins-Pattern {
        "origin=*";
};
EOF
    if [[ $AUTO_REBOOT == y ]]; then
      cat <<'EOF'

Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-WithUsers "true";
Unattended-Upgrade::Automatic-Reboot-Time "03:00";
EOF
    fi
    if [[ $ENABLE_MAIL == y ]]; then
      cat <<EOF

Unattended-Upgrade::Mail "$MAIL_TO";
Unattended-Upgrade::MailReport "only-on-error";
EOF
    fi
  } | install_file /etc/apt/apt.conf.d/52unattended-upgrades-local 0644 || true
  systemctl enable --now apt-daily.timer apt-daily-upgrade.timer
  # needrestart's apt hook restarts the services that use an upgraded library,
  # so an openssl fix takes effect without the reboot only kernel and libc
  # updates trigger. 'a' restarts without asking, also in unattended runs.
  install_file /etc/needrestart/conf.d/50-debian-setup.conf 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
$nrconf{restart} = 'a';
EOF
}

step_sysctl() {
  log "Configuring sysctl"
  # sysctl.d applies files in order and later ones win, so a higher-numbered
  # file can override this baseline.
  install_file /etc/sysctl.d/00-baseline.conf 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
# kernel.modules_disabled=1 is set via systemd unit
net.ipv4.tcp_ecn=1
net.ipv4.tcp_ecn_fallback=1
net.ipv4.tcp_congestion_control=bbr
net.core.default_qdisc=fq
kernel.kptr_restrict=2
kernel.dmesg_restrict=1
net.core.bpf_jit_harden=2
kernel.yama.ptrace_scope=3
kernel.kexec_load_disabled=1
#kernel.unprivileged_userns_clone=0
#user.max_user_namespaces=0
net.ipv4.tcp_mtu_probing=1
net.ipv4.tcp_timestamps=1
kernel.randomize_va_space=2
dev.tty.ldisc_autoload=0
dev.tty.legacy_tiocsti=0
net.ipv4.tcp_rfc1337=1
kernel.perf_event_paranoid=3
vm.unprivileged_userfaultfd=0
kernel.sysrq=4
fs.suid_dumpable=0
kernel.unprivileged_bpf_disabled=1
fs.protected_fifos=2
fs.protected_hardlinks=1
fs.protected_regular=2
fs.protected_symlinks=1
# https://gitlab.tails.boum.org/tails/tails/-/blob/master/config/chroot_local-includes/etc/sysctl.d/mmap_aslr.conf
# These settings are set to the maximum supported value in order to improve ASLR effectiveness for mmap, at the cost of increased address-space fragmentation.
vm.mmap_rnd_bits=32
vm.mmap_rnd_compat_bits=16
# Uncomment the next two lines to enable Spoof protection (reverse-path filter)
# Turn on Source Address Verification in all interfaces to
# prevent some spoofing attacks
net.ipv4.conf.default.rp_filter=2
net.ipv4.conf.all.rp_filter=2
net.ipv4.tcp_syncookies=1
net.ipv4.conf.all.accept_redirects=0
net.ipv4.conf.default.accept_redirects=0
net.ipv4.conf.all.secure_redirects=0
net.ipv4.conf.default.secure_redirects=0
net.ipv6.conf.all.accept_redirects=0
net.ipv6.conf.default.accept_redirects=0
net.ipv4.conf.all.send_redirects=0
net.ipv4.conf.default.send_redirects=0
net.ipv4.conf.all.accept_source_route=0
net.ipv6.conf.all.accept_source_route=-1
net.ipv4.conf.default.accept_source_route=0
net.ipv6.conf.default.accept_source_route=-1
net.ipv4.conf.all.log_martians=0
net.ipv4.conf.default.log_martians=0
net.ipv4.icmp_echo_ignore_broadcasts=1
EOF
  # Loaded at boot before disable-modules.service locks module loading, so the
  # bbr and fq sysctls above keep working.
  install_file /etc/modules-load.d/network-performance.conf 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
tcp_bbr
sch_fq
EOF
  sysctl --system >/dev/null || warn "some sysctl settings could not be applied (expected inside a container)"
}

step_disable_modules() {
  log "Installing the kernel module loading lock"
  install_file /usr/local/sbin/disable-modules.sh 0755 <<'EOF' || true
#!/bin/bash
# Managed by debian-setup; local edits are overwritten on the next run.
set -euo pipefail
/usr/sbin/sysctl -w kernel.modules_disabled=1
EOF
  if install_file /etc/systemd/system/disable-modules.service 0644 <<'EOF'
# Managed by debian-setup; local edits are overwritten on the next run.
[Unit]
Description=Disable Kernel Module Loading
After=multi-user.target

[Service]
Type=oneshot
ExecStartPre=/bin/sleep 180
ExecStart=/usr/local/sbin/disable-modules.sh

[Install]
WantedBy=multi-user.target
EOF
  then
    systemctl daemon-reload
  fi
  # Enabled for the next boot only: locking modules on the running system
  # would get in the way of anything else being installed today.
  systemctl enable disable-modules.service
}

step_journald() {
  log "Configuring journald retention"
  if install_file /etc/systemd/journald.conf.d/10-retention.conf 0644 <<EOF
# Managed by debian-setup; local edits are overwritten on the next run.
[Journal]
Storage=persistent
SplitMode=uid
SystemMaxUse=$JOURNAL_MAX_USE
SystemMaxFiles=2000
MaxRetentionSec=$JOURNAL_RETENTION
EOF
  then
    systemctl restart systemd-journald
  fi
}

step_fim() {
  local init_db=n rules_changed=n space_action=syslog mail_acct=root verify_email=yes
  log "Configuring file integrity monitoring"
  # auditd refuses dir= rules for directories that do not exist, and the AIDE
  # baseline should include them from the start.
  install -d -m 0700 /root/.ssh
  install -d -m 0755 /var/spool/cron
  # systemd-cron replaces cron and runs the cron.weekly debsums job from a timer.
  # aide-common recommends a mail client, and without outgoing mail set up
  # that pulls in a full MTA (exim4, listening on localhost) that nothing
  # here uses; with mail, step_mail has installed msmtp-mta and bsd-mailx.
  local recommends=()
  [[ $ENABLE_MAIL == y ]] || recommends=(--no-install-recommends)
  apt-get install -y "${recommends[@]}" debsums aide aide-common auditd systemd-cron
  systemctl enable --now cron.target
  if [[ $ENABLE_MAIL == y ]]; then
    # cron mails the output of its jobs (the weekly debsums check) as the
    # user _cron-failure, who must be able to read /etc/msmtprc, and to the
    # MAILTO of /etc/crontab, which puts the real address in the To header
    # (see step_mail).
    if getent passwd _cron-failure >/dev/null && [[ " $(id -nG _cron-failure) " != *" msmtp "* ]]; then
      usermod -aG msmtp _cron-failure
      echo "added _cron-failure to the msmtp group"
    fi
    # The daily AIDE check runs as _aide from a systemd timer and, run that
    # way, only mails through s-nail to an MTA on localhost, which msmtp is
    # not; it warns and sends nothing. MAILCMD is its hook for another mail
    # command: mail(1), which needs _aide to read /etc/msmtprc as well.
    if getent passwd _aide >/dev/null && [[ " $(id -nG _aide) " != *" msmtp "* ]]; then
      usermod -aG msmtp _aide
      echo "added _aide to the msmtp group"
    fi
    if [[ $(grep -E '^MAILCMD=' /etc/default/aide) != 'MAILCMD=mail' ]]; then
      sed -i '/^MAILCMD=/d' /etc/default/aide
      echo 'MAILCMD=mail' >>/etc/default/aide
      echo "set MAILCMD=mail in /etc/default/aide"
    fi
    if [[ -f /etc/crontab && $(grep -E '^MAILTO=' /etc/crontab) != "MAILTO=$MAIL_TO" ]]; then
      sed -i '/^MAILTO=/d' /etc/crontab
      if grep -q '^PATH=' /etc/crontab; then
        sed -i "/^PATH=/a MAILTO=$MAIL_TO" /etc/crontab
      else
        sed -i "1i MAILTO=$MAIL_TO" /etc/crontab
      fi
      echo "set MAILTO in /etc/crontab"
      systemctl daemon-reload
    fi
  fi
  # Debian's aide.conf includes the files in aide.conf.d whose names match
  # ^[a-zA-Z0-9_-]+$ and runs the executable ones, hence no extension.
  if install_file /etc/aide/aide.conf.d/99_local_fim 0644 <<'EOF'
# Managed by debian-setup; local edits are overwritten on the next run.
# Local File Integrity Monitoring rules
#
# Debian's aide-common package already supplies extensive Debian-aware
# rules. These rules add stronger coverage for locally managed software,
# administrator SSH configuration, and other local content.
#
# X includes supported extended security metadata such as ACLs, xattrs,
# filesystem attributes, SELinux labels (when applicable), and capabilities.
#
# A single SHA-512 hash is sufficient here and avoids calculating every
# hash algorithm in AIDE's H/Checksums group.

LocalFIM = p+ftype+i+l+n+u+g+s+b+m+c+sha512+X


# Locally installed software and administrator-managed binaries.
/usr/local LocalFIM


# Root SSH credentials and authorized keys.
/root/.ssh LocalFIM


# SSH credentials for normal users.
# This matches /home/<username>/.ssh and everything below it.
/home/[^/]+/\.ssh LocalFIM


# ----------------------------------------------------------------------
# OPTIONAL APPLICATION-SPECIFIC STATIC TREES
# ----------------------------------------------------------------------
#
# Add directories here ONLY if their contents are expected to remain
# unchanged between legitimate deployments.
#
# Examples:
#
# /opt/myapp/bin LocalFIM
# /opt/myapp/config LocalFIM
# /apps/scripts LocalFIM
#
# Do NOT blindly add database directories, logs, caches, uploads,
# PHP sessions, Redis data, MySQL data, or other frequently changing data.
#
# Examples that normally should NOT be added wholesale:
#
# /var/log
# /var/lib/mysql
# /var/lib/redis
# /tmp
# /run
EOF
  then
    if ! aide --config=/etc/aide/aide.conf --config-check; then
      rm -f /etc/aide/aide.conf.d/99_local_fim
      die "aide rejected the new rules, so they were removed again"
    fi
    init_db=y
  fi
  install_file /etc/audit/rules.d/40-fim.rules 0640 <<'EOF' && rules_changed=y
# Managed by debian-setup; local edits are overwritten on the next run.
# File Integrity Monitoring - auditd
#
# Record writes and metadata changes to security-sensitive areas.
#
# w = write operations
# a = attribute/metadata changes
#
# Watch rules (-w/-p) rather than -a exit,always ... -F dir= -F perm=: the
# kernel resolves the permission filter itself, while auditctl on arm64
# cannot map perm= to its syscall table and rejects the rule ("Error adding
# syscalls for perm filtering"), so the file watches never loaded there.

# ----------------------------------------------------------------------
# System configuration
# ----------------------------------------------------------------------

-w /etc -p wa -k fim_etc


# ----------------------------------------------------------------------
# Boot configuration and bootloader files
# ----------------------------------------------------------------------

-w /boot -p wa -k fim_boot


# ----------------------------------------------------------------------
# Locally installed executables, libraries, and administrator software
# ----------------------------------------------------------------------

-w /usr/local -p wa -k fim_usrlocal


# ----------------------------------------------------------------------
# Cron user crontabs
# ----------------------------------------------------------------------

-w /var/spool/cron -p wa -k fim_cron


# ----------------------------------------------------------------------
# Root SSH keys and authorized_keys
# ----------------------------------------------------------------------

-w /root/.ssh -p wa -k fim_rootssh


# ----------------------------------------------------------------------
# AIDE reference database
# ----------------------------------------------------------------------

-w /var/lib/aide/aide.db -p wa -k fim_aidedb
EOF
  install_file /etc/audit/rules.d/50-events.rules 0640 <<'EOF' && rules_changed=y
# Managed by debian-setup; local edits are overwritten on the next run.
# Security events - auditd
#
# The file watches live in 40-fim.rules. These rules record the events that
# matter on a server: privilege use, module loading, mounts, tracing and
# clock changes. Where noted they are limited to logged-in users: auid, the
# login uid, is set by sshd and login and inherited by sudo and su, while
# daemons, timers and unattended-upgrades run with it unset, so they add
# nothing to the log.

# Any use of the 32-bit syscall ABI, which nothing on these servers needs.
-a always,exit -F arch=b32 -S all -F key=abi32

# Kernel module loading and unloading, possible only during the three minutes
# after boot before disable-modules.service locks it.
-a always,exit -F arch=b64 -S init_module,finit_module,delete_module -F key=modules

# Every command run as root by a logged-in user (sudo, su, root shells).
-a always,exit -F arch=b64 -S execve -F euid=0 -F auid>=1000 -F auid!=unset -F key=rootcmd

# Privilege changes by logged-in users.
-a always,exit -F arch=b64 -S setuid,setreuid,setresuid,setfsuid,setgid,setregid,setresgid,setfsgid -F auid>=1000 -F auid!=unset -F key=privchange

# Mounts by logged-in users.
-a always,exit -F arch=b64 -S mount,umount2,fsmount,move_mount,mount_setattr -F auid>=1000 -F auid!=unset -F key=mount

# ptrace, which kernel.yama.ptrace_scope=3 denies, so any attempt is suspect.
-a always,exit -F arch=b64 -S ptrace -F key=ptrace

# Clock changes. systemd-timesyncd adjusts the clock all day with adjtimex
# and clock_adjtime, so those two are only recorded for logged-in users.
-a always,exit -F arch=b64 -S settimeofday,clock_settime -F key=time
-a always,exit -F arch=b64 -S adjtimex,clock_adjtime -F auid>=1000 -F auid!=unset -F key=time
EOF
  install_file /etc/audit/rules.d/99-finalize.rules 0640 <<'EOF' && rules_changed=y
# Managed by debian-setup; local edits are overwritten on the next run.
# Make the audit rules immutable until the next boot, as
# disable-modules.service does for kernel modules. augenrules then refuses
# to load changed rules, which setup.sh reports instead of failing.
-e 2
EOF
  if [[ $rules_changed == y ]]; then
    if [[ $(auditctl -s 2>/dev/null | awk '$1 == "enabled" { print $2 }') == 2 ]]; then
      warn "the audit rules are immutable until reboot, so the changed rules were neither checked nor loaded; they load at the next boot"
    # augenrules merges rules.d into /etc/audit/audit.rules and loads it with
    # auditctl, whose exit status is the only syntax check there is. Rules
    # that do not load would also stop auditd from starting at boot.
    elif ! augenrules --load; then
      rm -f /etc/audit/rules.d/{40-fim,50-events,99-finalize}.rules
      augenrules --load || true
      die "auditd could not load the new rules, so they were removed again"
    fi
  fi
  # Debian's auditd.conf with larger logs and the disk space actions changed:
  # mail (or log) at 10 % free, and at 5 % free or on a full disk drop the
  # oldest audit log rather than stop writing (SUSPEND) or halt the server.
  # With mail, auditd writes its warning to the real address (its To header
  # is the account as given, see step_mail). verify_email would then look the
  # domain up in DNS when auditd starts, early in boot, and fail without it.
  if [[ $ENABLE_MAIL == y ]]; then
    space_action=email
    mail_acct=$MAIL_TO
    verify_email=no
  fi
  if install_file /etc/audit/auditd.conf 0640 <<EOF
# Managed by debian-setup; local edits are overwritten on the next run.
local_events = yes
write_logs = yes
log_file = /var/log/audit/audit.log
log_group = adm
log_format = ENRICHED
flush = INCREMENTAL_ASYNC
freq = 50
max_log_file = 50
num_logs = 10
priority_boost = 4
name_format = NONE
max_log_file_action = ROTATE
space_left = 10%
space_left_action = $space_action
verify_email = $verify_email
action_mail_acct = $mail_acct
admin_space_left = 5%
admin_space_left_action = rotate
disk_full_action = rotate
disk_error_action = syslog
use_libwrap = yes
tcp_listen_queue = 5
tcp_max_per_addr = 1
tcp_client_max_idle = 0
transport = TCP
krb5_principal = auditd
distribute_network = no
q_depth = 2000
overflow_action = SYSLOG
max_restarts = 10
plugin_dir = /etc/audit/plugins.d
end_of_event_timeout = 2
EOF
  then
    auditctl --signal reconfigure || warn "auditd did not reload its configuration"
  fi
  install_file /etc/default/debsums 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
# Defaults for debsums cron jobs
# sourced by the debsums cron scripts

#
# This is a POSIX shell fragment
#

# Perform Debian package checksum verification weekly.
CRON_CHECK=weekly
EOF
  # audit_backlog_limit: the kernel queues audit records from boot until
  # auditd starts, and the default queue of 64 overflows ("kauditd hold queue
  # overflow"), losing the first events of every boot.
  grub_cmdline 00-audit 'audit=1 audit_backlog_limit=8192'
  # Last, so the baseline includes the files written above. Only when the
  # database is missing or the rules changed: re-running the script must not
  # silently re-baseline a server.
  if [[ $init_db == y || ! -f /var/lib/aide/aide.db ]]; then
    log "Initialising the AIDE database (this walks the whole filesystem)"
    aideinit -y -f
  fi
}

step_coredumps() {
  log "Disabling core dumps"
  # Debian's systemd sets kernel.core_pattern=core, so the kernel writes a core
  # file into the crashing process's working directory whenever its core limit
  # allows. The limits below stop that for everyone but root, who can raise
  # them; piping the dump to /bin/false stops it for root too. Named to sort
  # after the 50-coredump.conf that systemd-coredump ships if it is ever
  # installed, while leaving room above it for a local override.
  install_file /etc/sysctl.d/60-coredump.conf 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
kernel.core_pattern=|/bin/false
EOF
  sysctl -q -p /etc/sysctl.d/60-coredump.conf || warn "kernel.core_pattern could not be applied (expected inside a container)"
  # systemd-coredump is not installed here; this keeps it from storing anything
  # if it is added later and a local override points core_pattern back at it.
  install_file /etc/systemd/coredump.conf.d/10-disable.conf 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
[Coredump]
Storage=none
ProcessSizeMax=0
EOF
  # For login sessions. Wildcard limits do not apply to root, hence both lines.
  install_file /etc/security/limits.d/10-core.conf 0644 <<'EOF' || true
# Managed by debian-setup; local edits are overwritten on the next run.
*    hard core 0
root hard core 0
EOF
  # For services.
  if install_file /etc/systemd/system.conf.d/10-core.conf 0644 <<'EOF'
# Managed by debian-setup; local edits are overwritten on the next run.
[Manager]
DefaultLimitCORE=0
EOF
  then
    systemctl daemon-reexec
  fi
}

finish() {
  log "Done"
  if [[ -f /run/reboot-required ]]; then
    warn "a reboot is required to finish applying updates"
  fi
  if [[ ${BOOTLINE_CHANGED:-n} == y ]]; then
    warn "a reboot is required to apply the new kernel command line"
  fi
}

main() {
  log "debian-setup v$VERSION"
  preflight
  gather_answers
  step_packages
  step_timesync
  if [[ $ENABLE_MAIL == y ]]; then
    step_mail
    step_disk_alert
  fi
  if [[ $INSTALL_COMET == y ]]; then
    step_comet
  fi
  step_ssh_keys
  if [[ $APPLY_SSHD == y ]]; then
    step_openssh
    step_sshd
  else
    warn "skipped the sshd hardening"
  fi
  if [[ $INSTALL_FIREWALL == y ]]; then
    step_firewall
  fi
  if [[ $HARDEN_BOOTLINE == y ]]; then
    step_bootline
  fi
  step_unattended_upgrades
  step_sysctl
  step_disable_modules
  step_journald
  step_coredumps
  if [[ $ENABLE_FIM == y ]]; then
    step_fim
  fi
  finish
}

# When piped into bash, stdin is the script itself. Point main at the terminal
# so the prompts (and anything else that reads stdin, such as apt) work. A
# non-interactive run has no prompts and needs no terminal.
if [[ $NONINTERACTIVE == y ]]; then
  main "$@" </dev/null
elif ! { : </dev/tty; } 2>/dev/null; then
  die "no terminal available, run this from an interactive shell or set DEBIAN_SETUP_NONINTERACTIVE=1 with the answers"
else
  main "$@" </dev/tty
fi
