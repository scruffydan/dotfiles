#!/usr/bin/env zsh
# Run with zsh -f tests/freebsd-updates.zsh. Never run real upgrades.
setopt err_exit no_unset
source "${0:A:h:h}/zsh/aliases"

fail() { print -u2 -- "$1"; exit 1; }
sysctl() { print 0; }
jls() { print -l jail1 jail2; }
sudo() {
  if [[ $1 == env ]]; then
    shift
    while [[ $1 == *=* ]]; do
      update_env+=("$1")
      shift
    done
  fi
  case "$*" in
    'pkg repositories -e -l') print -l -- "${enabled[@]}" ;;
    'jexec jail1 pkg repositories -e -l') print -l FreeBSD-base FreeBSD-ports ;;
    'jexec jail2 pkg repositories -e -l') print -l FreeBSD-ports custom-jail ;;
    'pkg query -a %o')
      [[ $mock_origins != error ]] || return 1
      print -r -- "$mock_origins" ;;
    'jexec jail1 pkg query -a %o'|'jexec jail2 pkg query -a %o') print ports-mgmt/pkg ;;
    'bastille list releases') print -l -- "${mock_releases[@]}" ;;
    'bastille list jails') print -l jail1 stopped unrelated ;;
    'pkg --rootdir '*' update -q -r FreeBSD-base-release-'*)
      [[ $scenario != refresh_error ]] ;;
    'pkg --rootdir '*' upgrade -nU -r FreeBSD-base-release-'*)
      [[ $scenario != unknown_plan ]] || return 0
      if [[ $scenario == pending ]]; then
        print 'The following 1 package(s) will be affected'
      else
        print -l 'Checking integrity... done' 'Your packages are up to date.'
        [[ $scenario != probe_error ]]
      fi ;;
    'awk '*'bin/freebsd-version') print 15.2-RELEASE ;;
    'awk '*'unrelated/fstab') print /usr/local/bastille/releases/14.4-RELEASE ;;
    'awk '*'fstab') print /usr/local/bastille/releases/15.2-RELEASE ;;
    'bastille config stopped get osrelease') print "$jail_version" ;;
    'bastille config jail1 get osrelease') print 15.2-RELEASE ;;
    'test -s '*/etc/ssl/cert.pem) [[ $scenario != empty_bundle ]] ;;
    'pkg --rootdir '*' query -e '*)
      case "$3" in
        */stopped/root) print -r -- "$stopped_packages"; [[ $scenario != query_error ]] ;;
        */unrelated/root) fail 'Queried a jail attached to a different release' ;;
        *) print -r -- "$base_packages" ;;
      esac ;;
    'pkg -o ABI_FILE=/usr/local/bastille/releases/15.1-RELEASE/usr/bin/uname config OSVERSION') print 1501000 ;;
    'pkg -o ABI_FILE=/usr/local/bastille/releases/15.2-RELEASE/usr/bin/uname config OSVERSION') print "$mock_osversion" ;;
    *) calls+=("$*"); [[ "$*" != "$fail_on" ]] ;;
  esac
}

