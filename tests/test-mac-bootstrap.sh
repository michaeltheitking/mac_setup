#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf "$TEST_ROOT"' EXIT
export TEST_ROOT
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export SOURCE_REPO="$TEST_ROOT/source"
mkdir -p "$TEST_ROOT/bin" "$SOURCE_REPO"
export HOME="$TEST_ROOT/home"
mkdir -p "$HOME"

fail() {
  echo "FAIL: $*" >&2
  exit 1
}

# Execute the actual bootstrap through checkout preparation, before live installs.
awk '
  /log "Installing Homebrew if needed"/ { exit }
  { sub(/CLT_PLACEHOLDER="[^"]*"/, "CLT_PLACEHOLDER=\"$TEST_CASE_DIR/clt-placeholder\""); print }
' "$REPO_DIR/bootstrap_new_mac.sh" > "$TEST_ROOT/preflight.sh"
printf '%s\n' 'echo preflight-complete >> "$EVENTS"' >> "$TEST_ROOT/preflight.sh"

cat > "$SOURCE_REPO/bootstrap_new_mac.sh" <<'STUB'
#!/usr/bin/env bash
echo checkout-bootstrap >> "$EVENTS"
STUB
for file in setup.sh setup_common.sh setup_macos.sh verify.sh .zshrc .tmux.conf .p10k.zsh .gitignore_global \
  scripts/macos-apps.sh scripts/github-auth.sh scripts/install-michaels-mac-saver.sh \
  scripts/set-screen-saver-delay.sh scripts/set-mac-desktop.swift \
  assets/MichaelsMac-AppleSilicon.zip claude/remove-bartender-hooks.sh \
  claude/settings.json claude/statusline-command.sh ssh/config ssh/github-known-hosts \
  fastfetch/config.jsonc ghostty/config.ghostty codex/AGENTS.md; do
  mkdir -p "$SOURCE_REPO/$(dirname "$file")"
  cp -p "$REPO_DIR/$file" "$SOURCE_REPO/$file"
done
git -C "$SOURCE_REPO" init -q -b main
git -C "$SOURCE_REPO" add -f .
git -C "$SOURCE_REPO" -c user.name=Test -c user.email=test@example.invalid commit -qm fixture

cat > "$TEST_ROOT/bin/mock" <<'MOCK'
#!/usr/bin/env bash
set -euo pipefail
case "${0##*/}" in
  uname) echo Darwin ;;
  pmset) [ "$*" = '-g custom' ] && cat "$TEST_CASE_DIR/power" ;;
  defaults)
    case "$1 $2 $3 $4" in
      '-currentHost read com.apple.screensaver idleTime') cat "$TEST_CASE_DIR/delay" ;;
      '-currentHost write com.apple.screensaver idleTime')
        [ "$5" = -int ] || exit 9
        printf '%s\n' "$6" > "$TEST_CASE_DIR/delay"
        printf 'delay %s\n' "$6" >> "$EVENTS"
        ;;
      *) exit 9 ;;
    esac
    ;;
  sudo) "$@" ;;
  xcode-select)
    case "$1" in
      -p) [ -f "$TEST_CASE_DIR/selected" ] && echo /Library/Developer/CommandLineTools ;;
      --switch) touch "$TEST_CASE_DIR/selected"; echo switch >> "$EVENTS" ;;
      --install) echo gui-install >> "$EVENTS" ;;
      *) exit 1 ;;
    esac
    ;;
  softwareupdate)
    case "$1" in
      -l)
        echo list-update >> "$EVENTS"
        if [ "$UPDATE_MODE" != missing ]; then
          echo '* Label: Command Line Tools for Xcode-16.4'
        fi
        ;;
      -i)
        echo install-update >> "$EVENTS"
        [ "$UPDATE_MODE" != failed ] || exit 1
        [ "$UPDATE_MODE" = broken ] || touch "$TEST_CASE_DIR/git-ready"
        ;;
      *) exit 1 ;;
    esac
    ;;
  xcrun)
    [ "$1" = git ] || exit 1
    shift
    if [ "$1" = --version ]; then
      [ -f "$TEST_CASE_DIR/git-ready" ] || exit 1
      /usr/bin/git --version
    elif [ "$1" = clone ]; then
      [ "$2" = --branch ] && [ "$3" = main ] || exit 1
      [ "$4" = https://github.com/michaeltheitking/mac_setup.git ] || exit 1
      [ "${GIT_TERMINAL_PROMPT:-}" = 0 ] || exit 1
      echo clone >> "$EVENTS"
      /usr/bin/git clone --branch main "$SOURCE_REPO" "$5"
    else
      exit 1
    fi
    ;;
  *) exit 1 ;;
