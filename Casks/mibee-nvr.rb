cask "mibee-nvr" do
  version "0.16.3"
  sha256 "c95919c53c6400ca9982f94eb610285f8e9d741f48353afa0436374b8ed5b1a2"

  url "https://github.com/Mi-Bee-Studio/MiBeeNvr/releases/download/v#{version}/MiBeeNVR-v#{version}-macOS-universal.dmg"
  name "MiBee NVR"
  desc "Self-hosted NVR for ONVIF/GB28181 cameras with a web console"
  homepage "https://github.com/Mi-Bee-Studio/MiBeeNvr"

  app "MiBeeNVR.app"
end
