class MibeeNvr < Formula
  desc "Self-hosted NVR for ONVIF/GB28181 cameras with a web console"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeNvr"
  version "0.17.1"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-arm64"
      sha256 "3013b4023197cbf2486c1fe292a3bc1f10b42628992d42f4cc3e0842e2cb9ab6"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-amd64"
      sha256 "49181b7f2f093806f5af68c7b2766a966ce92a7fdd9978326eb7022ed5b108f0"
    end
  end

  on_linux do
    on_arm do
      if Hardware::CPU.arm? && Hardware::CPU.is_32_bit?
        url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-armv7"
        sha256 "89d281679c758cb3ad7e4f917e23e04339e95f7606ff7da6dd5fa8bd1a1f2e8c"
      else
        url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-arm64"
        sha256 "e558b6492e75aa743c1a197c651c95d52e98c0367fa88425f5685b68b30e03d1"
      end
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-amd64"
      sha256 "47c67ac9a725f1720f88cd16faeec0b5ee8772719a30816349b451d4afd50544"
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