esac
MOCK
chmod +x "$TEST_ROOT/bin/mock"
for tool in uname pmset defaults sudo xcode-select softwareupdate xcrun; do
  ln -s mock "$TEST_ROOT/bin/$tool"
done

new_case() {
  export TEST_CASE_DIR="$TEST_ROOT/$1"
  export DOTFILES_DIR="$TEST_CASE_DIR/dotfiles"
  export EVENTS="$TEST_CASE_DIR/events"
  export UPDATE_MODE=ready
  mkdir -p "$TEST_CASE_DIR"
  : > "$EVENTS"
}

run_preflight() {
  PATH="$TEST_ROOT/bin:$PATH" bash "$TEST_ROOT/preflight.sh" > "$TEST_CASE_DIR/output" 2>&1
}

new_case fresh
run_preflight || fail "fresh Mac preparation failed"
grep -qx install-update "$EVENTS" || fail "missing tools were not installed"
grep -qx clone "$EVENTS" || fail "checkout was not cloned"
grep -qx checkout-bootstrap "$EVENTS" || fail "checkout bootstrap did not run"
[ ! -e "$TEST_CASE_DIR/clt-placeholder" ] || fail "install marker remains"

new_case existing
touch "$TEST_CASE_DIR/selected" "$TEST_CASE_DIR/git-ready"
git clone -q "$SOURCE_REPO" "$DOTFILES_DIR"
run_preflight || fail "existing checkout failed"
grep -qx preflight-complete "$EVENTS" || fail "existing checkout did not continue"
[ "$(wc -l < "$EVENTS" | tr -d ' ')" = 1 ] || fail "existing tools or checkout were changed"
touch "$HOME/.zshrc"
if run_preflight; then fail "existing configuration conflict passed preflight"; fi
[ ! -e "$HOME/.codex" ] || fail "checkout preflight made links"
rm "$HOME/.zshrc"
mv "$DOTFILES_DIR/assets/MichaelsMac-AppleSilicon.zip" "$TEST_CASE_DIR/asset-backup.zip"
if run_preflight; then fail "checkout with missing screen saver archive passed"; fi
grep -Fq 'Missing or empty checkout file: assets/MichaelsMac-AppleSilicon.zip' "$TEST_CASE_DIR/output" || fail "missing screen saver archive diagnosis"
mv "$TEST_CASE_DIR/asset-backup.zip" "$DOTFILES_DIR/assets/MichaelsMac-AppleSilicon.zip"
mv "$DOTFILES_DIR/fastfetch/config.jsonc" "$TEST_CASE_DIR/fastfetch-backup.jsonc"
if run_preflight; then fail "checkout with missing Fastfetch config passed"; fi
grep -Fq 'Missing or empty checkout file: fastfetch/config.jsonc' "$TEST_CASE_DIR/output" || fail "missing Fastfetch config diagnosis"
mv "$TEST_CASE_DIR/fastfetch-backup.jsonc" "$DOTFILES_DIR/fastfetch/config.jsonc"
rm "$DOTFILES_DIR/scripts/github-auth.sh"
if run_preflight; then fail "incomplete checkout passed"; fi

new_case unrelated
touch "$TEST_CASE_DIR/selected" "$TEST_CASE_DIR/git-ready"
git init -q "$DOTFILES_DIR"
if run_preflight; then fail "unrelated repository passed"; fi
grep -q 'Expected the mac_setup repository root' "$TEST_CASE_DIR/output" || fail "missing checkout diagnosis"

new_case stale-selection
touch "$TEST_CASE_DIR/selected"
run_preflight || fail "broken Git with a selected developer path was not repaired"
grep -qx install-update "$EVENTS" || fail "stale selection bypassed installation"

