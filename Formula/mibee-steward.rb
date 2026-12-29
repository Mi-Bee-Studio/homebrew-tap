class MibeeSteward < Formula
  desc "Self-hosted monitoring center for MiBee devices with an embedded web console"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeSteward"
  version "0.11.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeSteward/releases/download/v#{version}/mibee-steward-darwin-arm64"
      sha256 "09b5734ffa53edc012c527be1ecb413a0538480e285c80be225ef8c16fb3a650"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeSteward/releases/download/v#{version}/mibee-steward-darwin-amd64"
      sha256 "15eb56c43f47f36430eefca71d59e225cbf40bdd78fcb8cc6f6866696f8927a6"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeSteward/releases/download/v#{version}/mibee-steward-linux-arm64"
      sha256 "175c0c4118935d811e5e137dc8f5fff1afc5d70b0ee1752d55ce87d5e8ccd988"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeSteward/releases/download/v#{version}/mibee-steward-linux-amd64"
      sha256 "ada6e4137f4a634070174dab23fe40d503c99640087991393cafbe88c21768d8"
    end
  end

  def install
    bin.install Dir["mibee-steward-*"].first => "mibee-steward"
  end

  test do
    # Go's flag package treats -version and --version identically; both
    # binaries print their name and version on it.
    assert_match "mibee-steward", shell_output("#{bin}/mibee-steward -version")
  end
end
