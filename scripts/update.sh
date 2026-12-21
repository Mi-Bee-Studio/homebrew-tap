#!/usr/bin/env bash
# Regenerate Formula/mibee-nvr.rb and Casks/mibee-nvr.rb from the latest
# MiBee NVR GitHub release. Run by .github/workflows/update.yml (daily) or
# manually after a release: scripts/update.sh
set -euo pipefail
cd "$(dirname "$0")/.."

tag=$(gh api repos/Mi-Bee-Studio/MiBeeNvr/releases/latest --jq .tag_name)
version=${tag#v}
base="https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/${tag}"

if [ -f Formula/mibee-nvr.rb ] && grep -q "version \"${version}\"" Formula/mibee-nvr.rb; then
  echo "already at ${version}"
  exit 0
fi

tmp=$(mktemp -d)