for mode in missing failed broken; do
  new_case "$mode"
  export UPDATE_MODE="$mode"
  if run_preflight; then fail "$mode tools incorrectly passed"; fi
  [ ! -e "$TEST_CASE_DIR/clt-placeholder" ] || fail "$mode install marker remains"
  ! grep -qx clone "$EVENTS" || fail "$mode tools reached clone"
  if [ "$mode" = missing ]; then
    grep -qx gui-install "$EVENTS" || fail "no update did not reach GUI fallback"
  fi
done

new_case conflict
touch "$TEST_CASE_DIR/selected" "$TEST_CASE_DIR/git-ready"
mkdir -p "$DOTFILES_DIR"
printf '%s\n' preserve > "$DOTFILES_DIR/user-file"
if run_preflight; then fail "non-Git target incorrectly passed"; fi
grep -qx preserve "$DOTFILES_DIR/user-file" || fail "conflicting file changed"
! grep -qx clone "$EVENTS" || fail "conflicting target reached clone"

new_case broken-link
touch "$TEST_CASE_DIR/selected" "$TEST_CASE_DIR/git-ready"
ln -s "$TEST_CASE_DIR/absent" "$DOTFILES_DIR"
if run_preflight; then fail "broken target symlink incorrectly passed"; fi
[ -L "$DOTFILES_DIR" ] || fail "conflicting symlink changed"

# Run installation, verification and desktop setup together with local stand-ins.
new_case app-retry
mkdir -p "$DOTFILES_DIR/scripts" "$TEST_CASE_DIR/installed"
sed -n '/^log "Updating Homebrew"/,$p' "$REPO_DIR/bootstrap_new_mac.sh" > "$TEST_CASE_DIR/app-phase"
sed -n '/^GIT_NAME=/p; /^GIT_EMAIL=/p; /^export HOMEBREW_NO_ASK=/p; /^BREW_CASKS=(/,/^)/p; /^BREW_FORMULAS=(/,/^)/p; /^CLAUDE_.*=(/,/^)/p' \
  "$REPO_DIR/bootstrap_new_mac.sh" > "$TEST_CASE_DIR/app-config"
printf '#!/bin/bash\nexit 0\n' > "$DOTFILES_DIR/setup.sh"
chmod +x "$DOTFILES_DIR/setup.sh"
cat > "$DOTFILES_DIR/scripts/github-auth.sh" <<'STUB'
[ "$1" = setup ] || exit 9
echo github-auth >> "$EVENTS"
STUB
cat > "$DOTFILES_DIR/verify.sh" <<'STUB'
#!/bin/bash
echo "verify ${1:-full}" >> "$EVENTS"
if [ "${1:-full}" = full ] && [ ! -f "$TEST_CASE_DIR/installed/onedrive-app" ]; then
  echo 'FAIL OneDrive application bundle missing' >&2
  exit 1
