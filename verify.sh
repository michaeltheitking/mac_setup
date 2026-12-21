#!/usr/bin/env bash
# verify.sh — read-only health check for this dotfiles setup.
#
# Safe to run anytime: it makes NO changes, only inspects. Run it after
# bootstrap, periodically, or whenever something feels off. Exits non-zero if
# any hard check (FAIL) fails; WARN items are advisory. Missing desktop apps are
# warnings. The final summary repeats every FAIL and WARN item.
#
#   ./verify.sh
#
# Catches the failure modes we've actually hit: clobbered/empty symlinks
# (apps replacing them), missing tools the config depends on, and
# machine-specific content leaking into the committed Claude settings.

set -uo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
GITHUB_HOST_KEY_FILE="$DOTFILES_DIR/ssh/github-known-hosts"
fails=0
warns=0
issues=""

detect_platform() {
  if [ -n "${DOTFILES_PLATFORM:-}" ]; then
    printf '%s\n' "$DOTFILES_PLATFORM"
    return
  fi

  case "$(uname -s)" in
    Darwin) printf 'macos\n' ;;
    Linux)
      if command -v omarchy >/dev/null 2>&1; then
        printf 'omarchy\n'
      else
        printf 'unsupported\n'
      fi
      ;;
    *) printf 'unsupported\n' ;;
  esac
}

PLATFORM="$(detect_platform)"
case "${1:-}" in
  ""|--core) ;;
  *) echo "Usage: verify.sh [--core]" >&2; exit 2 ;;
esac
if [ "$PLATFORM" != "macos" ] && [ "$PLATFORM" != "omarchy" ]; then
  echo "Unsupported platform. This repository supports macOS and Omarchy." >&2
  exit 1
fi

tag_ok()   { printf "  \033[32mOK\033[0m    %s\n" "$1"; }
tag_warn() { printf "  \033[33mWARN\033[0m  %s\n" "$1"; warns=$((warns+1)); issues+="  WARN  $1"$'\n'; }
tag_fail() { printf "  \033[31mFAIL\033[0m  %s\n" "$1"; fails=$((fails+1)); issues+="  FAIL  $1"$'\n'; }
section()  { printf "\n== %s ==\n" "$1"; }

short() { printf '%s' "${1/#$HOME/~}"; }

check_symlink() { # <link> <expected_target> [optional]
  local link="$1" want="$2" optional="${3:-}"
  if [ -L "$link" ]; then
    local got; got="$(readlink "$link")"
    if [ "$got" = "$want" ]; then
      if [ -s "$link" ]; then tag_ok "$(short "$link")"
      else tag_fail "$(short "$link") is a symlink but resolves to an EMPTY file"; fi
    else
      tag_fail "$(short "$link") -> $(short "$got") (expected $(short "$want"))"
    fi
  elif [ -e "$link" ]; then
    tag_fail "$(short "$link") is a regular file, not a symlink (app may have clobbered it — re-run setup.sh)"
  else
    if [ "$optional" = "optional" ]; then tag_warn "$(short "$link") missing (optional)"
    else tag_fail "$(short "$link") missing"; fi
  fi
}

check_cmd() { # <binary> <why> [optional]
  local bin="$1" why="$2" optional="${3:-}"
  if command -v "$bin" >/dev/null 2>&1; then tag_ok "$bin ($why)"
  elif [ "$optional" = "optional" ]; then tag_warn "$bin missing (optional) — needed for: $why"
  else tag_fail "$bin not found — needed for: $why"; fi
}

section "Managed symlinks"
check_symlink "$HOME/.gitignore_global"            "$DOTFILES_DIR/.gitignore_global"
check_symlink "$HOME/.codex/AGENTS.md"             "$DOTFILES_DIR/codex/AGENTS.md"
check_symlink "$HOME/.claude/CLAUDE.md"            "$DOTFILES_DIR/codex/AGENTS.md"
check_symlink "$HOME/.claude/settings.json"        "$DOTFILES_DIR/claude/settings.json"
check_symlink "$HOME/.claude/statusline-command.sh" "$DOTFILES_DIR/claude/statusline-command.sh"

