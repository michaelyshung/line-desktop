# line-desktop

Run the **official LINE for Windows** desktop app on Linux, set up like a normal
app: menu entry, icon, autostart, and fixes for the problems LINE has under Wine.

LINE for Chrome (the browser extension) ends on **26 January 2027**, and LINE has
never had a Linux client. This tool installs LINE's own Windows app from LINE's
own server into a private Wine prefix, and patches around what breaks.

> Unofficial. Not affiliated with or endorsed by LY Corporation or the Wine
> project. LINE is a trademark of LY Corporation.

## Solves

- **"Security verification failed. The following file failed security
  verification: File: C:\windows\syswow64\gdiplus.dll Reason: NO_SIGNATURE"**
  when running `LineInst.exe` or LINE under Wine. This also happens with
  Microsoft's real `gdiplus.dll` from winetricks. See [DLL signing](#dll-signing).
- **Ghost window / shadow frame left on screen** after clicking away from LINE:
  a blank translucent box or border, the size of LINE's window, that stays on top
  of other apps. See [Window shadows](#window-shadows).
- **Blurry, odd-looking, or boxed (tofu) fonts** for English, Japanese, Chinese
  and Korean text.
- **LINE for Chrome shutting down** (January 2027) with no Linux client to
  replace it.

Tested with LINE 26.6.0.4004, Wine 11.0 (WineHQ stable), and Linux Mint 22.3
(Cinnamon, X11). Chat, stickers, photos and login work. Voice/video calls
haven't been tested.

## Install

### 1. Install Wine and tools (one time)

You need Wine 10 or newer (WineHQ stable recommended; Ubuntu/Mint's Wine 9.0 has
reported LINE bugs) plus `osslsigncode`. On Ubuntu 24.04 / Linux Mint 22 and
other Ubuntu-based distros:

```bash
git clone https://github.com/michaelyshung/line-desktop.git
cd line-desktop
bash install-wine.sh
```

`install-wine.sh` adds WineHQ's apt repository and installs `winehq-stable`,
`winetricks`, `icoutils` and `osslsigncode` (it asks for your password).
On other distros, install the same packages yourself. `winetricks` (Visual C++
runtime) and `icoutils` (LINE's icon in your menu) are optional. You also need
CJK fonts for Asian text (`fonts-noto-cjk` on Ubuntu/Mint), and Symbola for
emoji (`fonts-symbola`).

### 2. Set up LINE

```bash
./line-desktop setup
```

This creates a Wine prefix in `~/.local/share/line-desktop/prefix`, applies the
fixes below, downloads the official installer from `desktop.line-scdn.net`,
checks that it's signed by LY Corporation, and runs it. Click through the
installer. At the end, `line-desktop` copies itself to `~/.local/bin` and adds
**LINE** to your app menu.

Log in with the QR code (LINE on your phone → Home → QR scanner) or with email
and password. LINE allows one PC login at a time, so logging in here may sign
out LINE for Chrome.

## Commands

| Command | What it does |
|---|---|
| `line-desktop run` | Start LINE (the menu entry runs this) |
| `line-desktop autostart on\|off` | Start LINE when you log in |
| `line-desktop fix` | Re-apply font/DPI/Windows-10 settings and re-sign DLLs |
| `line-desktop kill` | Force-quit LINE if it hangs |
| `line-desktop reinstall [--installer FILE]` | Repair, or install a specific LINE version |
| `line-desktop winecfg` | Wine settings for the LINE prefix |
| `line-desktop doctor` | Show status and the end of the log |
| `line-desktop uninstall` | Remove the menu entry, and optionally the prefix |

Settings via environment variables:

- `LINE_CJK_FONT`: the CJK font. By default it's Noto Sans CJK matching your
  locale, e.g. `Noto Sans CJK HK`.
- `LINE_UI_FONT`: the font used in place of Segoe UI, LINE's Latin UI font.
  By default it's Noto Sans.
- `LINE_DPI`: UI scale, e.g. `120` or `144`. By default it's your `Xft.dpi`.
  Run `LINE_DPI=144 line-desktop fix` to change it.
- `LINE_KEEP_SHADOWS=1`: don't run the shadow helper.
- `LINE_WINEPREFIX`: a different prefix location.

## How it works

### DLL signing

LINE's installer and app check that Windows system DLLs (gdiplus.dll,
crypt32.dll, ...) carry a signature from "Microsoft Windows", and stop with
`NO_SIGNATURE` if they don't. Under a Wine trace, the installer calls
`WinVerifyTrust` on `C:\windows\syswow64\gdiplus.dll` and gets
`TRUST_E_NOSIGNATURE` (0x800B0100) back. Windows signs its system files through
catalog files rather than embedded signatures, and Wine doesn't do catalog
verification. So even Microsoft's own DLLs fail under Wine.

`line-desktop` signs the DLL copies **inside LINE's private Wine prefix** with a
locally generated, self-signed certificate whose subject is "Microsoft Windows".

- The certificate is **not** issued by Microsoft and isn't added to any trust
  store, so it has no effect outside the prefix. Don't import it anywhere. It
  lives in `~/.local/share/line-desktop/signing/`.
- System Wine and LINE's own files are not modified.
- After a Wine upgrade, `line-desktop run` refreshes the prefix and signs the
  DLLs again automatically.

This sidesteps LINE's integrity check. It's unofficial and may stop working if
LINE changes that check.

### Window shadows

LINE draws its window shadow, which is also its resize border, as 8 thin
separate windows around the main window. Under Wine these are override-redirect
windows, so the window manager can't stack them, and they stay above every
other app. Making them transparent isn't enough: the compositor keeps drawing a
translucent box with a drop shadow.

`hide-shadows.py`, started by `line-desktop run`, unmaps those windows whenever
LINE isn't the active window and maps them back when it is, so you can still
drag LINE's edges to resize it. It uses only Python's standard library and
libX11, and exits by itself when LINE quits.

### Fonts

LINE (Qt 6, DirectWrite) asks for Segoe UI and Yu Gothic UI. They are mapped to
Noto Sans and Noto Sans CJK (and the Chinese/Korean Windows fonts to the matching
Noto Sans CJK variants) through Wine's `Fonts\Replacements`, which DirectWrite
can see. Text smoothing and DPI follow your desktop's Xft settings. Emoji use
Symbola, and `line-desktop` tries to keep colour emoji fonts away from Wine,
because they're reported to crash LINE.

## Troubleshooting

- `line-desktop doctor` shows what's installed. Logs go to
  `~/.local/share/line-desktop/line.log`.
- `NO_SIGNATURE` comes back after an update: run `line-desktop fix`.
- Chinese/Japanese text shows as boxes: install `fonts-noto-cjk`, then
  run `line-desktop fix`.
- LINE updates itself. If an update breaks under Wine, get an older
  `LineInst.exe` and run `line-desktop reinstall --installer /path/to/LineInst.exe`.

## Credits

The DLL-signing and shadow-hiding ideas come from
[xullul/line-linux](https://github.com/xullul/line-linux), which takes a similar
approach.

## License

MIT
