# debian-setup

Baseline provisioning for my Debian 13 servers. One script that is safe to run
on a fresh install and again at any time to bring a server up to the current
baseline.

## Usage

As root on the server:

    wget -nv -O - https://get.chriselkins.io/setup.sh | bash

That serves `setup.sh` from the latest signed release tag, pinned by commit
hash (see [Releases](#releases)). To run the tip of `main` instead:

    wget -nv -O - https://raw.githubusercontent.com/chriselkins/debian-setup/main/setup.sh | bash

It asks a few questions up front and then runs unattended:

- whether to download and install Comet Backup (the package then asks for the Comet
  username, password and server URL)
- the SSH public keys to install, one per line until an empty one (Enter keeps
  mine; ECDSA P-384 and ML-DSA-44, at least one of each, because every login
  needs both) and which users get them (defaults to the regular users on the box)
- whether to enable the nftables firewall (default no; only offered while sshd
  listens on port 22, the only port its SSH rule permits), and if so whether
  to overwrite an `/etc/nftables.conf` that is neither the package default nor
  from an earlier run (default no, which skips the firewall), whether to allow
  SSH in (default yes) and which additional TCP and UDP ports to allow in
  (default none)
- whether to harden the kernel command line (default no)
- whether unattended-upgrades may reboot automatically at 03:00
- journald `SystemMaxUse` and `MaxRetentionSec` (defaults 16G and 30day)
- whether to enable file integrity monitoring (default no)
- whether to set up outgoing mail (default yes), and if so where root's mail
  goes, the SMTP smarthost, port (default 465), username, password and the
  From address

## Non-interactive runs

Every question has a name, and an environment variable `DEBIAN_SETUP_<NAME>`
answers it without a prompt; an empty value keeps the default. With
`DEBIAN_SETUP_NONINTERACTIVE=1` the script needs no terminal at all (an
image build, cloud-init, a remote command): every question that comes up
must have its variable, and a missing or rejected answer stops the run with
a message naming the variable instead of asking again.

    DEBIAN_SETUP_NONINTERACTIVE=1 \
    DEBIAN_SETUP_INSTALL_COMET=n DEBIAN_SETUP_SSH_KEY= DEBIAN_SETUP_KEY_USERS=admin \
    DEBIAN_SETUP_INSTALL_FIREWALL=n DEBIAN_SETUP_HARDEN_BOOTLINE=y \
    DEBIAN_SETUP_AUTO_REBOOT=n DEBIAN_SETUP_JOURNAL_MAX_USE=4G \
    DEBIAN_SETUP_JOURNAL_RETENTION= DEBIAN_SETUP_ENABLE_FIM=y \
    DEBIAN_SETUP_ENABLE_MAIL=n bash setup.sh

The names, in the order the questions are asked: `INSTALL_COMET`, `SSH_KEY`
(one key per line), `KEY_USERS`, `APPLY_SSHD` (only asked when no non-root
user would hold the keys), `INSTALL_FIREWALL`,
`FIREWALL_OVERWRITE` (only with a hand-written `/etc/nftables.conf`),
`FIREWALL_SSH`, `FIREWALL_TCP_PORTS`, `FIREWALL_UDP_PORTS` (the three only
with the firewall), `HARDEN_BOOTLINE`, `AUTO_REBOOT`, `JOURNAL_MAX_USE`,
`JOURNAL_RETENTION`, `ENABLE_FIM`, `ENABLE_MAIL`, and with mail `MAIL_TO`,
`MAIL_HOST`, `MAIL_PORT`, `MAIL_USER`, `MAIL_PASSWORD` (only with a user),
`MAIL_FROM`. `CONTINUE_ANYWAY` answers the warning on a release other than
Debian 13. Yes/no answers are `y` or `n`. Keep `DEBIAN_SETUP_MAIL_PASSWORD`
out of shell history and logs: read it from a secret store into the
environment of the one command.

## Logging in afterwards

Every SSH login needs OpenSSH 10.6 or newer on both sides and two different
keys: an ECDSA P-384 key, made inside a YubiKey, and an ML-DSA-44 key. Neither
gets in alone, and neither do two keys of the same kind. The server shows only
its ML-DSA host key, so a client that knows an older host key of that server
says that it has changed; the script prints the fingerprint to compare it with.
An entry in `~/.ssh/config` lists the keys, and a YubiKey that is not plugged
in is passed over:

    PKCS11Provider /opt/homebrew/lib/libykcs11.dylib
    IdentityFile ~/.ssh/id_p384.pub
    IdentityFile ~/.ssh/id_p384_2.pub
    IdentityFile ~/.ssh/id_xinix_mldsa
    IdentitiesOnly yes

Running the script does not end SSH sessions that are open, so log in from a
second terminal before closing the first one.

## What it does

1. `apt-get update`, installs the baseline package set, then `apt-get full-upgrade`.
2. Enables `systemd-timesyncd`.
3. Optionally sets up outgoing mail: installs msmtp-mta and bsd-mailx, writes
   `/etc/msmtprc` (root:msmtp 0640, TLS with the smarthost certificate verified
   against the system CA store) and `/etc/aliases` (root and everything else
   local go to the given address), disables the unneeded `msmtpd` listener and
   sends a test mail. So that the reports reach a strict smarthost (AWS SES
   refuses a To header that only says `root`), `/etc/mail.rc` gets
   `alias root <address>`, and unattended-upgrades, auditd and cron
   (`MAILTO` in `/etc/crontab`) are given the address; the users that send
   the AIDE and cron reports (`_aide`, `_cron-failure`) join the `msmtp`
   group and AIDE's daily check is told to use mail(1). Also installs
   `/usr/local/sbin/check-disk-space` with a
   daily timer that mails root when a local filesystem is 90% full or more.
   msmtp has no queue: a message is sent immediately or fails with a syslog
   entry from `msmtp`.
4. Optionally downloads the Comet Backup client and installs it with apt.
5. Adds the SSH keys to `~/.ssh/authorized_keys` for the chosen users.
6. Hardens sshd. Installs OpenSSH 10.6 or newer from trixie-backports, which it
   adds as an apt source if no other file has it, and creates the ML-DSA host
   key. `/etc/ssh/sshd_config.d/01-hardening.conf` allows only post-quantum key
   exchange, AES-256-GCM, the ML-DSA host key and logins with two keys, for the
   members of the system group `ssh-users` (everyone who holds or receives the
   keys is added to it): no root login, no passwords, no forwarding of any
   kind, at most three unfinished logins per address, `LogLevel VERBOSE` (logs
   the key fingerprints used), and sessions whose client stops answering are
   dropped after ten minutes. `/etc/pam.d/sshd-two-keys` and
   `/usr/local/sbin/ssh-require-both` make sure that one key of each kind was
   used. The `99-hardening.conf` of versions up to 1.4.1 and my old key are
   removed. If sshd refuses the new file, the old one is put back and the run
   stops. Settings that only one server needs go in a drop-in of their own with
   the prefix `00-`: sshd keeps the first value it reads, and a re-run leaves
   that file alone. Because updates install themselves, apt asks
   `/usr/local/sbin/check-openssh-update` before it installs another OpenSSH: a
   version that refuses this configuration stays out, with an error that says
   so, instead of leaving the server without sshd. If no non-root user holds
   the keys this step warns and is skipped unless confirmed, so I cannot lock
   myself out.
7. Optionally installs nftables with `/etc/nftables.conf`: input and forward
   drop by default; established and related traffic, loopback, ICMP and ICMPv6
   are accepted, as are new connections to the chosen TCP ports and packets to
   the chosen UDP ports, and new SSH connections, when allowed, are rate
   limited to 3 per minute per source address. An existing `/etc/nftables.conf`
   that is neither the untouched package default nor from an earlier run is
   only replaced when confirmed up front; otherwise the step is skipped.
   `/etc/modules-load.d/firewall.conf` loads the nftables modules at boot so
   the ruleset can be reloaded after module loading is locked.
8. Optionally installs `/etc/default/grub.d/00-baseline.cfg`, which appends
   `mitigations=auto lockdown=confidentiality randomize_kstack_offset=on
   init_on_alloc=1 slab_nomerge apparmor=1 page_alloc.shuffle=1 debugfs=off`
   (plus `vsyscall=none` on x86-64) to `GRUB_CMDLINE_LINUX`, and runs
   `update-grub`. Takes effect from the next reboot.
9. Enables unattended-upgrades for every apt source, repositories from outside
   Debian (nginx, Docker) included, with
   `/etc/apt/apt.conf.d/52unattended-upgrades-local`, and with error reports
   mailed to root when mail is set up. A package that should wait for me goes
   into `Unattended-Upgrade::Package-Blacklist` in a file of its own. Configures
   needrestart (`/etc/needrestart/conf.d/50-debian-setup.conf`) to restart
   services that use an upgraded library without asking, so a libssl fix does
   not wait for the next reboot.
10. Installs `/etc/sysctl.d/00-baseline.conf` (BBR and fq, kernel hardening such
   as restricted ptrace, kptr, dmesg, BPF and kexec, ASLR maximums, redirect and
   source-route hardening, protected fifos, regular files and links) and
   `/etc/modules-load.d/network-performance.conf` so `tcp_bbr` and `sch_fq` are
   loaded at boot.
11. Installs and enables `disable-modules.service`, which sets
   `kernel.modules_disabled=1` three minutes after each boot. It takes effect
   from the next reboot; module loading is left alone on the running system.
12. Installs `/etc/systemd/journald.conf.d/10-retention.conf`.
13. Disables core dumps: `kernel.core_pattern` piped to `/bin/false`
   (`/etc/sysctl.d/60-coredump.conf`), a hard core limit of 0 for login
   sessions (`/etc/security/limits.d/10-core.conf`) and for services
   (`DefaultLimitCORE=0`), and `Storage=none` for systemd-coredump in case
   it is ever installed.
14. Optionally sets up file integrity monitoring: installs AIDE, auditd,
   debsums and systemd-cron (which replaces cron and enables `cron.target`),
   makes sure `/root/.ssh` (0700) and `/var/spool/cron` (0755) exist for the
   audit watches, adds `/etc/aide/aide.conf.d/99_local_fim` (SHA-512 and
   extended attributes for `/usr/local`, `/root/.ssh` and every user's
   `.ssh`), loads `/etc/audit/rules.d/40-fim.rules` (writes and attribute
   changes under `/etc`, `/boot`, `/usr/local`, `/var/spool/cron`,
   `/root/.ssh` and to the AIDE database), `50-events.rules` (any 32-bit
   syscall, module loading, commands run as root by logged-in users,
   privilege changes, mounts, ptrace and clock changes; daemons and timers
   are excluded through the login uid) and `99-finalize.rules` (`-e 2`, the
   rules are immutable until reboot; a re-run that changes them warns and
   leaves them for the next boot). Replaces `/etc/audit/auditd.conf` with
   Debian's defaults except 50 MB x 10 logs, a mail (or syslog entry) at 10%
   free disk and dropping the oldest log at 5% free or on a full disk. Sets
   `CRON_CHECK=weekly` in `/etc/default/debsums`, and adds `audit=1
   audit_backlog_limit=8192` to the kernel command line through
   `/etc/default/grub.d/00-audit.cfg`, which takes effect from the next
   reboot (the larger queue keeps the events of early boot, before auditd
   starts). Without outgoing mail the packages are installed without their
   recommended mail client, which would otherwise bring an MTA along. The AIDE database is initialised when
   it is missing or the local rules changed, never on a plain re-run.

Managed files are only rewritten when their content changes, and the affected
service is reloaded when they are.

## Releases

`wget | bash` from `main` would make my GitHub account the trust anchor for
every server: whoever can push to it runs as root on the next install. So the
install URL does not follow `main`. `get.chriselkins.io` is a CloudFront
distribution in front of `raw.githubusercontent.com` whose CloudFront function
rewrites `/setup.sh` to the file at one pinned commit hash and answers every
other path itself. The pin lives in AWS (`infra/cloudfront.yaml`, stack
`debian-setup-get` in us-east-1, which also holds the ACM certificate and the
Route 53 records), and only `release.sh` moves it.

A release is one command, run on a clean checkout of `main` after the
changes are committed and their entries are written under Unreleased in
`CHANGELOG.md`:

    ./release.sh minor          # or major, patch, or an explicit X.Y.Z

It checks everything first (branch, tree, shellcheck, changelog, that gpg can
sign), then moves the Unreleased entries under the new version, sets
`VERSION` in `setup.sh`, makes a signed commit and a signed tag carrying the
entries, pushes both, deploys the stack with the tag's commit hash,
invalidates the cache and compares what the URL serves with
`git show vX.Y.Z:setup.sh`. Before deploying it re-checks that the tag has a
good signature from my key, by fingerprint, and is on GitHub. To serve an
earlier release again, or to finish a release whose deploy failed:

    ./release.sh pin v1.0.0

The `/release` skill in `.claude/skills/release` does the whole thing for me:
commits pending work, writes the changelog entries, picks the bump and runs
the script. What is being served shows in the response headers and at the
site root:

    curl -sI https://get.chriselkins.io/setup.sh | grep x-debian-setup

On GitHub, rulesets require signed commits on `main` and on `v*` tags and
block force pushes, tag updates and deletion. Nobody can bypass them, me
included; changing that means editing the ruleset. First-time setup of the
AWS side is one deploy with a commit hash, after which `release.sh` keeps the
other parameters as they are:

    aws cloudformation deploy --region us-east-1 --stack-name debian-setup-get \
      --template-file infra/cloudfront.yaml --parameter-overrides CommitSha=<full hash>