if [ "$PLATFORM" = "macos" ]; then
  check_symlink "$HOME/.zshrc"                     "$DOTFILES_DIR/.zshrc"
  check_symlink "$HOME/.tmux.conf"                 "$DOTFILES_DIR/.tmux.conf"
  check_symlink "$HOME/.ssh/config"                "$DOTFILES_DIR/ssh/config"
  check_symlink "$HOME/.p10k.zsh"                  "$DOTFILES_DIR/.p10k.zsh" optional
  check_symlink "$HOME/.config/ghostty/config"     "$DOTFILES_DIR/ghostty/config.ghostty"
  check_symlink "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty" "$DOTFILES_DIR/ghostty/config.ghostty"
else
  check_symlink "$HOME/.ssh/config"                "$DOTFILES_DIR/ssh/config.omarchy"
fi

section "Managed skills"
skills_found=0
for skill in "$DOTFILES_DIR"/claude/skills/*/; do
  [ -d "$skill" ] || continue
  skills_found=1
  name="$(basename "$skill")"
  check_symlink "$HOME/.claude/skills/$name" "$DOTFILES_DIR/claude/skills/$name"
done
for skill in "$DOTFILES_DIR"/codex/skills/*/; do
  [ -d "$skill" ] || continue
  skills_found=1
  name="$(basename "$skill")"
  check_symlink "$HOME/.codex/skills/$name" "$DOTFILES_DIR/codex/skills/$name"
done
[ "$skills_found" = 1 ] || tag_warn "no skills found under $(short "$DOTFILES_DIR")/{claude,codex}/skills"

section "Required tools"
check_cmd git   "version control"
check_cmd gh    "GitHub API auth / HTTPS Git credentials"
check_cmd ssh   "remote-machine access / optional GitHub SSH"
check_cmd jq    "Claude Code status line command"
check_cmd tmux  "terminal multiplexing"
check_cmd claude "Claude Code"
check_cmd ruff  "Python linting and formatting"
check_cmd prettier "web and documentation formatting"

if [ "$PLATFORM" = "macos" ]; then
  check_cmd node  "npm-based Claude Code install"
  check_cmd brew  "Homebrew package management"
  check_cmd aws   "website deployment"
  check_cmd rg    "repository search"
  check_cmd pngpaste "clip() clipboard-image helper"
  check_cmd btop "system monitoring"
  check_cmd fastfetch "shell system summary"

  if [ "${1:-}" != --core ]; then
    source "$DOTFILES_DIR/scripts/macos-apps.sh" || exit 1
    section "Mac apps"
    check_cmd codex "Codex CLI"
    for app in 1Password "Microsoft Edge Beta" "Windows App" OneDrive Linear "Screens 5"; do
      if mac_app_present "$app"; then
        tag_ok "$app application bundle exists (account setup remains manual)"
      else
        tag_warn "$app application bundle missing — see the README for app recovery"
      fi
    done
  fi
else
  check_cmd omarchy "Omarchy system management"
  check_cmd pacman "Arch package management"
  check_cmd wl-copy "Wayland clipboard access"
fi

section "Git configuration"
if [ "$(git config --global --path core.excludesfile 2>/dev/null)" = "$HOME/.gitignore_global" ]; then
  tag_ok "Git core.excludesfile uses the managed ignore file"
else
  tag_fail "Git core.excludesfile is incorrect — run setup.sh"
fi

section "GitHub authentication"
GITHUB_TRANSPORT="${DOTFILES_GITHUB_TRANSPORT:-$(gh config get git_protocol --host github.com 2>/dev/null || printf 'https')}"
if [ "$GITHUB_TRANSPORT" = https ]; then
  if github_output="$(bash "$DOTFILES_DIR/scripts/github-auth.sh" check 2>&1)"; then
    tag_ok "$github_output"
  else
    github_status=$?
    if [ "$github_status" = 2 ]; then tag_warn "$github_output"
    else tag_fail "$github_output"; fi
  fi
