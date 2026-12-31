class MibeeBell < Formula
  desc "Lightweight self-hosted alert hub with a web UI"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeBell"
  version "0.3.1"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-darwin-arm64"
      sha256 "247ba34f9ad5acd51fd2c8a29c326c35631a81db771e63f9ca26d3088d160bb4"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-darwin-amd64"
      sha256 "d54383e15c52d33f9e198592d6e9066964482ded1f82ecd90bd78d8e299b3734"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-arm64"
      sha256 "0388f6a2f8e2f9fca59ac6c6194ce6df21e820cd5e7cd591d9379818868cb528"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeBell/releases/download/v#{version}/mibee-bell-amd64"
      sha256 "8d35bb2860247a9e2c1febb74b11291e812f93959cb1c0030ee4e3b095316f66"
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
