cask "fabroq" do
  os macos: "macos", linux: "linux"

  version "0.14.0"
  sha256 arm:          "4b5e55456dad1948c9d38a2920e369213bde80abccc69e7cae192a240ea86d4b",
         arm64_linux:  "69f893fa2724d49ab1390c6acd49402efff15c6bc638ec1e4b40f1ab66a686bd",
         x86_64_linux: "056f502b2194f069f92e4a19ed5061c52602ddb84e1188f5a9788726ae6f1082"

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
