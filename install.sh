#!/bin/bash
#
# Install the Tuelo agent (tuelo-agent) from GitHub Releases.
#
# Usage:
#   curl -fsSL https://tuelo.app/install.sh | bash
#   curl -fsSL https://tuelo.app/install.sh | bash -s -- --version 1.2.0
#
# Both platforms download a tarball and run the install script bundled inside
# it. On Linux the install is user-level (~/tuelo), no sudo required. On macOS it
# puts the Tuelo Agent app in /Applications and asks for an administrator's
# password once: the tarball carries the app, Developer ID-signed and notarized,
# installed with its signature whole.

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

TMPDIR=$(mktemp -d)
trap 'rm -rf "$TMPDIR"' EXIT

# EACH FETCH IS ASKED FOR UP TO FOUR TIMES, 1, 2 AND 4 SECONDS APART: now and then one connection to GitHub is not
# answered and the next one is. Curl asks again for no answer and for a server in passing trouble, never for a file not
# published or a certificate not trusted. INTO A FILE, which it begins anew: in a pipe a body cut in half stays, the
# whole one after it (install_asks_again_check.py)
AGAIN="--retry 3 --retry-max-time 60 --connect-timeout 10"

if [ -z "$VERSION" ]; then
    echo "Fetching latest release..."
    if curl -fsSL $AGAIN "https://api.github.com/repos/${REPO}/releases/latest" -o "${TMPDIR}/latest.json" \
        && [ -s "${TMPDIR}/latest.json" ]; then
        VERSION=$(grep '"tag_name"' "${TMPDIR}/latest.json" | head -1 \
            | sed 's/.*"tag_name": *"v\{0,1\}\([^"]*\)".*/\1/' || true)
    fi
    if [ -z "$VERSION" ]; then
        echo "ERROR: Could not determine latest version"
        exit 1
    fi
fi

# A LOWER RELEASE THAN THE MACHINE HAS IS SAID, AND INSTALLED: a machine may be on a higher release than "latest".
# What the machine has is its release.txt: in the install folder, and on the Mac in the app its job runs, which the
# job's own file names, since an earlier app may stand in ~/tuelo beside the one in /Applications, or the other way
# round (install_lower_release_check.py runs this script on folders of its own)
if [ "$PLATFORM" = "macos" ]; then
    MACHINE="This Mac"
    PROGRAM=$(sed -n '/<key>ProgramArguments<\/key>/,/<\/string>/s/.*<string>\(.*\)<\/string>.*/\1/p' \
        "$HOME/Library/LaunchAgents/app.tuelo.agent.plist" 2>/dev/null \
        | sed -e 's/&lt;/</g' -e 's/&gt;/>/g' -e 's/&amp;/\&/g' || true)
    APP="${PROGRAM%/Contents/MacOS/*}"
    RELEASE_TXT="Contents/Resources/tuelo-agent/release.txt"
    MARKER="$APP/$RELEASE_TXT"
    # an update puts its program outside the app, which keeps the number it came with: beside a person's app, in
    # /Library for root's (tuelo-agent/program_place_macos.h)
    if [ -d "$APP/Contents/Helpers/Core.bundle" ] && [ -r "$MARKER" ]; then
        OUTSIDE="$(dirname "$APP")"
        if [ "$(ls -ldnL "$APP" | awk '{ print $3 }')" = 0 ]; then
            OUTSIDE="/Library/Application Support/Tuelo"
        fi
        OUTSIDE="$OUTSIDE/.program/$(awk '$1 == "version" { print $2; exit }' "$MARKER")/Core.bundle/$RELEASE_TXT"
        if [ -r "$OUTSIDE" ]; then
            MARKER="$OUTSIDE"
        fi
    fi
else
    MACHINE="This machine"
    MARKER="$HOME/tuelo/release.txt"
fi
if [ -r "$MARKER" ]; then
    awk -v machine="$MACHINE" -v installing="$VERSION" '$1 == "version" {
        parts = split($2, has, ".")
        split(installing, new, ".")
        for (i = 1; i <= parts && has[i] + 0 == new[i] + 0; i++);
        if (has[i] + 0 > new[i] + 0) print machine " has " $2 "; installing " installing "."
        exit
    }' "$MARKER"
fi

echo "Installing the Tuelo Agent v${VERSION} (${PLATFORM}/${ARCH_TAG})..."

# The tarball bundles the platform install script beside the program or the app.
if [ "$PLATFORM" = "macos" ]; then
    INSTALL_SCRIPT="install-macos.sh"
else
    INSTALL_SCRIPT="install-ubuntu.sh"
fi

ARCHIVE="tuelo-agent-${VERSION}-${PLATFORM}-${ARCH_TAG}.tar.gz"
URL="https://github.com/${REPO}/releases/download/v${VERSION}/${ARCHIVE}"

echo "Downloading ${URL}..."
# THE FILE MUST HAVE COME, CURL'S END ALONE IS NOT ENOUGH: told to ask again, curl 8.14.1 (a Mac's) ends with 0 after a
# failure it asks nothing again for, a file not published or a connection broken midway. Its extraction finds half a one
if ! curl -fsSL $AGAIN "$URL" -o "${TMPDIR}/${ARCHIVE}" || [ ! -s "${TMPDIR}/${ARCHIVE}" ]; then
    echo "ERROR: Download failed. Check the version and platform."
    echo "Available releases: https://github.com/${REPO}/releases"
    exit 1
fi

if ! tar xzf "${TMPDIR}/${ARCHIVE}" -C "$TMPDIR"; then
    echo "ERROR: Extraction failed"
    exit 1
fi

if [ ! -f "${TMPDIR}/${INSTALL_SCRIPT}" ]; then
    echo "ERROR: ${INSTALL_SCRIPT} not found in tarball"
    exit 1
fi
chmod +x "${TMPDIR}/${INSTALL_SCRIPT}"
"${TMPDIR}/${INSTALL_SCRIPT}"
