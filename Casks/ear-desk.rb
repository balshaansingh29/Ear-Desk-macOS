cask "ear-desk" do
  version "2.0.0"
  sha256 "72a5e947cea5f2c7c81683e449ac6d6de712d26fcba534bc59ebaf079d8dde34"

  url "https://github.com/balshaansingh29/Ear-Desk-macOS/releases/download/v#{version}/Ear-Desk-macOS-v#{version}.dmg"
  name "Ear-Desk"
  desc "Native menu bar companion for Nothing and CMF audio gear on macOS"
  homepage "https://github.com/balshaansingh29/Ear-Desk-macOS"

  auto_updates true
  depends_on macos: ">= :ventura"

  app "Ear-Desk.app"

  zap trash: [
    "~/Library/Preferences/app.eardesk.mac.plist",
    "~/Library/Application Support/Ear-Desk",
    "~/Library/Caches/app.eardesk.mac",
  ]
end
