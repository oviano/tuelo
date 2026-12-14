#!/bin/bash
#
# Install the Tuelo agent (tuelo-agent) from GitHub Releases.
#
# Usage:
#   curl -fsSL https://tuelo.app/install.sh | bash
#   curl -fsSL https://tuelo.app/install.sh | bash -s -- --version 1.2.0
#
# Both platforms download a tarball and run the install script bundled inside
# it. Installs are user-level (~/tuelo) — no sudo required. On macOS the
# tarball carries the machine app, Developer ID-signed and notarized, installed
# with its signature whole; only a developer's bare program is re-signed ad hoc.

set -euo pipefail

REPO="oviano/tuelo"
VERSION=""

while [ $# -gt 0 ]; do
    case "$1" in
        --version) VERSION="$2"; shift 2 ;;
        *) echo "Unknown option: $1"; exit 1 ;;
    esac
done

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
    Linux)  PLATFORM="ubuntu" ;;
    Darwin) PLATFORM="macos" ;;
    *)
        echo "Unsupported OS: $OS"
        exit 1
        ;;
esac

case "$ARCH" in
    x86_64|amd64)    ARCH_TAG="x86_64" ;;
    arm64|aarch64)   ARCH_TAG="arm_64" ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

# macOS: the one Mac archive, Apple silicon alone, by its release's system name (tuelo-agent/build.yaml)
if [ "$PLATFORM" = "macos" ]; then
    ARCH_TAG="multi"
fi

if [ -z "$VERSION" ]; then
    echo "Fetching latest release..."
    VERSION=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
        | grep '"tag_name"' | head -1 | sed 's/.*"tag_name": *"v\{0,1\}\([^"]*\)".*/\1/')
    if [ -z "$VERSION" ]; then
        echo "ERROR: Could not determine latest version"
        exit 1
    fi
fi

echo "Installing the Tuelo agent v${VERSION} (${PLATFORM}/${ARCH_TAG})..."

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# The tarball bundles the platform install script beside the binary.
if [ "$PLATFORM" = "macos" ]; then
    INSTALL_SCRIPT="install-macos.sh"
else
    INSTALL_SCRIPT="install-ubuntu.sh"
fi

ARCHIVE="tuelo-agent-${VERSION}-${PLATFORM}-${ARCH_TAG}.tar.gz"
URL="https://github.com/${REPO}/releases/download/v${VERSION}/${ARCHIVE}"

echo "Downloading ${URL}..."
if ! curl -fsSL "$URL" -o "${TMPDIR}/${ARCHIVE}"; then
    echo "ERROR: Download failed. Check the version and platform."
    echo "Available releases: https://github.com/${REPO}/releases"
    exit 1
fi

tar xzf "${TMPDIR}/${ARCHIVE}" -C "$TMPDIR"

if [ ! -f "${TMPDIR}/${INSTALL_SCRIPT}" ]; then
    echo "ERROR: ${INSTALL_SCRIPT} not found in tarball"
    exit 1
fi
chmod +x "${TMPDIR}/${INSTALL_SCRIPT}"
"${TMPDIR}/${INSTALL_SCRIPT}"
