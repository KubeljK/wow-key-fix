# wow-key-fix

Stops the **WoW Forever Mac client from crashing** when you press Š, Č, Ž, Ć or Đ on a Slovenian or Croatian keyboard.

The Mac client crashes (`ERROR #132`, `EXC_BAD_ACCESS`) when it handles keys that type non-ASCII characters. Switching macOS to the US layout stops the crashes, but then everything else is awkward to type. wow-key-fix remaps only those keys, and only while WoW is the front app. Every other app keeps your normal layout.

| Key (Slovenian layout) | In WoW it becomes |
|---|---|
| Š (right of P) | S |
| Đ (right of Š) | F13 |
| Č (right of L) | F14 |
| Ć (right of Č) | F15 |
| Ž (left of Return) | F16 |
| “ (left of 1) | F17 |

You can bind F13–F17 to anything in WoW's Key Bindings.

## Install

Open **Terminal** and paste:

```bash
curl -fsSL https://raw.githubusercontent.com/KubeljK/wow-key-fix/main/install.sh | bash
```

You should see `wow-key-fix is installed and running.` It starts automatically every time you log in. Nothing else to do.

Requirements: macOS 13 (Ventura) or newer, Apple Silicon or Intel Mac.

## Check that it works

In WoW, open **Options → Key Bindings**, click a binding and press Š: it shows **S**. Press Č: it shows **F14**.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/KubeljK/wow-key-fix/main/uninstall.sh | bash
```

## How it works

A tiny background program (`Sources/wow-key-fix.swift`, about 60 lines) watches which app is in front. When WoW comes to the front, it turns on macOS's built-in key remapping (`hidutil`), and when you switch away, it turns the remapping off again. That's all it does:

- It does not touch, read or modify the game or its files.
- It needs no Karabiner, no extra permissions and no admin password.
- It works at the keyboard level, like switching your keyboard layout. It doesn't inject anything into the game or automate anything.
- Its log is in `~/Library/Logs/wow-key-fix.log`.

## Limitations

- In WoW chat you can't type š, č, ž, ć or đ (those letters are exactly what crashes the client).
- It's made for the Slovenian and Croatian layouts. On other layouts the same physical keys get remapped, so don't install it there.
- If you use Karabiner-Elements, it may override this remapping.

## Build it yourself

Needs Xcode or the Command Line Tools (`xcode-select --install`):

```bash
git clone https://github.com/KubeljK/wow-key-fix.git
cd wow-key-fix
./build.sh      # universal binary in dist/
./install.sh    # installs your build instead of downloading one
```

Releases are built by GitHub Actions (`.github/workflows/release.yml`) when a `v*` tag is pushed. The installer checks the download against the release's SHA-256 checksum.

## Disclaimer

An unofficial, community fix. Not made by, endorsed by or affiliated with Blizzard Entertainment. World of Warcraft is a trademark of Blizzard Entertainment, Inc.

## License

[MIT](LICENSE)
