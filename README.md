# Fabroq for Homebrew

Install the Fabroq command line app on a Mac with Apple silicon:

```sh
brew install --cask fabroq/tap/fabroq
```

Fabroq helps you write and change code in your terminal. It doesn't include an AI model, so you connect it to a server that runs one, on your own computer or online. The server has to be OpenAI-compatible, and its model has to support tool calls. [How to set it up](https://github.com/loaitayem/fabroq-downloads/blob/main/install/CLI.md)

To update, run `fabroq update`. To remove it, run `brew uninstall --cask fabroq`. Your conversations and settings stay. To move their usual folder, `~/.config/fabroq-cli`, to the Trash too, run `brew uninstall --zap --cask fabroq` instead. If you set `FABROQ_HOME` to a folder of your own, that folder is left alone.

Need help? Email contact@fabroq.com.
