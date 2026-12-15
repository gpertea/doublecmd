#!/bin/bash
# Package a completed Qt 5 release build without replacing Ubuntu's doublecmd.
set -euo pipefail
cd "$(dirname "$0")/../../.."
version=${1:-1.2.12+gdev1}
arch=$(dpkg --print-architecture)
output=$(realpath ..)/doublecmd-gdev_${version}_${arch}.deb
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
root=$tmp/pkg
app=$root/usr/lib/doublecmd-gdev
mkdir -p "$root/DEBIAN" "$tmp/debian" "$root/usr/lib"
cp install/linux/deb/doublecmd/control "$tmp/debian/"
./install/linux/install.sh -I "$tmp/stage"
mv "$tmp/stage/usr/lib/doublecmd" "$app"
for name in doc language pixmaps highlighters; do
    test -L "$app/$name"
    unlink "$app/$name"
    mv "$tmp/stage/usr/share/doublecmd/$name" "$app/$name"
done
install -Dm755 install/linux/gdev/doublecmd-gdev "$root/usr/bin/doublecmd-gdev"
install -Dm644 doublecmd.png "$root/usr/share/pixmaps/doublecmd-gdev.png"
install -Dm644 install/linux/deb/doublecmd/copyright "$root/usr/share/doc/doublecmd-gdev/copyright"
install -Dm644 LICENSE.md "$root/usr/share/doc/doublecmd-gdev/LICENSE.md"
mkdir -p "$root/usr/share/applications"
cat > "$root/usr/share/applications/doublecmd-gdev.desktop" <<'DESKTOP'
[Desktop Entry]
Name=Double Commander (gdev Qt)
GenericName=File Manager
Exec=doublecmd-gdev %F
Icon=doublecmd-gdev
Terminal=false
Type=Application
Categories=Utility;FileTools;FileManager;
DESKTOP
mapfile -t plugins < <(find "$app/plugins" -type f \( -name '*.w?x' -o -name '*.dsx' \))
strip --strip-unneeded "${plugins[@]}"
deps=$(cd "$tmp" && dpkg-shlibdeps -O "$app/doublecmd" "${plugins[@]}" | sed -n 's/^shlibs:Depends=//p')
test -n "$deps"
cat > "$root/DEBIAN/control" <<CONTROL
Package: doublecmd-gdev
Version: $version
Architecture: $arch
Section: utils
Priority: optional
Maintainer: Local build <gdev@localhost>
Installed-Size: $(du -sk "$root/usr" | cut -f1)
Depends: $deps
Recommends: liblua5.1-0
Homepage: https://github.com/gpertea/doublecmd
Description: Double Commander Qt 5 with Linux bind mount refresh fixes
 Local build from $(git rev-parse --short HEAD). Uses a separate profile.
CONTROL
chmod -R go-w "$root"
dpkg-deb --root-owner-group --build "$root" "$output"
sha256sum "$output"
