cask "fabroq" do
  os macos: "macos", linux: "linux"

  version "0.14.1"
  sha256 arm:          "955dc208a92150c7f0472365efe98806c9179fbaa177c1afbec09676ec4ef618",
         arm64_linux:  "6376e6526dd96dee0bad71f70e26257384c6a85d9a3e560e0bb4adf2090b90f0",
         x86_64_linux: "635dd714f5e9ab6488fad05d1f56c0ae6a7b7302da62749b1c299f08585a8cb7"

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
