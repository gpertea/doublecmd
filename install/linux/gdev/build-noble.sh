#!/bin/bash
# Build with Ubuntu 24.04's FPC 3.2.2 and Lazarus 3.0 in a private tree.
set -euo pipefail
cd "$(dirname "$0")/../../.."
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME=$tmp
export PATH="$tmp/bin:$PATH"
mkdir "$tmp/bin"
cp -a /usr/lib/lazarus/3.0 "$tmp/laz"
# The 1.2.12 thumbnail grid calls a protected method private in LCL 3.0.
sed -i '/^    function  TrySmoothScrollBy/i\  protected
/^    function  TrySmoothScrollBy/a\  private' "$tmp/laz/lcl/grids.pas"
cat > "$tmp/bin/lazbuild" <<'LAZ'
#!/bin/sh
exec /usr/bin/lazbuild --lazarusdir="$HOME/laz" "$@"
LAZ
chmod +x "$tmp/bin/lazbuild"
# Resolve the runtime D-Bus soname even without the development link.
mkdir "$tmp/lib"
ln -s "$(realpath -e /usr/lib/x86_64-linux-gnu/libdbus-1.so.3)" "$tmp/lib/libdbus-1.so"
cp /etc/fpc.cfg "$tmp/.fpc.cfg"
echo "-Fl$tmp/lib" >> "$tmp/.fpc.cfg"
# lazbuild 3.0 looks for the project resources in its working directory.
for asset in dmhigh.json doublecmd.svgz; do
    test ! -e "$asset" && test ! -L "$asset" || exit 1
done
ln -s src/dmhigh.json dmhigh.json
ln -s src/doublecmd.svgz doublecmd.svgz
trap 'unlink dmhigh.json; unlink doublecmd.svgz; rm -rf -- "$tmp"' EXIT
./build.sh release qt5
install/linux/gdev/package.sh "$@"