fi
STUB
chmod +x "$DOTFILES_DIR/verify.sh"
cat > "$DOTFILES_DIR/scripts/install-michaels-mac-saver.sh" <<'STUB'
echo screen-saver >> "$EVENTS"
[ -f "$TEST_CASE_DIR/screen-saver-archive-available" ]
STUB
cat > "$DOTFILES_DIR/scripts/set-screen-saver-delay.sh" <<'STUB'
echo screen-saver-timing >> "$EVENTS"
[ -f "$TEST_CASE_DIR/power-settings-available" ]
STUB
run_app_phase() (
  set -eu
  unset HOMEBREW_NO_ASK
  source "$TEST_CASE_DIR/app-config"
  log() { :; }
  git() { :; }
  claude() { :; }
  have_cmd() { [ "$1" = mas ] || [ "$1" = claude ]; }
  mac_app_present() {
    case "$1" in
      1Password) [ -f "$TEST_CASE_DIR/installed/1password-app" ] ;;
      OneDrive) [ -f "$TEST_CASE_DIR/installed/onedrive-app" ] ;;
      'Screens 5') [ -f "$TEST_CASE_DIR/installed/screens" ] ;;
      *) exit 9 ;;
    esac
  }
  mas() {
    [ "$*" = 'get 1663047912' ] || exit 9
    echo screens >> "$EVENTS"
    touch "$TEST_CASE_DIR/installed/screens"
  }
  osascript() {
    [ "$#" = 2 ] && [ "$1" = -e ] &&
      [ "$2" = 'tell application "System Events" to tell appearance preferences to set dark mode to true' ] || exit 9
    echo dark-mode >> "$EVENTS"
    [ -f "$TEST_CASE_DIR/automation-allowed" ]
  }
  defaults() {
    case "$*" in
      'write com.apple.finder FXPreferredViewStyle -string clmv')
        echo finder-columns >> "$EVENTS"
        [ -f "$TEST_CASE_DIR/finder-write-allowed" ]
        ;;
      'write -g com.apple.swipescrolldirection -bool false')
        echo standard-scrolling >> "$EVENTS"
        [ -f "$TEST_CASE_DIR/scroll-write-allowed" ] || return 1
        printf '0\n' > "$TEST_CASE_DIR/scroll-direction"
        ;;
      'read -g com.apple.swipescrolldirection') cat "$TEST_CASE_DIR/scroll-direction" ;;
      *) exit 9 ;;
    esac
  }
  swift() {
    [ "$#" = 2 ] && [ "$1" = "$DOTFILES_DIR/scripts/set-mac-desktop.swift" ] || exit 9
    case "$2" in
      remove-apps)
        echo remove-apps >> "$EVENTS"
        [ -f "$TEST_CASE_DIR/app-cleanup-available" ]
        return
        ;;
      wallpaper|dock|hide-widgets) echo "$2" >> "$EVENTS" ;;
      *) exit 9 ;;
    esac
    [ -f "$TEST_CASE_DIR/desktop-available" ]
  }
  brew() {
    case "$1 ${2:-}" in
      'update ') echo brew-update >> "$EVENTS" ;;
      'list --formula'|'list --cask') [ -f "$TEST_CASE_DIR/installed/$3" ] ;;
      "install --cask")
        [ "$3" = --adopt ] || exit 9
        if [ "${HOMEBREW_NO_ASK:-}" != 1 ]; then
          echo 'Homebrew asked for approval to install' >&2
          return 1
        fi
        echo "install $4" >> "$EVENTS"
        [ "$4" != linear ] || [ -f "$TEST_CASE_DIR/retry" ] || return 1
        [ "$4" != 1password ] || [ ! -f "$TEST_CASE_DIR/1password-install-fails" ] || return 1
        touch "$TEST_CASE_DIR/installed/$4"
        if [ "$4" = onedrive ]; then touch "$TEST_CASE_DIR/installed/onedrive-app"; fi
        if [ "$4" = 1password ]; then touch "$TEST_CASE_DIR/installed/1password-app"; fi
        ;;
      'install '*)
        echo "formula $2" >> "$EVENTS"
        touch "$TEST_CASE_DIR/installed/$2"
        ;;
      *) exit 9 ;;
    esac
  }
  source "$TEST_CASE_DIR/app-phase"
)
if run_app_phase > "$TEST_CASE_DIR/output" 2>&1; then fail "failed cask reported success"; fi
! grep -Fq 'Homebrew asked for approval to install' "$TEST_CASE_DIR/output" || fail "bootstrap left routine Homebrew confirmations enabled"
grep -Fq 'App installation failed: linear' "$TEST_CASE_DIR/output" || fail "missing app failure summary"
[ "$(head -3 "$EVENTS")" = $'brew-update\ninstall 1password\nformula awscli' ] || fail "1Password did not install first"
grep -Fxq 'Open 1Password and sign in while setup continues.' "$TEST_CASE_DIR/output" || fail "missing early 1Password sign-in instructions"
awk '/^github-auth$/ { auth = 1 } /^verify --core$/ && auth { core = 1 } /^install / && $2 != "1password" && !core { exit 1 } END { if (!core) exit 1 }' \
  "$EVENTS" || fail "remaining apps ran before GitHub authentication and core verification"
