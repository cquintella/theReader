#!/bin/sh
set -eu

if [ "${1:-}" = "--help" ] || [ "${1:-}" = "-h" ]; then
    cat <<'HELP'
Build a local TheReader macOS application bundle for development.

Usage: ./macos/build-app.sh [--disable-swiftpm-sandbox]

Builds the Rust import helper and Swift application in debug mode, then places
TheReader.app under macos/.build. The bundle declares support for EPUB, MOBI,
AZW3 and AZW4 so books can be opened from Finder or dropped on the Dock icon.
MOBI, AZW3 and AZW4 conversion
requires Calibre installed in /Applications/calibre.app.

Example:
  ./macos/build-app.sh
  open macos/.build/TheReader.app

Requires Rust, Swift and Xcode command-line tools. The optional
--disable-swiftpm-sandbox flag disables SwiftPM's build sandbox for environments
where nested sandboxes are unavailable.
HELP
    exit 0
fi
swiftpm_sandbox_option=''
if [ "${1:-}" = '--disable-swiftpm-sandbox' ] && [ "$#" -eq 1 ]; then
    swiftpm_sandbox_option='--disable-sandbox'
elif [ "$#" -ne 0 ]; then
    printf '%s\n' 'Unexpected arguments. Use --help for usage.' >&2
    exit 2
fi
project_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
cargo build --manifest-path "$project_dir/core/Cargo.toml"
swift build --package-path "$project_dir/macos" ${swiftpm_sandbox_option:+"$swiftpm_sandbox_option"}
swift_bin=$(swift build --package-path "$project_dir/macos" ${swiftpm_sandbox_option:+"$swiftpm_sandbox_option"} --show-bin-path)
app_dir="$project_dir/macos/.build/TheReader.app"
mkdir -p "$app_dir/Contents/MacOS" "$app_dir/Contents/Resources"
cp "$project_dir/macos/Info.plist" "$app_dir/Contents/Info.plist"
cp "$project_dir/macos/Resources/AppIcon.icns" "$app_dir/Contents/Resources/AppIcon.icns"
cp "$swift_bin/TheReader" "$app_dir/Contents/MacOS/TheReader"
cp "$project_dir/core/target/debug/thereader-import" "$app_dir/Contents/MacOS/thereader-import"
ditto "$swift_bin/TheReader_TheReader.bundle" "$app_dir/Contents/Resources/TheReader_TheReader.bundle"
ditto "$project_dir/macos/Sources/TheReader/Resources/en.lproj" "$app_dir/Contents/Resources/en.lproj"
ditto "$project_dir/macos/Sources/TheReader/Resources/pt-BR.lproj" "$app_dir/Contents/Resources/pt-BR.lproj"
codesign --force --deep --sign - "$app_dir"
printf 'Built %s\n' "$app_dir"
