class MibeeBell < Formula
  desc "Lightweight self-hosted alert hub with a web UI"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeBell"
  version "0.3.0"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-darwin-arm64"
      sha256 "6a2e9b64ab5759fac927f665bb679e9d0989e30f8f20e3669dd54e9cef071aac"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-darwin-amd64"
      sha256 "6494203a245eeed44277c75c7062a096d02ca63c4966f75935d4b0daca2858e9"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-arm64"
      sha256 "3b18641894049f774a2124b0f288a98a08690ac5958fa839a8f0f56dd42bba00"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-amd64"
      sha256 "8735a6d87fa622dfdd77080df1c00ab14c2e80eb06a8aae3d5461a0a0331112d"
    end
  end

  def install
    bin.install Dir["mibee-bell-*"].first => "mibee-bell"
  end

  test do
    # Go's flag package treats -version and --version identically; both
    # binaries print their name and version on it.
    assert_match "mibee-bell", shell_output("#{bin}/mibee-bell -version")
  end
end
