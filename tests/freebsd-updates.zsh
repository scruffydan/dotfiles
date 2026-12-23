#!/usr/bin/env zsh
# Run with zsh -f tests/freebsd-updates.zsh. Never run real upgrades.
setopt err_exit no_unset
source "${0:A:h:h}/zsh/aliases"

fail() { print -u2 -- "$1"; exit 1; }
sysctl() { print "$jailed"; }
jls() { print -l -- "${running[@]}"; }
sudo() {
  calls+=("$*")
  [[ "$*" != "$fail_on" ]]
}

calls=()
running=()
fail_on=''

jailed=1
if bsdup; then fail 'Allowed updates from inside a jail'; fi
jailed=0
if bsdup jail1 2>/dev/null; then fail 'Accepted a jail argument'; fi
(( $#calls == 0 )) || fail 'Started an upgrade despite invalid invocation'

host=('pkg upgrade -y' 'pkg autoremove -y')
bsdup
[[ ${(F)calls} == "${(F)host}" ]] || fail 'Expected only host updates with no running jails'

calls=()
running=(jail1 jail2)
expected=(
  "${host[@]}"
  'bastille update jail1'
  'jexec jail1 pkg upgrade -y'
  'jexec jail1 pkg autoremove -y'
  'bastille update jail2'
  'jexec jail2 pkg upgrade -y'
  'jexec jail2 pkg autoremove -y'
)
bsdup
[[ ${(F)calls} == "${(F)expected}" ]] || fail "Unexpected update sequence: ${(F)calls}"

for fail_on in "${expected[@]}"; do
  calls=()
  if bsdup >/dev/null; then fail "Ignored failure of $fail_on"; fi
  [[ $calls[-1] == "$fail_on" ]] || fail "Did not stop at $fail_on"
done
