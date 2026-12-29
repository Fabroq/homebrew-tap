cask "fabroq" do
  version "0.13.25"
  sha256 "c1fe0517eeaf670f419cfcb3b578bfc92be64f175787d092f76771609dd11684"

  url "https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v#{version}/fabroq-cli-#{version}-macos-arm64.tar.gz"
  name "Fabroq CLI"
  desc "Write and change code in the terminal with the AI model you choose"
  homepage "https://github.com/loaitayem/fabroq-downloads"

  livecheck do
    url "https://github.com/loaitayem/fabroq-downloads"
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  auto_updates true
  depends_on arch: :arm64

  installer script: {
    executable: "fabroq-cli-#{version}-macos-arm64/install.sh",
  }

  uninstall script: {
    executable: "fabroq-cli-#{version}-macos-arm64/install.sh",
    args:       ["--uninstall"],
  }

  zap trash: "~/.config/fabroq-cli"

  caveats <<~EOS
    Fabroq is in ~/.local/bin. If your terminal can't find it, run
      export PATH="$HOME/.local/bin:$PATH"
    To keep it that way with the Mac's standard Terminal settings, add that
    line to ~/.zprofile. If you changed your shell, use its startup file.

    Fabroq doesn't include an AI model. It needs an OpenAI-compatible
    server and a model that supports tool calls. How to set it up:
      https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md
  EOS
end
