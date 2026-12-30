cask "fabroq" do
  os macos: "macos", linux: "linux"

  version "0.13.30"
  sha256 arm:          "2377edd9472ee686c8c1f7a84b0d578ccc98d273bae73b1ea1da0616b89c16d1",
         arm64_linux:  "aa37d4ff1dfc7c78ed75d30290dff607b766ec1cc233d8a7027dbbcf8c316b1a",
         x86_64_linux: "68bc00b5950521a73243ee421771262bde5898ec29e8390c7bcf0dbff27a8572"

  on_macos do
    arch arm: "arm64"

    depends_on arch: :arm64
  end
  on_linux do
    arch arm: "aarch64", intel: "x86_64"
  end

  url "https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v#{version}/fabroq-cli-#{version}-#{os}-#{arch}.tar.gz"
  name "Fabroq CLI"
  desc "Write and change code in the terminal with the AI model you choose"
  homepage "https://github.com/loaitayem/fabroq-downloads"

  livecheck do
    url "https://github.com/loaitayem/fabroq-downloads"
    regex(/^cli[._-]v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  auto_updates true

  installer script: {
    executable: "fabroq-cli-#{version}-#{os}-#{arch}/install.sh",
  }

  uninstall script: {
    executable: "fabroq-cli-#{version}-#{os}-#{arch}/install.sh",
    args:       ["--uninstall"],
  }

  zap trash: "~/.config/fabroq-cli"

  caveats <<~EOS
    Fabroq is in ~/.local/bin. If your terminal can't find it, run
      export PATH="$HOME/.local/bin:$PATH"
    To keep it that way, add that line to your shell's startup file. That's
    usually ~/.zprofile on a Mac and ~/.bashrc on Linux.

    Fabroq doesn't include an AI model. It needs a server with an
    OpenAI-compatible chat API and a model that supports tool calls.
    How to set it up:
      https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md
  EOS
end