elif [ "$GITHUB_TRANSPORT" = ssh ]; then
  # Preserve the existing SSH checks for machines that still select SSH.
  check_symlink "$HOME/.ssh/github-known-hosts" "$GITHUB_HOST_KEY_FILE"
  SSH_CONFIG="$HOME/.ssh/config"
  if [ -f "$SSH_CONFIG" ]; then
    if github_ssh_config="$(ssh -G -F "$SSH_CONFIG" github.com 2>/dev/null)"; then
      tag_ok "ssh/config parses for github.com"
      if awk -v known_hosts="$HOME/.ssh/github-known-hosts" '
        $0 == "hostname ssh.github.com" { hostname = 1 }
        $0 == "port 443" { port = 1 }
        $0 == "user git" { user = 1 }
        $0 == "userknownhostsfile " known_hosts { hosts = 1 }
        $0 == "globalknownhostsfile /dev/null" { global_hosts = 1 }
        END { exit !(hostname && port && user && hosts && global_hosts) }
      ' <<< "$github_ssh_config"; then
        tag_ok "github.com uses ssh.github.com on port 443"
      else
        tag_fail "github.com route or managed host trust is incorrect"
      fi
    else
      tag_fail "ssh/config does not parse for github.com"
    fi
  else
    tag_fail "ssh/config not found at $(short "$SSH_CONFIG")"
  fi

  if "$DOTFILES_DIR/scripts/check-github-host-key.sh" "$HOME/.ssh/github-known-hosts" >/dev/null 2>&1; then
    tag_ok "Active GitHub Ed25519 host key matches the pinned fingerprint"
  else
    tag_fail "Active GitHub Ed25519 host key is missing or does not match the pinned fingerprint"
  fi

  if github_output="$("$DOTFILES_DIR/scripts/github-ssh-auth.sh" 2>&1)"; then
    tag_ok "GitHub SSH client authentication works"
  else
    tag_fail "$github_output"
  fi
else
  tag_fail "Unsupported GitHub transport: $GITHUB_TRANSPORT"
fi

section "Claude settings hygiene"
SETTINGS="$DOTFILES_DIR/claude/settings.json"
if [ -f "$SETTINGS" ]; then
  if command -v jq >/dev/null 2>&1 && jq empty "$SETTINGS" >/dev/null 2>&1; then
    tag_ok "claude/settings.json is valid JSON"
  else
    tag_fail "claude/settings.json is not valid JSON"
  fi
  # User-level hooks only load from settings.json, never from
  # ~/.claude/settings.local.json. Allow Rex's hook: it finds rex on PATH and
  # exits cleanly on machines without it. Warn about any other hook.
  if jq -e '
    [.hooks // {} | to_entries[] | .key as $event | .value[]?.hooks[]? |
      select((($event == "SessionStart") and (.type == "command") and
        ((.command // "") | test("^/bin/sh -c \u0027rex __internal session-start [A-Za-z0-9= -]*2>/dev/null \\|\\| true\u0027$"))) | not)
    ] | length == 0
  ' "$SETTINGS" >/dev/null 2>&1; then
    tag_ok "shared settings.json contains no unexpected hooks"
  else
    tag_warn "shared settings.json contains an unexpected hook — likely app-injected; review it before committing"
  fi
  if grep -q '/Users/' "$SETTINGS"; then
    tag_warn "committed settings.json contains an absolute /Users/ path — not portable across machines"
  else
    tag_ok "no absolute /Users/ paths in committed settings.json"
  fi
else
  tag_fail "claude/settings.json not found at $(short "$SETTINGS")"
fi

section "Intentionally unmanaged"
if [ -L "$HOME/.codex/config.toml" ]; then
  tag_warn "~/.codex/config.toml is a symlink — it should be a plain per-machine file (Codex rewrites it); remove the link"
else
  tag_ok "~/.codex/config.toml is unmanaged (correct)"
fi

section "Result"
printf '%s' "$issues"
if [ "$fails" -gt 0 ]; then
  printf "\033[31m%d FAIL\033[0m, %d WARN\n" "$fails" "$warns"
  exit 1
elif [ "$warns" -gt 0 ]; then
  printf "0 FAIL, \033[33m%d WARN\033[0m\n" "$warns"
  exit 0
else
  printf "\033[32mAll checks passed.\033[0m\n"
  exit 0
fi
