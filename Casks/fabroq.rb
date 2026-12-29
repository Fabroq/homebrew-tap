cask "fabroq" do
  os macos: "macos", linux: "linux"

  version "0.13.28"
  sha256 arm:          "b94a47ea924e0ae73e00aa0ee928f046dc8ef9b93392de02acd11fa2fa77c277",
         arm64_linux:  "d103556e392a1529496771522daa2e21524cde09905910fc631a801e3e92db77",
         x86_64_linux: "f1bd67a317d5ee76df8938e9efe294f51d2c3c57ea847047730e68cf6dafe354"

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
