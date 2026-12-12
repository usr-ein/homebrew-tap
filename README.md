# usr-ein/tap

Personal [Homebrew](https://brew.sh/) formulae.

| Formula | What |
|---------|------|
| `wit` | [Wiimms ISO Tools](https://wit.wiimm.de/) v3.05a: `wit`, `wwt` and `wdf` to list, convert and patch Wii and GameCube disc images (official macOS universal binaries) |

```sh
brew install usr-ein/tap/wit
```

## Notes on `wit`

- It installs the official prebuilt macOS archive from wit.wiimm.de. It runs on
  Apple Silicon and Intel. It is macOS only.
- The arm64 binaries in that archive have an invalid code signature, and macOS
  kills them on launch. The formula re-signs them ad-hoc during install.
- On macOS the binaries look for the title database only in
  `/usr/local/share/wit` and the current directory. `wit` and `wwt` are
  therefore small wrappers that pass the bundled `titles.txt` through
  `WIT_OPT` / `WWT_OPT`. Your own `WIT_OPT` / `WWT_OPT` still apply on top, so
  `-T/` turns the bundled list off.
- `brew livecheck usr-ein/tap/wit` checks the download page for new releases.
