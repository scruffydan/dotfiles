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
    'pkg query -a %o') [[ "$*" != "$fail_on" ]] && print -l ports-mgmt/pkg "$rex_origin" ;;
    'jexec '*' pkg query -a %o') print ports-mgmt/pkg ;;
    *) calls+=("$*"); [[ "$*" != "$fail_on" ]] ;;
  esac
}

calls=()
running=()
enabled=(FreeBSD-ports FreeBSD-ports-kmods FreeBSD-base rex custom-host)
rex_origin=sysutils/rex
fail_on=''

jailed=1
if bsdup; then fail 'Allowed updates from inside a jail'; fi
jailed=0
if bsdup jail1 2>/dev/null; then fail 'Accepted a jail argument'; fi
(( $#calls == 0 )) || fail 'Started an upgrade despite invalid invocation'

host=(
  'pkg upgrade -r FreeBSD-base'
  'pkg upgrade -y -r FreeBSD-ports -r FreeBSD-ports-kmods -r rex -r custom-host'
  'pkg autoremove -y'
)
bsdup
[[ ${(F)calls} == "${(F)host}" ]] || fail 'Expected only host updates with no running jails'

calls=()
running=(jail1 jail2)
expected=(
  "${host[@]}"
  'bastille update jail1'
  'jexec jail1 pkg upgrade -y -r FreeBSD-ports'
  'jexec jail1 pkg autoremove -y'
  'bastille update jail2'
  'jexec jail2 pkg upgrade -y -r FreeBSD-ports -r custom-jail'
  'jexec jail2 pkg autoremove -y'
)
bsdup
[[ ${(F)calls} == "${(F)expected}" ]] || fail "Unexpected update sequence: ${(F)calls}"

for fail_on in "${expected[@]}"; do
  calls=()
  if bsdup >/dev/null; then fail "Ignored failure of $fail_on"; fi
  [[ $calls[-1] == "$fail_on" ]] || fail "Did not stop at $fail_on"
done
fail_on=''

expect_packages_blocked() {
  calls=()
  if bsdup 2>/dev/null; then fail "Accepted $1"; fi
  [[ ${(F)calls} == "$host[1]" ]] || fail "Attempted a package upgrade with $1"
}

enabled=(FreeBSD-base)
expect_packages_blocked 'only the base repository'

enabled=(FreeBSD-ports FreeBSD-base custom-rex)
rex_origin=superlogical/rex
expect_packages_blocked 'a missing Rex repository'
fail_on='pkg query -a %o'
expect_packages_blocked 'a failed package lookup'
