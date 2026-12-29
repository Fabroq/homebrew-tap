#!/bin/bash
# Named cases for this tap, in a throwaway Homebrew and home folder. macOS on Apple silicon, Linux on x86_64 or ARM64. Run: test/brew-test.sh
W=$(cd "$(dirname "$0")/.." && pwd); S=${BREW_TEST_DIR:-$(cd /tmp && mktemp -d "$(pwd -P)/fabroq-tap.XXXXXX")}
case "$(uname -s):$(uname -m)" in Darwin:arm64) P=macos-arm64;; Linux:x86_64) P=linux-x86_64;; Linux:aarch64) P=linux-aarch64;; *) echo "not a system of this tap"; exit 2;; esac
edit() { f=$1; shift; sed "$@" "$f" >"$S/edit" && cat "$S/edit" >"$f"; } # the two systems disagree on sed -i
sum() { { sha256sum 2>/dev/null || shasum -a 256; } <"$1" | cut -c1-64; }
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
# system, processor, name in the release, key of its sum in the cask: the right file, with the right bytes, with the script that the cask calls
each_system_has_its_file() { for x in "linux arm linux-aarch64 arm64_linux" "linux intel linux-x86_64 x86_64_linux" "sonoma arm macos-arm64 arm"; do read -r o a n k <<<"$x"
  b fetch --force --cask --os="$o" --arch="$a" fabroq/tap/fabroq && file=$(brew --cache --cask --os="$o" --arch="$a" fabroq/tap/fabroq) || return 1
  case "$file" in *--"fabroq-cli-$V-$n.tar.gz") ;; *) echo "$x: $file" >>"$S/log"; return 1;; esac
  want=$(sed -nE "s/^ *(sha256 )?$k: +\"([0-9a-f]{64})\".*/\2/p" "$W/Casks/fabroq.rb"); [ ${#want} = 64 ] && [ "$(sum "$file")" = "$want" ] || return 1
  tar -tzf "$file" >"$S/list" && grep -qx "fabroq-cli-$V-$n/install.sh" "$S/list" || return 1; done; }
intel_mac_refused() { rm -rf "$S/cache2"; HOMEBREW_CACHE=$S/cache2 b fetch --cask --os=sonoma --arch=intel fabroq/tap/fabroq; grep -q "not supported on os sonoma and arch intel" "$S/log" && [ -z "$(find "$S/cache2" -name '*fabroq-cli*' 2>/dev/null)" ]; }
fresh_install_untrusted_tap() { [ "$untrusted" = 0 ] && gone && ! known && b install --cask fabroq/tap/fabroq && known && works; }
reinstall() { seed && rm "$F" && b reinstall --cask fabroq/tap/fabroq && works && kept; }
uninstall_keeps_settings() { works && kept && b uninstall --cask fabroq && ! known && gone && kept; }
script_install_first() { gone && script && works && ! known; }
install_over_script_copy() { ! known && works && kept && b install --cask fabroq/tap/fabroq && known && works && kept; }
zap_removes_settings() { kept && b uninstall --zap --cask fabroq && ! known && gone && [ ! -e "$C" ] && grep -q "Trashing files" "$S/log"; }
# Homebrew installs this release marked as 0.0.1; then the app's own `fabroq update` fetches the public version, and Homebrew removes that.
uninstall_after_update() {
  O=0.0.1; N=fabroq-cli-$O-$P; rm -rf "$S/old"; mkdir -p "$S/old"
  curl -qfsSL "https://github.com/loaitayem/fabroq-downloads/releases/download/cli-v$V/fabroq-cli-$V-$P.tar.gz" | tar -xz -C "$S/old" && mv "$S/old/fabroq-cli-$V-$P" "$S/old/$N" || return 1
  edit "$S/old/$N/fabroq_cli/__init__.py" "s/^__version__ = .*/__version__ = \"$O\"/"; tar -czf "$S/old/$N.tar.gz" -C "$S/old" "$N"
  edit "$T/Casks/fabroq.rb" -E -e "s/version \".*\"/version \"$O\"/" -e "s/\"[0-9a-f]{64}\"/\"$(sum "$S/old/$N.tar.gz")\"/" -e "s#url \"https.*gz\"#url \"file://$S/old/$N.tar.gz\"#"
  gone && ! known && b install --cask fabroq/tap/fabroq && known && [ "$("$F" --version)" = "Fabroq $O" ] && seed &&
    "$F" update </dev/null >"$S/log" 2>&1 && works && [ -d "$L.previous" ] && b uninstall --cask fabroq && ! known && gone && kept; r=$?; put; return $r; }
wrong_sum_refused() { edit "$T/Casks/fabroq.rb" -E "s/\"[0-9a-f]{64}\"/\"$(printf '0%.0s' $(seq 64))\"/"; [ "$(grep -c '"0000' "$T/Casks/fabroq.rb")" = 3 ] && gone && ! b install --cask fabroq/tap/fabroq && gone && ! known && grep -q "SHA-256 checksum of downloaded file" "$S/log"; }

cd "$S" || exit 2; put
b trust fabroq/tap; check style; check audit; check each_system_has_its_file; check intel_mac_refused
b untrust fabroq/tap; untrusted=$?; for c in fresh_install_untrusted_tap reinstall uninstall_keeps_settings script_install_first install_over_script_copy zap_removes_settings uninstall_after_update wrong_sum_refused; do check "$c"; done
put; exit $bad