grep -qx 'formula ripgrep' "$EVENTS" || fail "bootstrap skipped ripgrep"
grep -qx 'verify full' "$EVENTS" || fail "app failure skipped final verification"
! grep -Fq 'OneDrive application bundle missing' "$TEST_CASE_DIR/output" || fail "bootstrap reached verification without OneDrive"
! grep -qx remove-apps "$EVENTS" || fail "failed bootstrap removed preinstalled apps"
! grep -qx dark-mode "$EVENTS" || fail "failed bootstrap changed appearance"
! grep -qx finder-columns "$EVENTS" || fail "failed bootstrap changed Finder"
! grep -qx standard-scrolling "$EVENTS" || fail "failed bootstrap changed scrolling direction"
! grep -Eq '^(wallpaper|dock|hide-widgets)$' "$EVENTS" || fail "failed bootstrap changed desktop settings"
! grep -qx screen-saver "$EVENTS" || fail "failed bootstrap installed the screen saver"
! grep -qx screen-saver-timing "$EVENTS" || fail "failed bootstrap changed the screen saver delay"
touch "$TEST_CASE_DIR/retry"
run_app_phase > "$TEST_CASE_DIR/output" 2>&1 || fail "desktop setup failure blocked bootstrap"
[ "$(tail -10 "$EVENTS")" = $'verify full\nremove-apps\ndark-mode\nfinder-columns\nstandard-scrolling\nwallpaper\ndock\nhide-widgets\nscreen-saver\nscreen-saver-timing' ] || fail "desktop setup did not run after final verification"
awk '/^Your Mac is bootstrapped\.$/ { finished = 1 } finished' "$TEST_CASE_DIR/output" > "$TEST_CASE_DIR/summary"
grep -Fxq 'Desktop setup needs attention.' "$TEST_CASE_DIR/summary" || fail "missing final desktop setup summary"
for fallback in 'To retry preinstalled app cleanup' 'System Settings > Appearance > Dark' 'View > as Columns' \
  'Turn off Natural scrolling in System Settings' 'Choose Golden Gate in Dark appearance' \
  'Set the Dock position to Left' 'Clear both Show Widgets checkboxes' \
  'To retry the screen saver later' 'Set Start Screen Saver in System Settings'; do
  grep -Fq "$fallback" "$TEST_CASE_DIR/summary" || fail "missing final fallback: $fallback"
done
touch "$TEST_CASE_DIR/automation-allowed" "$TEST_CASE_DIR/finder-write-allowed" "$TEST_CASE_DIR/scroll-write-allowed" \
  "$TEST_CASE_DIR/screen-saver-archive-available" "$TEST_CASE_DIR/power-settings-available" \
  "$TEST_CASE_DIR/desktop-available" "$TEST_CASE_DIR/app-cleanup-available"
run_app_phase > "$TEST_CASE_DIR/output" 2>&1 || fail "app retry failed"
! grep -Fq 'To retry the screen saver later' "$TEST_CASE_DIR/output" || fail "successful screen saver install reported a failure"
! grep -Fq 'Desktop setup needs attention.' "$TEST_CASE_DIR/output" || fail "successful desktop setup reported a warning"
! grep -Fq 'To retry preinstalled app cleanup' "$TEST_CASE_DIR/output" || fail "successful app cleanup reported a failure"
! grep -Eq 'Choose Golden Gate|Set the Dock position' "$TEST_CASE_DIR/output" || fail "successful desktop setup reported a failure"
! grep -Fq 'Clear both Show Widgets checkboxes' "$TEST_CASE_DIR/output" || fail "successful widget setup reported a failure"
grep -Fq 'Edit Widgets' "$TEST_CASE_DIR/output" || fail "missing desktop widget removal reminder"
grep -Fxq 'Dark Mode enabled.' "$TEST_CASE_DIR/output" || fail "missing Dark Mode success"
grep -Fxq 'Finder Column View saved as the default.' "$TEST_CASE_DIR/output" || fail "missing Finder success"
grep -Fxq 'Natural scrolling is off.' "$TEST_CASE_DIR/output" || fail "missing scrolling success"
grep -qx 0 "$TEST_CASE_DIR/scroll-direction" || fail "bootstrap did not save standard scrolling"
grep -Fxq 'Reminder: Activate Bartender with the license key from your password manager.' "$TEST_CASE_DIR/output" || fail "missing Bartender activation reminder"
grep -Fxq "Reminder: Find app serial numbers in the 1Password note 'Serials for Mac'." "$TEST_CASE_DIR/output" || fail "missing Mac serials reminder"
grep -Fxq 'Reminder: Import Bartender settings in Settings > Advanced > Import Configuration.' "$TEST_CASE_DIR/output" || fail "missing Bartender import reminder"
grep -Fxq "Bartender settings file: $DOTFILES_DIR/bartender/settings.bartenderconfig" "$TEST_CASE_DIR/output" || fail "missing Bartender export path"
grep -Fxq 'Reminder: Open Fantastical and activate it.' "$TEST_CASE_DIR/output" || fail "missing Fantastical activation reminder"
grep -Fxq 'Reminder: Open Reminders MenuBar and allow access to Reminders.' "$TEST_CASE_DIR/output" || fail "missing Reminders MenuBar permission reminder"
grep -Fxq "First-login checklist and app settings: $DOTFILES_DIR/docs/manual-settings.md" "$TEST_CASE_DIR/output" || fail "missing first-login checklist path"
[ "$(grep -cx 'install linear' "$EVENTS")" = 2 ] || fail "failed cask was not retried"
for event in 'install 1password' 'formula ripgrep' 'formula powershell' 'install ghostty' 'install onedrive' 'install reminders-menubar' 'install zed' screens; do
  [ "$(grep -cx "$event" "$EVENTS")" = 1 ] || fail "missing or repeated install: $event"
