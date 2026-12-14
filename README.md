![theReader: an open book with a bookmark on a paper and orange background](docs/images/thereader-banner.png)

# theReader

[Português (Brasil)](README-pt.md) · [Download for macOS](https://github.com/cquintella/theReader/releases/latest) · [Website](https://www.intelliurb.com/theReader)

Have you ever felt that most ebook readers are clumsy and unattractive, lack features to help you find information, and make reading dense material a burden? That’s why I developed this product: to help me read without interruption.

theReader is an open-source ebook reader with a Rust core and a native macOS interface. The current release supports EPUB and can open MOBI, AZW3, and AZW4 through Calibre conversion. Reading themes, bookmarks, highlights, notes, and keyboard shortcuts are available. DRM-protected books are not supported; AZW4 conversion may change the original layout and still needs validation with real books.

## Download and install on macOS

The published release is for **Apple Silicon**. The app and installer are not signed with an Apple Developer ID or notarized. Apple has not approved the app, and it will not be submitted for Apple approval.

1. Open the [latest release](https://github.com/cquintella/theReader/releases/latest) and download the `.pkg` installer. A `.zip` containing the app and a checksum file are also available.
2. Verify the file as described below before opening it.
3. Open the `.pkg` in Finder. If macOS blocks it, open **System Settings → Privacy & Security**, scroll to the security section, and click **Open Anyway**. Confirm the prompt, then complete the installation.
4. Open theReader from Applications. If macOS blocks the app on its first launch, repeat the **Privacy & Security → Open Anyway** procedure for the app.

For the `.zip`, extract it first and apply the same procedure when opening the app. These steps create an exception for the selected software; they do not require disabling Gatekeeper for the whole system. See [Apple’s instructions](https://support.apple.com/en-us/102445).

### Verify the download

In Terminal, calculate the SHA-256 hash of the downloaded file. For the published **0.3.2** installer in Downloads:

```sh
shasum -a 256 ~/Downloads/TheReader-0.3.2-macOS-arm64.pkg
```

The resulting hash must match:

```text
a53d6ab55fd843adfb57d6e917b94ab68d56003f9340723bb8940acfea2ca7ac
```

For the 0.3.2 `.zip`, run `shasum -a 256 ~/Downloads/TheReader-0.3.2-macOS-arm64.zip`. Its expected hash is:

```text
82afaab41aa8843def83c27ffafa6d11f2a78bce57d0999429d7a63c92f5c47e
```

If the hashes differ, do not open the file. Download it again. These values apply only to 0.3.2; use the checksum file in the relevant release for other versions. A matching checksum confirms consistency with the published value, but does not establish authenticity or replace a digital signature or Apple notarization.

## Using theReader

Open a book with **File → Open Book**, `Command + O`, or by dragging an EPUB, MOBI, AZW3, or AZW4 file onto the window or Dock icon. Calibre is required for MOBI, AZW3, and AZW4 and must be installed at `/Applications/calibre.app`. Use the reader’s **Help** menu for the manual in English or Portuguese.

To use theReader instead of Calibre’s internal viewer:

1. In Finder, select a file of the desired format, press `Command + I`, choose theReader under **Open with**, and click **Change All**. Repeat for each format.
2. Close Calibre and run `./macos/configure-calibre.sh /Applications/calibre.app` from the project directory. The script disables Calibre’s internal viewer for EPUB, MOBI, AZW3, and AZW4. Alternatively, change the formats under Calibre’s **Preferences → Interface → Behavior**.
3. Open a book from Calibre. Use `./macos/configure-calibre.sh --help` for details and reversal instructions.

Calibre passes these formats to the macOS default application. See the [Calibre manual](https://manual.calibre-ebook.com/en/gui.html#view) and [Apple’s instructions for changing the default app](https://support.apple.com/guide/mac-help/mh35597/mac).

## Project

The app is under development. Its development process was an experiment that followed Waterfall with the V-Model and traceable requirements. A Windows desktop interface is being explored separately and is not part of the published macOS release. A Pro version with advanced AI integration is planned; beta registration is not yet available.

The project uses the [Mozilla Public License 2.0](LICENSE). See the [specification](docs/especificacao.md), [roadmap](docs/roadmap.md), and [visual identity manual](docs/identidade-visual.md) (Portuguese).

To build the macOS app from source with Rust, Xcode, and Swift installed:

```sh
./macos/build-app.sh
open macos/.build/TheReader.app
```

To build the local installer, run `./macos/build-installer.sh`. The development bundle and installer are not notarized.
