#!/usr/bin/env zsh
# Run with zsh -f tests/freebsd-updates.zsh. Never run real upgrades.
setopt err_exit no_unset
source "${0:A:h:h}/zsh/aliases"

fail() { print -u2 -- "$1"; exit 1; }
sysctl() { print "$jailed"; }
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
    'bastille list releases') print -l 15.1-RELEASE 15.2-RELEASE ;;
    'pkg -o ABI_FILE=/usr/local/bastille/releases/15.1-RELEASE/usr/bin/uname config OSVERSION') print 1501000 ;;
    'pkg -o ABI_FILE=/usr/local/bastille/releases/15.2-RELEASE/usr/bin/uname config OSVERSION') print "$mock_osversion" ;;
    *) calls+=("$*"); [[ "$*" != "$fail_on" ]] ;;
  esac
}

typeset -a calls enabled update_env
jailed=0
fail_on=''
mock_osversion=1502000
mock_origins=$'ports-mgmt/pkg\nsuperlogical/rex\nshells/zsh'
enabled=(FreeBSD-ports FreeBSD-ports-kmods FreeBSD-base rex custom-host)
if bsdup jail1 2>/dev/null; then fail 'Accepted a jail argument'; fi
(( $#calls == 0 )) || fail 'Started an upgrade despite an unexpected argument'
jailed=1
if bsdup; then fail 'Allowed updates from inside a jail'; fi
(( $#calls == 0 )) || fail 'Started an upgrade inside a jail'
jailed=0

base_updates=(
  'pkg upgrade -r FreeBSD-base'
  'bastille update 15.1-RELEASE'
  'bastille update 15.2-RELEASE'
)
expected=(
  "${base_updates[@]}"
  'pkg upgrade -y -r FreeBSD-ports -r FreeBSD-ports-kmods -r rex -r custom-host'
  'pkg autoremove -y'
  'jexec jail1 pkg upgrade -y -r FreeBSD-ports'
  'jexec jail1 pkg autoremove -y'
  'jexec jail2 pkg upgrade -y -r FreeBSD-ports -r custom-jail'
  'jexec jail2 pkg autoremove -y'
)
bsdup
[[ ${(F)calls} == "${(F)expected}" ]] || fail "Unexpected update sequence: ${(F)calls}"
[[ $update_env[1] == OSVERSION=1501000 && $update_env[4] == OSVERSION=1502000 ]] ||
  fail 'Expected each shared release to use its own OSVERSION'
certs=/usr/local/bastille/releases/15.2-RELEASE/usr/share/certs
[[ $update_env[5] == "TRUSTPATH=$certs/trusted:usr/local/share/certs/trusted:usr/local/share/certs" &&
   $update_env[6] == "UNTRUSTPATH=$certs/untrusted:usr/local/share/certs/untrusted" ]] ||
  fail 'Expected the shared release and jail-local certificate directories'

calls=()
fail_on='pkg upgrade -r FreeBSD-base'
if bsdup; then fail 'Ignored host base upgrade failure'; fi
(( $#calls == 1 )) || fail 'Continued after a failed host base upgrade'

calls=()
fail_on='bastille update 15.1-RELEASE'
if bsdup; then fail 'Ignored release update failure'; fi
[[ $#calls == 2 && $calls[2] == "$fail_on" ]] || fail 'Continued after a failed release update'

calls=()
fail_on=''
mock_osversion=''
if bsdup 2>/dev/null; then fail 'Accepted an empty OSVERSION'; fi
(( $#calls == 2 )) || fail 'Attempted a release update without its OSVERSION'

calls=()
mock_osversion=1502000
enabled=(FreeBSD-ports FreeBSD-base custom-rex)
if bsdup 2>/dev/null; then fail 'Accepted missing Rex repository'; fi
[[ ${(F)calls} == "${(F)base_updates}" ]] || fail 'Attempted a ports upgrade without the Rex repository'

calls=()
mock_origins=error
if bsdup 2>/dev/null; then fail 'Ignored a failed package lookup'; fi
[[ ${(F)calls} == "${(F)base_updates}" ]] || fail 'Ran an upgrade after a failed package lookup'

calls=()
mock_origins=$'ports-mgmt/pkg\nsysutils/rex'
enabled=(FreeBSD-base)
if bsdup 2>/dev/null; then fail 'Accepted a base-only repository list'; fi
[[ ${(F)calls} == "${(F)base_updates}" ]] || fail 'Attempted an unrestricted upgrade'

calls=()
enabled=(FreeBSD-ports FreeBSD-base)
fail_on='pkg upgrade -y -r FreeBSD-ports'
if bsdup; then fail 'Ignored host package upgrade failure'; fi
[[ $#calls == 4 && $calls[4] == "$fail_on" ]] || fail 'Continued after a failed host package upgrade'

calls=()
fail_on='jexec jail1 pkg upgrade -y -r FreeBSD-ports'
if bsdup; then fail 'Ignored jail upgrade failure'; fi
[[ $#calls == 6 && $calls[6] == "$fail_on" ]] || fail 'Ran cleanup after a failed jail upgrade'
