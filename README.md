# Fabroq for Homebrew

If you use Homebrew, you can install the Fabroq command line app on a Mac with Apple silicon, or on Linux with an x86_64 or ARM64 processor:

```sh
brew install --cask fabroq/tap/fabroq
```

Fabroq helps you write and change code in your terminal. It doesn't include an AI model, so you connect it to a server that runs one, on your own computer or online. The server needs an OpenAI-compatible chat API, and its model has to support tool calls. [How to set it up](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md)

On Linux, Fabroq uses `bubblewrap` to isolate the commands you approve. If that doesn't work on your system, Fabroq tells you and asks before each command. [What Linux needs](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md#what-you-need)

To update, run `fabroq update`. To remove it, run `brew uninstall --cask fabroq`. Your conversations and settings stay. To move their usual folder, `~/.config/fabroq-cli`, to the Trash too, run `brew uninstall --zap --cask fabroq` instead. If you set `FABROQ_HOME` to keep them somewhere else, don't use `~/.local/share/fabroq-cli`, `~/.local/share/fabroq-cli.previous`, `~/.local/share/fabroq-python` or a folder inside one of them. Uninstalling Fabroq deletes these three folders.

Need help? Email contact@fabroq.com.
