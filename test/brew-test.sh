#!/bin/bash
# Named cases for this tap, in a throwaway Homebrew and home folder. macOS on Apple silicon. Run: test/brew-test.sh
W=$(cd "$(dirname "$0")/.." && pwd); S=${BREW_TEST_DIR:-$(mktemp -d /private/tmp/fabroq-tap.XXXXXX)}
case "$S" in /private/tmp/*|/tmp/*|/var/folders/*) ;; *) echo "S must be a temporary folder"; exit 2;; esac
[ -d "$S/brew" ] || git clone -q --depth 1 https://github.com/Homebrew/brew "$S/brew" || exit 2
rm -rf "$S/home"; mkdir -p "$S/home" "$S/tmp"; export HOME=$S/home HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_CACHE=$S/cache HOMEBREW_LOGS=$S/logs HOMEBREW_TEMP=$S/tmp PATH=$S/brew/bin:/usr/bin:/bin:/usr/sbin:/sbin
unset GH_TOKEN GITHUB_TOKEN HOMEBREW_GITHUB_API_TOKEN; T=$S/brew/Library/Taps/fabroq/homebrew-tap; F=$HOME/.local/bin/fabroq; C=$HOME/.config/fabroq-cli; L=$HOME/.local/share/fabroq-cli; bad=0
put() { rm -rf "$T"; mkdir -p "$T"; cp -R "$W/Casks" "$W/README.md" "$T/"; }
check() { if "$1"; then echo "PASS $1"; else echo "FAIL $1"; bad=1; tail -8 "$S/log"; fi; }
gone() { [ ! -e "$F" ] && [ ! -e "$L" ] && [ ! -e "$L.previous" ] && [ ! -e "$HOME/.local/share/fabroq-python" ]; }
kept() { [ "$(cat "$C/probe" 2>/dev/null)" = keep ]; }
seed() { mkdir -p "$C" && echo keep >"$C/probe"; }
known() { brew list --cask fabroq >/dev/null 2>&1; }
script() { curl -qfsSL -o "$S/cli.sh" "https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v$V/cli.sh" && sh "$S/cli.sh" >"$S/log" 2>&1; }
b() { brew "$@" </dev/null >"$S/log" 2>&1; }
V=$(sed -n 's/^ *version "\(.*\)"/\1/p' "$W/Casks/fabroq.rb"); works() { [ "$("$F" --version 2>/dev/null)" = "Fabroq $V" ]; }
style() { b style fabroq/tap; }
audit() { b audit --cask --online fabroq/tap/fabroq; }
fresh_install_untrusted_tap() { [ "$untrusted" = 0 ] && gone && ! known && b install --cask fabroq/tap/fabroq && known && works; }
reinstall() { seed && rm "$F" && b reinstall --cask fabroq/tap/fabroq && works && kept; }
uninstall_keeps_settings() { works && kept && b uninstall --cask fabroq && ! known && gone && kept; }
script_install_first() { gone && script && works && ! known; }
install_over_script_copy() { ! known && works && kept && b install --cask fabroq/tap/fabroq && known && works && kept; }
zap_removes_settings() { kept && b uninstall --zap --cask fabroq && ! known && gone && [ ! -e "$C" ] && grep -q "Trashing files" "$S/log"; }
# Homebrew installs this release marked as 0.0.1; then the app's own `fabroq update` fetches the public version, and Homebrew removes that.
uninstall_after_update() {
  O=0.0.1; N=fabroq-cli-$O-macos-arm64; rm -rf "$S/old"; mkdir -p "$S/old"
  curl -qfsSL "https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v$V/fabroq-cli-$V-macos-arm64.tar.gz" | tar -xz -C "$S/old" && mv "$S/old/fabroq-cli-$V-macos-arm64" "$S/old/$N" || return 1
  sed -i '' "s/^__version__ = .*/__version__ = \"$O\"/" "$S/old/$N/fabroq_cli/__init__.py"; tar -czf "$S/old/$N.tar.gz" -C "$S/old" "$N"
  sed -i '' -e "s/version \".*\"/version \"$O\"/" -e "s/sha256 \".*\"/sha256 \"$(shasum -a 256 <"$S/old/$N.tar.gz" | cut -c1-64)\"/" -e "s#url \"https.*gz\"#url \"file://$S/old/$N.tar.gz\"#" "$T/Casks/fabroq.rb"
  gone && ! known && b install --cask fabroq/tap/fabroq && known && [ "$("$F" --version)" = "Fabroq $O" ] && seed &&
    "$F" update </dev/null >"$S/log" 2>&1 && works && [ -d "$L.previous" ] && b uninstall --cask fabroq && ! known && gone && kept; r=$?; put; return $r; }
wrong_sum_refused() { sed -i '' 's/sha256 ".*"/sha256 "'"$(printf '0%.0s' $(seq 64))"'"/' "$T/Casks/fabroq.rb"; grep -q 'sha256 "0000' "$T/Casks/fabroq.rb" && gone && ! b install --cask fabroq/tap/fabroq && gone && ! known && grep -q "SHA-256 checksum of downloaded file" "$S/log"; }

cd "$S" || exit 2; put
b trust fabroq/tap; check style; check audit
b untrust fabroq/tap; untrusted=$?; for c in fresh_install_untrusted_tap reinstall uninstall_keeps_settings script_install_first install_over_script_copy zap_removes_settings uninstall_after_update wrong_sum_refused; do check "$c"; done
put; exit $bad
