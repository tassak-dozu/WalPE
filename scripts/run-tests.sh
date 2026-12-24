#!/bin/sh
# run-tests.sh unit|x11|wayland|gnome|kde [build directory]
# One group of the test suite (a build directory set up with -Dtests=true):
#   unit            everything that starts no screen
#   x11, wayland    walpe-daemon, the window and the tray on a virtual X server / headless sway
#   gnome, kde      the same on a private GNOME Shell / KDE Plasma session
# Builds what the tests of the group need. In every group but unit a test that cannot run here
# (a missing program, a screen that does not start) fails instead of being skipped, unless
# WALPE_CHECK_STRICT=0 is set.
set -eu

group=${1:-}
build=${2:-build}
screens='^(daemon-|sec-daemon|gpu-auto|gnome-shell$|web-|websec|ui-life|tray-life)'

# meson prints "walpe:suite / name", newer releases "suite - walpe:name": the name comes last
all=$(meson test -C "$build" --list 2> /dev/null | sed -n 's/^.*[ :]//; /^[A-Za-z0-9_-][A-Za-z0-9_-]*$/p')
pick() { printf '%s\n' "$all" | grep -E "$screens" | grep "$@" || true; }
jobs=1
case "$group" in
unit) tests=$(printf '%s\n' "$all" | grep -vE "$screens" || true) jobs=$(nproc) ;;
x11) tests=$(pick -vE 'wayland|^daemon-kwin$|^gnome-shell$') ;;
wayland) tests=$(pick wayland) ;;
gnome) tests=$(pick '^gnome-shell$') ;;
kde) tests=$(pick '^daemon-kwin$') ;;
*) sed -n '2,9s/^# \{0,1\}//p' "$0" >&2; exit 2 ;;
esac
[ -n "$tests" ] || { echo "run-tests: no $group tests in $build (set up with -Dtests=true?)" >&2; exit 1; }
[ "$group" = unit ] || export WALPE_CHECK_STRICT="${WALPE_CHECK_STRICT:-1}"

# shellcheck disable=SC2086 # one argument per test
exec meson test -C "$build" --print-errorlogs --num-processes "$jobs" --logbase "$group" $tests
