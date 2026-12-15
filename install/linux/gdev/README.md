# Double Commander Qt 5 for Ubuntu 24.04 amd64

The gdev package installs /usr/bin/doublecmd-gdev and a separate desktop entry.
It does not replace /usr/bin/doublecmd. On first launch the wrapper copies
the existing Double Commander settings, shortcuts and saved tabs to
~/.config/doublecmd-gdev. Later changes to the profiles are independent.
External programs, toolbar scripts and their assets remain host-specific.

Install the local package with
    sudo apt install ./doublecmd-gdev_1.2.12+gdev1_amd64.deb
Launch with doublecmd-gdev. Remove with sudo apt remove doublecmd-gdev.

## Build

Use a clean gdev checkout with build-essential, git, binutils, dpkg-dev,
fp-compiler, fp-utils, fp-units-fcl, fp-units-db, fp-units-gfx, fp-units-misc,
fp-units-net, fp-units-gtk2, lazarus-ide-3.0, lazarus-src, lcl-utils,
lcl-units-3.0, lcl-qt5, libqt5pas-dev, libx11-dev, libxtst-dev, libbz2-dev,
libjpeg-dev, libglib2.0-dev and libgtk2.0-dev. Run
    install/linux/gdev/build-noble.sh
The package is written to the parent directory. An optional first argument
sets the Debian version. The build uses a temporary Lazarus copy to expose
TrySmoothScrollBy to the thumbnail grid.

## Regression check

With xvfb, xauth, xdotool and xclip installed, run
    install/linux/gdev/test-alias.sh /usr/lib/doublecmd-gdev/doublecmd ~/Downloads /storage/home/Downloads
The last two arguments must refer to the same writable directory through
different mount paths. The test creates its own directory, profile, display
and clipboard. It checks creation and renaming through both aliases,
survival of the source watch after the other pane navigates away, F6 in
both panes, and a subsequent external file creation.
