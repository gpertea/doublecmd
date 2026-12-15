#!/bin/bash
# Usage: test-alias.sh /path/to/doublecmd /first/mount /second/mount
set -euo pipefail
if [[ $# != 3 || ! $2 -ef $3 || $2 == "$3" ]]; then
    echo "Expected an executable and two paths to the same directory" >&2
    exit 2
fi
exe=$(realpath "$1")
work=$(mktemp -d)
src=$(mktemp -d "$2/.dc-watch.XXXXXXXX")
left="$3/${src##*/}"
trap 'rm -rf -- "$work" "$src"' EXIT
test "$left" -ef "$src"
mkdir "$src/dest" "$work/config"
touch "$src/probe.txt"
export XDG_CONFIG_HOME=$work/config HOME=$work
cd "$work"
xvfb-run -a bash -s -- "$exe" "$left" "$src" <<'GUI'
set -euo pipefail
export LC_ALL=C.UTF-8
"$1" --config-dir="$HOME/config/doublecmd" "$2" "$3" >log 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || :; wait "$pid" 2>/dev/null || :' EXIT
sleep 1.5
w=$(xdotool search --onlyvisible --pid "$pid" | tail -1)
xdotool windowmove "$w" 0 0 windowsize "$w" 1050 700 windowfocus "$w"
sleep .4
key() { xdotool key --delay 40 "$@"; sleep .22; }
active() { key ctrl+shift+c; timeout 2 xclip -selection clipboard -o; }
expect() {
    local item
    item=$(active)
    echo "Cursor: $item"
    [[ $item == "$1" || $item == "$1/" ]]
}
watch() {
    local hex
    hex=$(printf '%x' "$(stat -c %i "$src")")
    grep -h "ino:$hex " /proc/$pid/fdinfo/* | cut -d' ' -f1-4
}
src=$3
watch
touch "$src/z-external.txt"
sleep .5
key End
expect "$2/z-external.txt"
key Tab End
expect "$src/z-external.txt"
mv "$src/z-external.txt" "$src/z-renamed.txt"
sleep .5
key End
expect "$src/z-renamed.txt"
key Tab End
expect "$2/z-renamed.txt"
rm -- "$src/z-renamed.txt"
sleep .4
key Home Down
expect "$2/dest"
key Return
sleep .4
watch
key Tab End
expect "$src/probe.txt"
key F6
dialog=$(xdotool search --onlyvisible --name '^Move file' | tail -1)
xdotool windowfocus "$dialog" key Return
sleep 1
test -f "$src/dest/probe.txt" && test ! -e "$src/probe.txt" || exit 1
xdotool windowfocus "$w"
key End
expect "$src/dest"
key Tab End
expect "$2/dest/probe.txt"
touch "$src/z-final.txt"
sleep .5
key Tab End
expect "$src/z-final.txt"
echo "PASS: both aliases, rename, navigation, F6 and external creation"
GUI
