# MiBee NVR Homebrew tap

Homebrew formulas and casks for [MiBee NVR](https://github.com/Mi-Bee-Studio/MiBeeNvr) (蜂录).

## Install

```sh
brew tap Mi-Bee-Studio/tap

# Server / CLI binary (macOS arm64+amd64, Linux amd64/arm64/armv7):
brew install mibee-nvr

# macOS desktop app (universal DMG):
brew install --cask mibee-nvr
```

Then open http://127.0.0.1:9090 (or run `mibee-nvr install` for the tray + autostart desktop setup).

## Updates

`Formula/mibee-nvr.rb` and `Casks/mibee-nvr.rb` are regenerated from the latest GitHub release by `.github/workflows/update.yml` (daily) or manually with `scripts/update.sh`.
