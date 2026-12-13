#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERSION=$(sed -n 's/^VERSION = "\([^"]*\)"/\1/p' "$ROOT/peek.py")
[ -n "$VERSION" ] || { echo "Could not read version from peek.py" >&2; exit 1; }

BUILD_DIR=$(mktemp -d)
trap 'rm -rf "$BUILD_DIR"' EXIT HUP INT TERM
PKG="$BUILD_DIR/peek_${VERSION}_all"
install -d "$PKG/DEBIAN" "$PKG/opt/peek/templates" "$PKG/usr/bin"
sed "s/^Version: .*/Version: $VERSION/" "$ROOT/packaging/debian/control" > "$PKG/DEBIAN/control"
install -m 755 "$ROOT/packaging/debian/postinst" "$PKG/DEBIAN/postinst"
install -m 755 "$ROOT/packaging/debian/prerm" "$PKG/DEBIAN/prerm"
install -m 644 "$ROOT/peek.py" "$ROOT/requirements.txt" "$PKG/opt/peek/"
install -m 644 "$ROOT"/templates/* "$PKG/opt/peek/templates/"
install -m 755 "$ROOT/packaging/peek" "$PKG/usr/bin/peek"
install -m 755 "$ROOT/packaging/peak" "$PKG/usr/bin/peak"
dpkg-deb --root-owner-group --build "$PKG" "$ROOT/peek_${VERSION}_all.deb"
echo "Built $ROOT/peek_${VERSION}_all.deb"
