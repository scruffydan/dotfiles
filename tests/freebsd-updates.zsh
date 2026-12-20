#!/usr/bin/env zsh
# Run with zsh -f tests/freebsd-updates.zsh. Never run real upgrades.
setopt err_exit no_unset
source "${0:A:h:h}/zsh/aliases"
OSTYPE=freebsd15.2

fail() { print -u2 -- "$1"; exit 1; }
sysctl() { print 0; }
jls() { print -l jail1 jail2; }
pkg() { [[ "$*" == 'info -e superlogical/rex' && $rex_installed == yes ]]; }
sudo() {
  case "$*" in
    'pkg repositories -e -l') print -l -- "${enabled[@]}" ;;
    'bastille list releases') print -l 15.1-RELEASE 15.2-RELEASE ;;
    *) calls+=("$*"); [[ "$*" != "$fail_on" ]] ;;
  esac
}

typeset -a calls enabled
fail_on=''
rex_installed=yes
enabled=(FreeBSD-ports FreeBSD-ports-kmods FreeBSD-base rex)
portup
[[ $calls[1] == 'pkg upgrade -r FreeBSD-ports -r FreeBSD-ports-kmods -r rex' ]] ||
  fail "Unexpected host repositories: $calls[1]"
[[ $calls[2] == 'pkg autoremove -y' &&
   $calls[3] == 'jexec jail1 pkg upgrade -r FreeBSD-ports' &&
   $calls[4] == 'jexec jail1 pkg autoremove -y' &&
   $calls[5] == 'jexec jail2 pkg upgrade -r FreeBSD-ports' &&
   $calls[6] == 'jexec jail2 pkg autoremove -y' ]] ||
  fail 'Expected cleanup after each successful upgrade'

calls=()
enabled=(FreeBSD-ports FreeBSD-base)
if portup 2>/dev/null; then fail 'Accepted missing Rex repository'; fi
(( $#calls == 0 )) || fail 'Attempted an upgrade without the Rex repository'

rex_installed=no
fail_on='pkg upgrade -r FreeBSD-ports'
if portup; then fail 'Ignored host upgrade failure'; fi
[[ $#calls == 1 && $calls[1] == "$fail_on" ]] || fail 'Expected only the host ports attempt'

calls=()
fail_on='jexec jail1 pkg upgrade -r FreeBSD-ports'
if portup; then fail 'Ignored jail upgrade failure'; fi
[[ $#calls == 3 && $calls[3] == "$fail_on" ]] || fail 'Ran cleanup after a failed jail upgrade'

calls=()
fail_on='bastille update 15.1-RELEASE'
if bsdup; then fail 'Ignored release update failure'; fi
[[ $#calls == 2 && $calls[1] == 'pkg upgrade -r FreeBSD-base' &&
   $calls[2] == "$fail_on" ]] || fail 'Expected base updates to stop at the first failure'
