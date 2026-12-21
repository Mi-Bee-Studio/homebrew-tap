class MibeeNvr < Formula
  desc "Self-hosted NVR for ONVIF/GB28181 cameras with a web console"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeNvr"
  version "0.16.3"
  license "AGPL-3.0-only"

  on_macos do
    on_arm do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-arm64"
      sha256 "e706299e93d811d302d70e9c43f0ce6da12bcf320860a5b2d0cd32ef875b1c64"
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-darwin-amd64"
      sha256 "607373c6f6ab88db228e4dbe699561a282bfa11d813b2743b53955d1bcb879ff"
    end
  end

  on_linux do
    on_arm do
      if Hardware::CPU.arm? && Hardware::CPU.is_32_bit?
        url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-armv7"
        sha256 "07349ef85654cf5ccefc4689a825e7b35e7dc59a2fd37e89efadad3444751034"
      else
        url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-arm64"
        sha256 "28ecdcbfe94ca6c249e335a2382b41d616e5b752638fecedc6ab6e9a8f6192d1"
      end
    end
    on_intel do
      url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/mibee-nvr-amd64"
      sha256 "f01abcd4a0dc889381bee78b590e8edee71fb5fafa3df90301e9b815097fbc23"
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
