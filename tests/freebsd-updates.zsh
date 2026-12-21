#!/usr/bin/env zsh
# Run with zsh -f tests/freebsd-updates.zsh. Never run real upgrades.
setopt err_exit no_unset
source "${0:A:h:h}/zsh/aliases"

fail() { print -u2 -- "$1"; exit 1; }
sysctl() { print "$jailed"; }
jls() { print -l -- "${running[@]}"; }
sudo() {
  case "$*" in
    'pkg repositories -e -l') print -l -- "${enabled[@]}" ;;
    'jexec jail1 pkg repositories -e -l') print -l FreeBSD-base FreeBSD-ports ;;
    'jexec jail2 pkg repositories -e -l') print -l FreeBSD-ports custom-jail ;;
    'pkg query -a %o')
      [[ $mock_origins != error ]] || return 1
      print -r -- "$mock_origins" ;;
    'jexec jail1 pkg query -a %o'|'jexec jail2 pkg query -a %o') print ports-mgmt/pkg ;;
    *) calls+=("$*"); [[ "$*" != "$fail_on" ]] ;;
  esac
}

typeset -a calls enabled
running=(jail1 jail2)
jailed=0
fail_on=''
mock_origins=$'ports-mgmt/pkg\nsuperlogical/rex\nshells/zsh'
enabled=(FreeBSD-ports FreeBSD-ports-kmods FreeBSD-base rex custom-host)
if bsdup jail1 2>/dev/null; then fail 'Accepted a jail argument'; fi
(( $#calls == 0 )) || fail 'Started an upgrade despite an unexpected argument'
jailed=1
if bsdup; then fail 'Allowed updates from inside a jail'; fi
(( $#calls == 0 )) || fail 'Started an upgrade inside a jail'
jailed=0

expected=(
  'pkg upgrade -r FreeBSD-base'
  'pkg upgrade -y -r FreeBSD-ports -r FreeBSD-ports-kmods -r rex -r custom-host'
  'pkg autoremove -y'
  'bastille update jail1'
  'jexec jail1 pkg upgrade -y -r FreeBSD-ports'
  'jexec jail1 pkg autoremove -y'
  'bastille update jail2'
  'jexec jail2 pkg upgrade -y -r FreeBSD-ports -r custom-jail'
  'jexec jail2 pkg autoremove -y'
)
bsdup
[[ ${(F)calls} == "${(F)expected}" ]] || fail "Unexpected update sequence: ${(F)calls}"

calls=()
fail_on='pkg upgrade -r FreeBSD-base'
if bsdup; then fail 'Ignored host base upgrade failure'; fi
(( $#calls == 1 )) || fail 'Continued after a failed host base upgrade'

calls=()
fail_on='bastille update jail1'
if bsdup; then fail 'Ignored jail base update failure'; fi
[[ $#calls == 4 && $calls[-1] == "$fail_on" ]] || fail 'Continued after a failed jail base update'

calls=()
fail_on=''
enabled=(FreeBSD-ports FreeBSD-base custom-rex)
if bsdup 2>/dev/null; then fail 'Accepted missing Rex repository'; fi
[[ ${(F)calls} == "$expected[1]" ]] || fail 'Attempted a ports upgrade without the Rex repository'

calls=()
mock_origins=error
if bsdup 2>/dev/null; then fail 'Ignored a failed package lookup'; fi
[[ ${(F)calls} == "$expected[1]" ]] || fail 'Ran an upgrade after a failed package lookup'

calls=()
mock_origins=$'ports-mgmt/pkg\nsysutils/rex'
enabled=(FreeBSD-base)
if bsdup 2>/dev/null; then fail 'Accepted a base-only repository list'; fi
[[ ${(F)calls} == "$expected[1]" ]] || fail 'Attempted an unrestricted upgrade'

calls=()
enabled=(FreeBSD-ports FreeBSD-base)
fail_on='pkg upgrade -y -r FreeBSD-ports'
if bsdup; then fail 'Ignored host package upgrade failure'; fi
[[ $#calls == 2 && $calls[-1] == "$fail_on" ]] || fail 'Continued after a failed host package upgrade'

calls=()
fail_on='jexec jail1 pkg upgrade -y -r FreeBSD-ports'
if bsdup; then fail 'Ignored jail upgrade failure'; fi
[[ $#calls == 5 && $calls[-1] == "$fail_on" ]] || fail 'Ran cleanup after a failed jail upgrade'

calls=()
running=()
fail_on=''
bsdup
[[ $#calls == 3 && $calls[-1] == 'pkg autoremove -y' ]] || fail 'Expected only host updates with no running jails'
