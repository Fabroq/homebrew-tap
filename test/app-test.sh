#!/bin/bash
# Named cases for the Mac app's cask, in a throwaway Homebrew, home folder and Applications folder. The app is never opened. Mac only. Run: test/app-test.sh
W=$(cd "$(dirname "$0")/.." && pwd); [ "$(uname -s)" = Darwin ] || { echo "Mac only"; exit 2; }
S=$(mktemp -d /private/tmp/fabroq-app.XXXXXX) || exit 2      # always a new folder of its own; nothing that exists is used or deleted
git clone -q --depth 1 https://github.com/Homebrew/brew "$S/brew" || exit 2
mkdir -p "$S/home" "$S/apps" "$S/tmp"; export HOME=$S/home HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_CACHE=$S/cache HOMEBREW_LOGS=$S/logs HOMEBREW_TEMP=$S/tmp HOMEBREW_CASK_OPTS="--appdir=$S/apps" PATH=$S/brew/bin:/usr/bin:/bin:/usr/sbin:/sbin
unset GH_TOKEN GITHUB_TOKEN HOMEBREW_GITHUB_API_TOKEN; T=$S/brew/Library/Taps/fabroq/homebrew-tap; A=$S/apps/Fabroq.app; L=$HOME/Library/Application\ Support; bad=0
mkdir -p "$T"; cp -R "$W/Casks" "$W/README.md" "$T/"; V=$(sed -n 's/^  version "\(.*\)"/\1/p' "$W/Casks/fabroq-app.rb")
check() { if "$1"; then echo "PASS $1"; else echo "FAIL $1"; bad=1; tail -8 "$S/log"; fi; }
b() { brew "$@" </dev/null >"$S/log" 2>&1; }
known() { brew list --cask fabroq-app >/dev/null 2>&1; }
seed() { mkdir -p "$L/fabroq-desktop" "$L/Fabroq" "$HOME/.config/fabroq-cli"; for d in "$L/fabroq-desktop" "$L/Fabroq" "$HOME/.config/fabroq-cli"; do echo keep >"$d/probe"; done; }
style() { b style fabroq/tap; }
audit() { b audit --cask --online fabroq/tap/fabroq-app; }
both_macs_have_their_file() { for a in arm intel; do b fetch --force --cask --arch=$a fabroq/tap/fabroq-app || return 1; f=$(brew --cache --cask --arch=$a fabroq/tap/fabroq-app); k=arm; [ $a = intel ] && k=intel
  [ "$(shasum -a 256 <"$f" | cut -c1-64)" = "$(sed -nE "s/^ *(sha256 )?$k: +\"([0-9a-f]{64})\".*/\2/p" "$W/Casks/fabroq-app.rb")" ] || return 1; done; }
install_signed_app() { seed && ! known && b install --cask fabroq/tap/fabroq-app && known && [ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$A/Contents/Info.plist")" = "$V" ] && codesign --verify --deep --strict "$A" 2>>"$S/log" && codesign -dv "$A" 2>&1 | grep -q 'TeamIdentifier=QNA8Q334Q8' && spctl -a -t exec "$A" 2>>"$S/log"; }
invitation_is_said() { brew info --cask fabroq/tap/fabroq-app 2>/dev/null | grep -q 'You need an invitation'; }
uninstall_keeps_data() { b uninstall --cask fabroq-app && ! known && [ ! -e "$A" ] && [ -f "$L/fabroq-desktop/probe" ]; }
zap_takes_only_its_own() { b install --cask fabroq/tap/fabroq-app && b uninstall --zap --cask fabroq-app && [ ! -e "$A" ] && [ ! -e "$L/fabroq-desktop" ] && [ -f "$L/Fabroq/probe" ] && [ -f "$HOME/.config/fabroq-cli/probe" ]; }
wrong_sum_refused() { sed -E "s/\"[0-9a-f]{64}\"/\"$(printf '0%.0s' $(seq 64))\"/" "$W/Casks/fabroq-app.rb" >"$T/Casks/fabroq-app.rb"; ! b install --cask fabroq/tap/fabroq-app && [ ! -e "$A" ] && ! known; r=$?; cp "$W/Casks/fabroq-app.rb" "$T/Casks/"; return $r; }
cd "$S" || exit 2; b trust fabroq/tap
for c in style audit both_macs_have_their_file install_signed_app invitation_is_said uninstall_keeps_data zap_takes_only_its_own wrong_sum_refused; do check $c; done; echo "folder: $S"; exit $bad
