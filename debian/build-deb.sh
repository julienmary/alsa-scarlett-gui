#!/bin/bash
# Build script for alsa-scarlett-gui .deb package
# This script creates a source tarball from the current git state
# and builds a .deb package

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="${REPO_DIR}/../build-deb"

# Get version from changelog
VERSION=$(head -1 "$SCRIPT_DIR/changelog" | sed -n 's/.*(\([^)]*\)).*/\1/p' | cut -d- -f1)
DEBIAN_REVISION=$(head -1 "$SCRIPT_DIR/changelog" | sed -n 's/.*(\([^)]*\)).*/\1/p' | cut -d- -f2-)

echo "Building alsa-scarlett-gui version $VERSION-$DEBIAN_REVISION"
echo "Source: $REPO_DIR"
echo "Build dir: $BUILD_DIR"

# Clean and create build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Create source tarball (excluding .git, debian, and build artifacts)
echo "Creating source tarball..."
cd "$REPO_DIR"
tar --exclude='.git' \
    --exclude='debian' \
    --exclude='*.o' \
    --exclude='.deps' \
    --exclude='alsa-scarlett-gui' \
    --exclude='alsa-scarlett-gui-resources.c' \
    --exclude='.flatpak-builder' \
    --exclude='flatpak-build' \
    --exclude='.claude' \
    --transform "s,^\.,alsa-scarlett-gui-$VERSION," \
    -czf "$BUILD_DIR/alsa-scarlett-gui_$VERSION.orig.tar.gz" .

# Extract source and copy debian directory
cd "$BUILD_DIR"
tar -xzf "alsa-scarlett-gui_$VERSION.orig.tar.gz"
cp -r "$SCRIPT_DIR" "alsa-scarlett-gui-$VERSION/"

# Build the package
cd "alsa-scarlett-gui-$VERSION"
echo "Building package..."
dpkg-buildpackage -us -uc -b

echo ""
echo "Build complete! Packages in: $BUILD_DIR"
ls -la "$BUILD_DIR"/*.deb 2>/dev/null || echo "No .deb files found"