done
rm "$TEST_CASE_DIR/installed/onedrive"
run_app_phase > "$TEST_CASE_DIR/output" 2>&1 || fail "existing OneDrive bundle failed verification"
[ "$(grep -cx 'install onedrive' "$EVENTS")" = 1 ] || fail "bootstrap replaced an existing OneDrive bundle"
rm "$TEST_CASE_DIR/installed/1password-app"
touch "$TEST_CASE_DIR/1password-install-fails"
: > "$EVENTS"
if run_app_phase > "$TEST_CASE_DIR/output" 2>&1; then fail "failed 1Password install reported success"; fi
grep -Fq 'App installation failed: 1password' "$TEST_CASE_DIR/output" || fail "missing early app failure summary"
grep -qx 'verify full' "$EVENTS" || fail "failed 1Password install skipped remaining setup"
! grep -Fq 'Open 1Password and sign in' "$TEST_CASE_DIR/output" || fail "missing 1Password prompted for sign-in"

new_case screen-saver-timing
run_timing() {
  PATH="$TEST_ROOT/bin:$PATH" bash "$REPO_DIR/scripts/set-screen-saver-delay.sh" > "$TEST_CASE_DIR/output" 2>&1
}
printf 'AC Power:\n displaysleep 5\n' > "$TEST_CASE_DIR/power"
run_timing || fail "could not set the usual screen saver delay"
grep -qx 120 "$TEST_CASE_DIR/delay" || fail "wrong delay for five-minute display sleep"
printf 'Battery Power:\n displaysleep 2\nAC Power:\n displaysleep 5\n' > "$TEST_CASE_DIR/power"
run_timing || fail "could not set a delay for battery power"
grep -qx 60 "$TEST_CASE_DIR/delay" || fail "delay did not account for the shorter battery timer"
run_timing || fail "could not reuse an earlier delay"
[ "$(grep -cx 'delay 60' "$EVENTS")" = 1 ] || fail "rewrote an already suitable delay"
printf 'Battery Power:\n displaysleep 1\nAC Power:\n displaysleep 0\n' > "$TEST_CASE_DIR/power"
run_timing || fail "could not set a delay before one-minute display sleep"
grep -qx 30 "$TEST_CASE_DIR/delay" || fail "disabled AC timer affected the battery delay"
printf 'AC Power:\n displaysleep 0\n' > "$TEST_CASE_DIR/power"
printf '0\n' > "$TEST_CASE_DIR/delay"
run_timing || fail "could not enable the saver when display sleep is disabled"
grep -qx 120 "$TEST_CASE_DIR/delay" || fail "wrong delay when display sleep is disabled"
: > "$TEST_CASE_DIR/power"
if run_timing; then fail "unavailable power settings passed"; fi
grep -qx 120 "$TEST_CASE_DIR/delay" || fail "unavailable power settings changed the delay"

echo "PASS: Mac bootstrap preparation, conflict handling, app retry and desktop preferences"
