#!/usr/bin/env bash
# Regenerate Formula/mibee-nvr.rb and Casks/mibee-nvr.rb from the latest
# MiBee NVR GitHub release. Run by .github/workflows/update.yml (daily) or
# manually after a release: scripts/update.sh
set -euo pipefail
cd "$(dirname "$0")/.."

tag=$(gh api repos/Mi-Bee-Studio/MiBeeNvr/releases/latest --jq .tag_name)
version=${tag#v}

if [ -f Formula/mibee-nvr.rb ] && grep -q "version \"${version}\"" Formula/mibee-nvr.rb; then
  echo "already at ${version}"
  exit 0
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Hashes come from the release's checksums.txt (sha256sum format) so we never
# download the multi-megabyte binaries just to refresh the tap.
gh release download "$tag" --repo Mi-Bee-Studio/MiBeeNvr \
  --pattern checksums.txt --output "$tmp/checksums.txt" --clobber

sha_of() {
  local sum
  sum=$(awk -v f="$1" '$2 == f { print $1; exit }' "$tmp/checksums.txt")
  [[ "$sum" =~ ^[0-9a-f]{64}$ ]] || { echo "checksums.txt: no sha256 for $1" >&2; exit 1; }
  printf '%s' "$sum"
}

darwin_arm=$(sha_of mibee-nvr-darwin-arm64)
darwin_amd=$(sha_of mibee-nvr-darwin-amd64)
linux_armv7=$(sha_of mibee-nvr-armv7)
linux_arm64=$(sha_of mibee-nvr-arm64)
linux_amd=$(sha_of mibee-nvr-amd64)

# checksums.txt is built before the desktop job attaches the DMG, so the DMG
# entry is often absent - fall back to hashing the asset directly.
dmg_asset="MiBeeNVR-v${version}-macOS-universal.dmg"
dmg=$(awk -v f="$dmg_asset" '$2 == f { print $1; exit }' "$tmp/checksums.txt")
if [[ ! "$dmg" =~ ^[0-9a-f]{64}$ ]]; then
  echo "checksums.txt missing ${dmg_asset}; hashing the DMG directly" >&2
  gh release download "$tag" --repo Mi-Bee-Studio/MiBeeNvr \
    --pattern "$dmg_asset" --output "$tmp/app.dmg" --clobber
  dmg=$(sha256sum "$tmp/app.dmg" | awk '{print $1}')
fi

# Ruby interpolates version into the download URLs (#{version}), so only the
# version and sha lines change between releases; everything below is a fixed
# template. Bash leaves #{...} untouched inside an unquoted heredoc.
cat > Formula/mibee-nvr.rb <<EOF
class MibeeNvr < Formula
  desc "Self-hosted NVR for ONVIF/GB28181 cameras with a web console"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeNvr"
  version "${version}"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-arm64"
      sha256 "${darwin_arm}"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-amd64"
      sha256 "${darwin_amd}"
    end
  end

  on_linux do
    on_arm do
      if Hardware::CPU.arm? && Hardware::CPU.is_32_bit?
        url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-armv7"
        sha256 "${linux_armv7}"
      else
        url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-arm64"
        sha256 "${linux_arm64}"
      end
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-amd64"
      sha256 "${linux_amd}"
    end
  end

  def install
    bin.install Dir["mibee-nvr-*"].first => "mibee-nvr"
  end

  def caveats
    <<~EOS
      Start the server with your config file:  mibee-nvr -config mibee-nvr.yaml
      Desktop (tray + autostart) install:      mibee-nvr install
      The web console listens on http://127.0.0.1:9090 by default.
    EOS
  end

  test do
    assert_match "MiBee NVR version", shell_output("#{bin}/mibee-nvr --version")
  end
end
EOF

cat > Casks/mibee-nvr.rb <<EOF
cask "mibee-nvr" do
  version "${version}"
  sha256 "${dmg}"

  url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/MiBeeNVR-v#{version}-macOS-universal.dmg"
  name "MiBee NVR"
  desc "Self-hosted NVR for ONVIF/GB28181 cameras with a web console"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeNvr"

  app "MiBeeNVR.app"
end
EOF

echo "regenerated for ${tag}"
