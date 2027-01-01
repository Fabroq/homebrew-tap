cask "fabroq" do
  os macos: "macos", linux: "linux"

  version "0.14.3"
  sha256 arm:          "5c358807c1cfa4772a4ddd8e452ce05b875557c1b102ba723a9aa2b612485bad",
         arm64_linux:  "f9e36e3ffe0a805996d8f996e71131d9fafb4e141975035b8034ecf3a42ce1a3",
         x86_64_linux: "b1de35d5ac9f9877860003af17fbb9ae6af8936a34635237f580c40e59e55aa6"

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
