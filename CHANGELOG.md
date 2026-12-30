# Changelog

Notable changes to setup.sh and to the install URL, newest first, in the
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) format. Versions
follow semantic versioning: major when a re-run changes an existing server in
a way that needs attention, minor for new steps and options, patch for fixes.
release.sh turns the Unreleased section into the next version.

## [Unreleased]

## [2.0.1] - 2026-12-29

### Changed
- A login has 60 seconds to finish instead of 30. Two keys can mean the PIN and
  the touch of a YubiKey and then a passphrase, and my first login with 2.0.0
  ran out of time.

## [2.0.0] - 2026-12-29

### Added
- apt asks `/usr/local/sbin/check-openssh-update` before it installs a new
  OpenSSH. A version that refuses the sshd configuration of the server is not
  installed. Otherwise an unattended update could leave a server without sshd,
  as 10.6 would have with the GSSAPI line of the old baseline.

### Changed
- Every SSH login needs two different keys now, an ECDSA P-384 key and an
  ML-DSA-44 key, and OpenSSH 10.6 or newer on both sides. sshd is configured in
  `/etc/ssh/sshd_config.d/01-hardening.conf` (post-quantum key exchange and
  host key only, AES-256-GCM only, no forwarding), with
  `/etc/pam.d/sshd-two-keys` and `/usr/local/sbin/ssh-require-both` checking
  that one key of each kind was used. OpenSSH comes from trixie-backports.
  A re-run on an existing server replaces `99-hardening.conf`, after which
  Ed25519, RSA and FIDO2 keys no longer get in and clients see a new host key.
- My three new keys are the default instead of my old security key, which a
  re-run removes from the chosen users. `SSH_KEY` takes one key per line and
  accepts only the two key types above, at least one of each.
- unattended-upgrades installs the updates of every apt source, not only of
  Debian's own, so nginx, Docker and others stay current too.

### Fixed
- With OpenSSH 10.6 the firewall question was skipped with "no SSH port found":
  `sshd -T` prints `Port 22` there, not `port 22` as before.

### Removed
- The questions `RESTRICT_SSH` and `SSH_TCP_FORWARDING`: logins are always
  restricted to the `ssh-users` group and there is no port forwarding. The
  variables are ignored when they are still set.

## [1.4.1] - 2026-09-30

### Fixed
- With outgoing mail, reports to root now carry the real address in the To
  header. msmtp only rewrites the envelope recipient, and a strict smarthost
  (AWS SES) refuses a message whose To header is the bare word `root`
  ("Missing final '@domain'"), so the daily AIDE report, unattended-upgrades
  errors and cron output never arrived there. `/etc/mail.rc` gets
  `alias root <address>` for everything that uses mail(1),
  unattended-upgrades and auditd (`action_mail_acct`, with `verify_email`
  off so auditd does not need DNS at boot) are configured with the address,
  and `/etc/crontab` gets `MAILTO`.
- cron's mail is sent by the user `_cron-failure`, who could not read
  `/etc/msmtprc` (root:msmtp 0640), so the weekly debsums result was never
  mailed with any smarthost. The user is now in the `msmtp` group.
- The daily AIDE report was never mailed either: run from its systemd timer
  as `_aide`, Debian 13's daily check only mails through s-nail to an MTA on
  localhost and otherwise logs a warning. `/etc/default/aide` now sets
  `MAILCMD=mail` and `_aide` is in the `msmtp` group. A server where mail
  was set up earlier starts receiving the daily report after a re-run,
  every day unless `QUIETREPORTS=yes` is set in `/etc/default/aide`.

## [1.4.0] - 2026-09-30

### Added
- Non-interactive runs: `DEBIAN_SETUP_<NAME>` environment variables answer
  the questions without a prompt, and `DEBIAN_SETUP_NONINTERACTIVE=1` runs
  without a terminal, stopping with the variable's name when an answer is
  missing or rejected. For image builds and remote commands; the prompts are
  unchanged when nothing is set.

### Changed
- File integrity monitoring adds `audit_backlog_limit=8192` to the kernel
  command line next to `audit=1`, so the audit records of early boot are
  kept until auditd starts instead of overflowing the default queue of 64.
  A re-run rewrites `/etc/default/grub.d/00-audit.cfg` and asks for a
  reboot.
- Without outgoing mail, the file integrity packages are installed without
  their recommended packages: `aide-common` recommends a mail client, which
  pulled in exim4 listening on localhost. A server set up with an earlier
  version keeps exim4 until it is removed by hand
  (`apt purge exim4-base exim4-config exim4-daemon-light bsd-mailx`).

### Fixed
- The file watches in `40-fim.rules` are now `-w PATH -p wa -k KEY` rules
  instead of `-a always,exit -F arch=b64 -F dir=PATH -F perm=wa`. auditctl on
  arm64 rejects the latter ("Error adding syscalls for perm filtering"), so
  on an arm64 server the whole file integrity monitoring step stopped with
  "auditd could not load the new rules". Same events, both architectures.

## [1.3.0] - 2026-09-08

### Added
- Enabling the firewall on a server whose `/etc/nftables.conf` is neither the
  untouched nftables package default nor written by an earlier run now asks
  before overwriting it (default no, which skips the firewall step). The
  package default and this script's own file are replaced as before.

## [1.2.0] - 2026-09-08

### Added
- The firewall now asks whether to allow SSH in (default yes) and for
  additional TCP and UDP ports to allow in (default none): new connections to
  the TCP ports and all packets to the UDP ports are accepted. The defaults
  produce the same ruleset as before, so a re-run with them changes nothing on
  a server set up with the previous version.

## [1.1.1] - 2026-09-08

### Fixed
- Reject SSH keys incompatible with the hardening policy before installing
  them: accept Ed25519, security-key Ed25519 and RSA keys of at least 3072
  bits. Malformed keys and certificates are rejected with an explanation.
- Only offer the nftables firewall while sshd listens on port 22, the only
  port the ruleset permits. A custom Port or ListenAddress port now skips the
  firewall with a warning instead of locking you out.

## [1.1.0] - 2026-09-07

### Changed
- The SSH key to install is now a prompt. Enter keeps my key, so a re-run on
  a server set up with an earlier version changes nothing there; any other
  key is checked with ssh-keygen before the run starts. The script now needs
  openssh-client, which every standard install and every server running sshd
  already has.

## [1.0.1] - 2026-09-07

### Fixed
- Core dumps are now off at the kernel level too: `kernel.core_pattern` is
  piped to `/bin/false`. Before, the hard core limit of 0 stopped everyone
  but root, and the `Storage=none` setting only applies to systemd-coredump,
  which a stock Debian 13 install does not have.

## [1.0.0] - 2026-09-07

### Added
- setup.sh, the baseline for my Debian 13 servers: package set and full
  upgrade, time sync, optional outgoing mail through msmtp with a daily disk
  space alert, optional Comet Backup, my SSH key for chosen users, sshd
  hardening with an optional ssh-users group, optional nftables firewall,
  optional kernel command line hardening, unattended upgrades with
  needrestart, sysctl baseline, module loading locked after boot, journald
  retention, core dumps disabled, optional file integrity monitoring with
  AIDE, auditd and debsums. It prints its version when it starts.
- https://get.chriselkins.io/setup.sh, the install URL: CloudFront in front
  of GitHub, serving setup.sh from the commit of the signed release tag pinned
  by release.sh (infra/cloudfront.yaml).
- release.sh and the release skill: changelog, version, signed commit and
  tag, push, pin.

### Removed
- apt-transport-https from the package set; on Debian 13 it is a transitional
  package.
