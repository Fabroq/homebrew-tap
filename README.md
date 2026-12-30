# Fabroq for Homebrew

If you use Homebrew, you can install the Fabroq command line app on a Mac with Apple silicon, or on Linux with an x86_64 or ARM64 processor:

```sh
brew install --cask fabroq/tap/fabroq
```

Fabroq helps you write and change code in your terminal. It doesn't include an AI model, so you connect it to a server that runs one, on your own computer or online. The server needs an OpenAI-compatible chat API, and its model has to support tool calls. [How to set it up](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md)

On Linux, Fabroq uses `bubblewrap` to isolate the commands you approve. If that doesn't work on your system, Fabroq tells you and asks before each command. [What Linux needs](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md#what-you-need)

To update, run `fabroq update`. To remove it, run `brew uninstall --cask fabroq`. Your conversations and settings stay. To move their usual folder, `~/.config/fabroq-cli`, to the Trash too, run `brew uninstall --zap --cask fabroq` instead. If you set `FABROQ_HOME` to keep them somewhere else, don't use `~/.local/share/fabroq-cli`, `~/.local/share/fabroq-cli.previous`, `~/.local/share/fabroq-python` or a folder inside one of them. Uninstalling Fabroq deletes these three folders.

## The Mac app

There's also a Fabroq app for your Mac, with chat windows and voice. It's separate from the command line app. It runs on macOS 12 or later, on Apple silicon and Intel. You need an invitation to use it. [How to ask for one](https://fabroq.com/#invitation)

```sh
brew install --cask fabroq/tap/fabroq-app
```

The app downloads new versions by itself. It updates when you choose Restart to update, or the next time you quit it. To remove the app, run `brew uninstall --cask fabroq-app`. Its data stays on your Mac. To move that to the Trash too, run `brew uninstall --zap --cask fabroq-app` instead.

Need help? Email contact@fabroq.com.