typeset -a calls enabled update_env
fail_on=''
mock_origins=$'ports-mgmt/pkg\nsuperlogical/rex\nshells/zsh'
enabled=(FreeBSD-ports FreeBSD-ports-kmods FreeBSD-base rex custom-host)
if portup jail1 2>/dev/null; then fail 'Accepted a jail argument'; fi
(( $#calls == 0 )) || fail 'Started an upgrade despite an unexpected argument'

portup
[[ $calls[1] == 'pkg upgrade -r FreeBSD-ports -r FreeBSD-ports-kmods -r rex -r custom-host' ]] ||
  fail "Unexpected host repositories: $calls[1]"
[[ $calls[2] == 'pkg autoremove -y' &&
   $calls[3] == 'jexec jail1 pkg upgrade -r FreeBSD-ports' &&
   $calls[4] == 'jexec jail1 pkg autoremove -y' &&
   $calls[5] == 'jexec jail2 pkg upgrade -r FreeBSD-ports -r custom-jail' &&
   $calls[6] == 'jexec jail2 pkg autoremove -y' ]] ||
  fail 'Expected cleanup after each successful upgrade'

calls=()
enabled=(FreeBSD-ports FreeBSD-base custom-rex)
if portup 2>/dev/null; then fail 'Accepted missing Rex repository'; fi
(( $#calls == 0 )) || fail 'Attempted an upgrade without the Rex repository'

mock_origins=error
if portup 2>/dev/null; then fail 'Ignored a failed package lookup'; fi
(( $#calls == 0 )) || fail 'Ran an upgrade after a failed package lookup'

mock_origins=$'ports-mgmt/pkg\nsysutils/rex'
enabled=(FreeBSD-base)
if portup 2>/dev/null; then fail 'Accepted a base-only repository list'; fi
(( $#calls == 0 )) || fail 'Attempted an unrestricted upgrade'

enabled=(FreeBSD-ports FreeBSD-base)
fail_on='pkg upgrade -r FreeBSD-ports'
if portup; then fail 'Ignored host upgrade failure'; fi
[[ $#calls == 1 && $calls[1] == "$fail_on" ]] || fail 'Expected only the host ports attempt'

calls=()
fail_on='jexec jail1 pkg upgrade -r FreeBSD-ports'
if portup; then fail 'Ignored jail upgrade failure'; fi
[[ $#calls == 3 && $calls[3] == "$fail_on" ]] || fail 'Ran cleanup after a failed jail upgrade'

calls=()
mock_releases=(15.1-RELEASE 15.2-RELEASE)
scenario=pending
mock_osversion=1502000
fail_on='bastille update 15.1-RELEASE'
if bsdup; then fail 'Ignored release update failure'; fi
[[ $#calls == 2 && $calls[1] == 'pkg upgrade -r FreeBSD-base' &&
   $calls[2] == "$fail_on" ]] || fail 'Expected base updates to stop at the first failure'

calls=()
update_env=()
fail_on=''
bsdup
[[ $#calls == 3 && $calls[3] == 'bastille update 15.2-RELEASE' &&
   $update_env[1] == OSVERSION=1501000 && $update_env[4] == OSVERSION=1502000 ]] ||
  fail 'Expected each shared release to use its own OSVERSION'
certs=/usr/local/bastille/releases/15.2-RELEASE/usr/share/certs
[[ $update_env[5] == "TRUSTPATH=$certs/trusted:usr/local/share/certs/trusted:usr/local/share/certs" &&
   $update_env[6] == "UNTRUSTPATH=$certs/untrusted:usr/local/share/certs/untrusted" ]] ||
  fail 'Expected the shared release and jail-local certificate directories'

calls=()
mock_osversion=''
if bsdup 2>/dev/null; then fail 'Accepted an empty OSVERSION'; fi
(( $#calls == 2 )) || fail 'Attempted a release update without its OSVERSION'

mock_releases=(15.2-RELEASE)
mock_osversion=1502000
base_packages=$'FreeBSD-caroot base/FreeBSD-caroot 15.2 abc\nFreeBSD-runtime base/FreeBSD-runtime 15.2 def'
for scenario in current pending refresh_error probe_error unknown_plan query_error \
    missing_package changed_checksum stale_release empty_bundle; do
  calls=()
  jail_version=15.2-RELEASE
  stopped_packages=$base_packages
  [[ $scenario == missing_package ]] && stopped_packages=${base_packages%%$'\n'*}
  [[ $scenario == changed_checksum ]] && stopped_packages=${base_packages/def/xyz}
  [[ $scenario == stale_release ]] && jail_version=15.1-RELEASE
  bsdup
  if [[ $scenario == current ]]; then
    [[ $#calls == 1 && $calls[1] == 'pkg upgrade -r FreeBSD-base' ]] ||
      fail 'Rebuilt already synchronized jails'
  else
    [[ $#calls == 2 && $calls[2] == 'bastille update 15.2-RELEASE' ]] ||
      fail "Skipped Bastille for $scenario"
  fi
done
