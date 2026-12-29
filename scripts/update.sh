#!/usr/bin/env bash
# Regenerate the tap's formulas and the mibee-nvr cask from the latest GitHub
# release of each package. Run by .github/workflows/update.yml (daily) or
# manually after a release: scripts/update.sh
#
# Packages:
#   mibee-nvr     — formula (mac arm64/amd64, linux arm64/amd64/armv7) + cask
#                   (universal DMG). Sums: checksums.txt.
#   mibee-steward — headless Go monitoring center; formula only (darwin
#                   arm64/amd64, linux arm64/amd64). Sums: SHA256SUMS.center.
#   mibee-bell    — headless Go alert hub; formula only (same shape as
#                   steward). Sums: checksums.txt.
#
# Hashes come from each release's checksum file (sha256sum format), so we
# never download the multi-megabyte binaries. A package whose latest release
# does not carry every asset its formula needs (e.g. mibee-steward /
# mibee-bell before their first channel-enabled release) is skipped with a
# notice — never an error — so the daily run stays green and the tap keeps
# the previous formula.
set -euo pipefail
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

skipped=""

# sha_of <sums-file> <asset> — prints the sha256, or exits 2 when the sums
# file has no entry for the asset (caller decides whether that is fatal).
sha_of() {
  local sum
  sum=$(awk -v f="$2" '$2 == f { print $1; exit }' "$1")
  [[ "$sum" =~ ^[0-9a-f]{64}$ ]] || return 2
  printf '%s' "$sum"
}

# skip <package> <reason>
skip() {
  echo "::notice::$1: $2 — keeping the current formula/cask" >&2
  skipped="$skipped $1"
}

