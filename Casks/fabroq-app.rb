cask "fabroq-app" do
  arch arm: "-arm64"

  version "0.1.125"
  sha256 arm:   "4803b9b33e9616f8f89f40848fb1a07d44810858649e83d43cf76ced3442a36a",
         intel: "a827f2ebb946aa105c6c7f1031d35487e58ffcf9985a61d4a45b997b846432f0"

  url "https://github.com/loaitayem/fabroq-downloads/releases/download/v#{version}/Fabroq-#{version}#{arch}.dmg"
  name "Fabroq"
  desc "AI assistant for chatting, writing and asking questions by voice"
  homepage "https://github.com/loaitayem/fabroq-downloads"

  livecheck do
    url "https://github.com/loaitayem/fabroq-downloads"
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :monterey

  app "Fabroq.app"

  uninstall quit: "io.fabroq.app"

  zap trash: [
    "~/Library/Application Support/fabroq-desktop",
    "~/Library/Caches/fabroq-desktop-updater",
    "~/Library/Caches/io.fabroq.app",
    "~/Library/Caches/io.fabroq.app.ShipIt",
    "~/Library/HTTPStorages/io.fabroq.app",
    "~/Library/Preferences/io.fabroq.app.plist",
    "~/Library/Saved Application State/io.fabroq.app.savedState",
  ]

  caveats <<~EOS
    You need an invitation to use Fabroq. How to ask for one:
      https://fabroq.com/#invitation
  EOS
end
