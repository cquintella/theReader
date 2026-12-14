![theReader: an open book with a bookmark on a paper and orange background](docs/images/thereader-banner.png)

# theReader

Have you ever felt that most ebook readers are clumsy and unattractive, lack features to help you find information, and make reading dense material a burden? That’s why I developed this product: to help me read without interruption.

[Download theReader for macOS (Apple Silicon)](https://github.com/cquintella/theReader/releases/latest)

[Esse arquivo em Português (Brasil)](README-pt.md)

[Visual identity manual (Portuguese)](docs/identidade-visual.md)

A lightweight, customizable open-source ebook reader developed in Rust and Swift, what means it has a native macOS interface.

The project is under development. The SwiftUI app can initially open EPUB files and MOBI, AZW3 with reading organized by section. DRM-protected files are not supported nad won't will.

The development proccess was an experiment, that followed the Waterfall process with the V-Model, with traceable requirements and verification linked to each phase. Basic reading is intended to work offline. The specification brings together the requested features, but their inclusion in the document does not mean they are already part of the first version.

There will be a Pro Version in near feature with advanced AI integration, you will need to register to apply for beta testing.

The project is licensed under the [Mozilla Public License 2.0](LICENSE).

The app has not been approved by Apple and will not be submitted to Apple for approval. Distributed versions are not notarized, and macOS may display warnings when opening them.

## Install a published release

Download the installer (`.pkg`) for Apple Silicon from the [releases page](https://github.com/cquintella/theReader/releases). A `.zip` containing the app is also available.

### Verify the download

In Terminal, calculate the SHA-256 hash of the downloaded file. For the 0.3.1 installer in Downloads:

```sh
shasum -a 256 ~/Downloads/TheReader-0.3.1-macOS-arm64.pkg
```

The hash for the published 0.3.1 installer must be:

```text
c64bacba2978deea080d940d12101002d5efe4bd20974bc573e3ebad2fef9022
```

For the 0.3.1 `.zip`, run `shasum -a 256 ~/Downloads/TheReader-0.3.1-macOS-arm64.zip` and compare the result with:

```text
7432905c2627ba5432d3d507ce8c2872fd8ce093532fd3a53ccda72c088c5bc0
```

If the hashes do not match, do not open the file; download it again. These hashes apply only to version 0.3.1. For other versions, use the checksum file provided with that release; the [0.3.1 checksum file](https://github.com/cquintella/theReader/releases/download/v0.3.1/SHA256SUMS-0.3.1.txt) lists both downloads. A matching hash verifies consistency with the published checksum; it does not replace an authenticated digital signature or Apple's notarization.

### Open the installer

The installer is not signed with an Apple Developer ID or notarized. After verifying the download, open the `.pkg` in Finder. If macOS blocks it, open **System Settings → Privacy & Security**, scroll to the security section, and choose **Open Anyway**. Confirm the prompt and complete the installation. The installed app may require the same steps when opened for the first time. For the `.zip`, extract it and follow the same process when opening the app.

These steps create an exception for the selected software. See [Apple's instructions for opening apps safely](https://support.apple.com/en-us/102445). A checksum match does not prove that software is safe.

---

## Building from scratches

To build and run the initial window with Xcode and Swift installed:

```sh
cargo build --manifest-path core/Cargo.toml
cd macos
swift run TheReader
```

To create the development app bundle recognized by Finder and the Dock:

```sh
./macos/build-app.sh
open macos/.build/TheReader.app
```

To generate a macOS installer that installs the app in `/Applications`:

```sh
./macos/build-installer.sh
open macos/.build/TheReader-0.3.1-macOS-arm64.pkg
```

The installer is not signed or notarized by Apple.

### Using theReader with Calibre

1. Install theReader in Applications and keep Calibre installed to open MOBI, AZW3, and AZW4 books.
2. In Finder, select an EPUB file and press `Command + I`. Under **Open with**, choose theReader and click **Change All**. Repeat for MOBI, AZW3, and AZW4 as desired.
3. Close Calibre and run the script below, providing the installation path. It disables Calibre's internal viewer for EPUB, MOBI, AZW3, and AZW4 while preserving the other formats. Alternatively, change these settings in Calibre under **Preferences → Interface → Behavior**.

   ```sh
   ./macos/configure-calibre.sh /Applications/calibre.app
   ```

   Use `./macos/configure-calibre.sh --help` for further instructions. To undo the change, re-enable the desired formats in Calibre's preferences.
4. Open a book from Calibre. To choose a specific format for a book, secondary-click **View**.

Calibre delegates formats that do not use its internal viewer to macOS. See the [Calibre manual](https://manual.calibre-ebook.com/en/gui.html#view) and [Apple's instructions for changing the default app](https://support.apple.com/guide/mac-help/mh35597/mac).

To open files using the Dock icon, run the `.app` bundle. When launched with `swift run`, the app forwards execution to that bundle if it has already been built. Rebuild the bundle after code changes. MOBI, AZW3, and AZW4 conversion uses Calibre installed at `/Applications/calibre.app`. The bundle is intended for development and is not yet ready for distribution.

The intended target is every Apple Silicon generation and the latest macOS release. The macOS 13 requirement declared in the package is provisional and does not yet implement that support policy; hardware and system requirements still need to be verified for distribution.