# update_nvr — the original single-package logic: 5-binary formula (incl.
# linux armv7) + the DMG cask. checksums.txt is built before the desktop job
# attaches the DMG, so the DMG entry is often absent — fall back to hashing
# the asset directly.
update_nvr() {
  local tag version mac_arm mac_amd linux_armv7 linux_arm64 linux_amd dmg dmg_asset
  tag=$(gh api repos/Mi-Bee-Studio/MiBeeNvr/releases/latest --jq .tag_name)
  version=${tag#v}
  if [ -f Formula/mibee-nvr.rb ] && grep -q "version \"${version}\"" Formula/mibee-nvr.rb; then
    echo "mibee-nvr: already at ${version}"
    return 0
  fi
  gh release download "$tag" --repo Mi-Bee-Studio/MiBeeNvr \
    --pattern checksums.txt --output "$tmp/nvr.sums" --clobber
  mac_arm=$(sha_of "$tmp/nvr.sums" mibee-nvr-darwin-arm64) || { skip mibee-nvr "no darwin-arm64 in checksums.txt"; return 0; }
  mac_amd=$(sha_of "$tmp/nvr.sums" mibee-nvr-darwin-amd64) || { skip mibee-nvr "no darwin-amd64 in checksums.txt"; return 0; }
  linux_armv7=$(sha_of "$tmp/nvr.sums" mibee-nvr-armv7) || { skip mibee-nvr "no armv7 in checksums.txt"; return 0; }
  linux_arm64=$(sha_of "$tmp/nvr.sums" mibee-nvr-arm64) || { skip mibee-nvr "no arm64 in checksums.txt"; return 0; }
  linux_amd=$(sha_of "$tmp/nvr.sums" mibee-nvr-amd64) || { skip mibee-nvr "no amd64 in checksums.txt"; return 0; }
  dmg_asset="MiBeeNVR-v${version}-macOS-universal.dmg"
  dmg=$(awk -v f="$dmg_asset" '$2 == f { print $1; exit }' "$tmp/nvr.sums")
  if [[ ! "$dmg" =~ ^[0-9a-f]{64}$ ]]; then
    echo "checksums.txt missing ${dmg_asset}; hashing the DMG directly" >&2
    gh release download "$tag" --repo Mi-Bee-Studio/MiBeeNvr \
      --pattern "$dmg_asset" --output "$tmp/app.dmg" --clobber
    dmg=$(sha256sum "$tmp/app.dmg" | awk '{print $1}')
  fi

  # Ruby interpolates version into the download URLs (#{version}), so only
  # the version and sha lines change between releases; everything below is a
  # fixed template. Bash leaves #{...} untouched inside an unquoted heredoc.
  cat > Formula/mibee-nvr.rb <<EOF
class MibeeNvr < Formula
  desc "Self-hosted NVR for ONVIF/GB28181 cameras with a web console"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeNvr"
  version "${version}"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-arm64"
      sha256 "${mac_arm}"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-amd64"
      sha256 "${mac_amd}"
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
  echo "mibee-nvr: regenerated for ${tag}"
}

# update_headless <repo> <formula-bin> <class> <desc> <sums-asset> <lin-prefix>
# The steward/bell shape: one headless Go binary per platform, formula only.
# <lin-prefix> is "linux-" for repos that os-prefix every asset (Steward)
# and "" for repos whose linux assets carry no os segment (Bell legacy).
update_headless() {
  local repo=$1 bin=$2 class=$3 desc=$4 sums_asset=$5 lin_prefix=$6
  local tag version sums mac_arm mac_amd lin_arm lin_amd
  local lin_arm_asset="${bin}${lin_prefix}-arm64"
  local lin_amd_asset="${bin}${lin_prefix}-amd64"
  tag=$(gh api "repos/Mi-Bee-Studio/${repo}/releases/latest" --jq .tag_name)
  version=${tag#v}
  if [ -f "Formula/${bin}.rb" ] && grep -q "version \"${version}\"" "Formula/${bin}.rb"; then
    echo "${bin}: already at ${version}"
    return 0
  fi
  if ! gh release download "$tag" --repo "Mi-Bee-Studio/${repo}" \
      --pattern "$sums_asset" --output "$tmp/${bin}.sums" --clobber 2>/dev/null; then
    skip "${bin}" "latest release has no ${sums_asset}"
    return 0
  fi
  sums="$tmp/${bin}.sums"
  # The darwin assets only exist from the first channel-enabled release on;
  # their absence means the release predates the channel work — skip.
  mac_arm=$(sha_of "$sums" "${bin}-darwin-arm64") || { skip "${bin}" "no ${bin}-darwin-arm64 in ${sums_asset}"; return 0; }
  mac_amd=$(sha_of "$sums" "${bin}-darwin-amd64") || { skip "${bin}" "no ${bin}-darwin-amd64 in ${sums_asset}"; return 0; }
  lin_arm=$(sha_of "$sums" "${lin_arm_asset}") || { skip "${bin}" "no ${lin_arm_asset} in ${sums_asset}"; return 0; }
  lin_amd=$(sha_of "$sums" "${lin_amd_asset}") || { skip "${bin}" "no ${lin_amd_asset} in ${sums_asset}"; return 0; }

  cat > "Formula/${bin}.rb" <<EOF
class ${class} < Formula
  desc "${desc}"
  homepage "https://github.com/Mi-Bee-Studio/${repo}"
  version "${version}"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/${repo}/releases/download/v#{version}/${bin}-darwin-arm64"
      sha256 "${mac_arm}"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/${repo}/releases/download/v#{version}/${bin}-darwin-amd64"
      sha256 "${mac_amd}"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/${repo}/releases/download/v#{version}/${lin_arm_asset}"
      sha256 "${lin_arm}"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/${repo}/releases/download/v#{version}/${lin_amd_asset}"
      sha256 "${lin_amd}"
    end
  end

  def install
    bin.install Dir["${bin}-*"].first => "${bin}"
  end

  test do
    # Go's flag package treats -version and --version identically; both
    # binaries print their name and version on it.
    assert_match "${bin}", shell_output("#{bin}/${bin} -version")
  end
end
EOF
  echo "${bin}: regenerated for ${tag}"
}

update_nvr
update_headless MiBeeSteward mibee-steward MibeeSteward \
  "Self-hosted monitoring center for MiBee devices with an embedded web console" \
  SHA256SUMS.center "-linux"
update_headless MiBeeBell mibee-bell MibeeBell \
  "Lightweight self-hosted alert hub with a web UI" \
  checksums.txt ""

if [ -n "$skipped" ]; then
  echo "skipped:${skipped}"
fi
