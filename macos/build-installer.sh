#!/bin/sh
set -eu

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
    cat <<'HELP'
Build an unsigned macOS installer for the local TheReader application.

Usage: ./macos/build-installer.sh [--disable-swiftpm-sandbox]

Builds TheReader.app and creates a component package in macos/.build. Running
that package installs the application in /Applications. The package is not
signed or notarized by Apple. Opening MOBI, AZW3 and AZW4 books requires a separate Calibre
installation in /Applications/calibre.app.

Example:
  ./macos/build-installer.sh
  open macos/.build/TheReader-0.3.0-macOS-arm64.pkg

Requires Rust, Swift, Xcode command-line tools and pkgbuild. The optional
--disable-swiftpm-sandbox flag is forwarded to build-app.sh for environments
that cannot create nested SwiftPM sandboxes.
HELP
    exit 0
fi
if [ "$#" -gt 1 ] || { [ "$#" -eq 1 ] && [ "$1" != '--disable-swiftpm-sandbox' ]; }; then
    printf '%s\n' 'Unexpected arguments. Use --help for usage.' >&2
    exit 2
fi
project_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
"$project_dir/macos/build-app.sh" "$@"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$project_dir/macos/Info.plist")
package="$project_dir/macos/.build/TheReader-$version-macOS-arm64.pkg"
pkgbuild --component "$project_dir/macos/.build/TheReader.app" --install-location /Applications --identifier com.thereader.app.installer --version "$version" "$package"
printf 'Built %s\n' "$package"
