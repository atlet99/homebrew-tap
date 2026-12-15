cask "prisma-desk" do
  arch arm: "aarch64", intel: "x64"

  version "1.3.2"
  sha256 arm:   "ce61c34593ab58d1ed94f8659d3feab88bb260a49ef162d2652e04f81e297b1e",
         intel: "b1af421ea96b1672268dd57772350386679d361613fd5592fffdcf414a8e08fd"

  url "https://github.com/Sheinices/prisma-desk/releases/download/v#{version}/Prisma_#{version}_#{arch}.dmg"
  name "Prisma Desk"
  desc "Desktop client for Prisma with built-in TorrServer and video player"
  homepage "https://github.com/Sheinices/prisma-desk"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on :macos

  app "Prisma.app"

  zap trash: [
    "~/Library/Application Support/com.prisma.desktop",
    "~/Library/Caches/com.prisma.desktop",
    "~/Library/Logs/com.prisma.desktop",
    "~/Library/Preferences/com.prisma.desktop.plist",
    "~/Library/Saved Application State/com.prisma.desktop.savedState",
    "~/Library/WebKit/com.prisma.desktop",
  ]
end
