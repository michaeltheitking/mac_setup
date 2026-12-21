# Operations

## Start work

Read [the overview](../README.md), [project instructions](../AGENTS.md), and [current state](current-state.md).
Use the existing command definitions as authoritative; do not invent a second command interface.

Use the README for bootstrap and setup. Follow AGENTS.md for the checks required by each changed file.
Use [manual settings backup and restore](manual-settings.md) for application settings that setup does not manage.
Use the [new-device walkthrough](../README.md#new-device-walkthrough) for browser authorization and automatic confirmation.
The Mac bootstrap supports a standalone download before Git exists.
It checks working developer-tool Git before cloning and stops when an existing target lacks Git metadata.

## Work across devices

Use a separate checkout and local dependencies on each device.
Inspect Git status, fetch available changes, and select the relevant task branch before integration.
Preserve uncommitted work; do not run blind automatic pulls or reset a checkout.
Keep production services on their declared host. Verify platform prerequisites before running commands on Omarchy.
Keep authentication and runtime data local. Use disposable test data and separate output paths.

## Record and deliver

Update affected instructions, current-state facts, and accepted decisions with the code change.
Use a [handoff](handoffs/README.md) for unfinished work; include branch, commit, checks, and the next action.
Review and push only authorized, non-sensitive files under the existing Git policy.
A push does not verify deployment or runtime behavior.

## Recovery and verification

See [Mini updater operations](daily-app-updates.md) for the retired schedule and paused ChatGPT configuration.

On macOS, bootstrap checks the checkout and link destinations before installing packages.
It installs 1Password after Homebrew. You can sign in while the script continues.
It runs `./verify.sh --core` after GitHub setup and before the remaining desktop apps.
Full verification also checks Codex CLI, 1Password, Linear, Screens 5, and the three Microsoft application bundles.
A missing application bundle produces a warning and does not stop bootstrap. The final summary lists every failure and warning.
The core checks include `aws`, `rg`, `pngpaste`, `btop`, and `fastfetch`.
The current `microsoft-office` cask excludes OneDrive. Bootstrap installs `onedrive` if its app bundle is missing.
If an older bootstrap stops at the OneDrive check on Apple silicon, run these commands to install OneDrive and complete setup.

```sh
HOMEBREW_NO_ASK=1 /opt/homebrew/bin/brew install --cask --adopt onedrive &&
  HOMEBREW_NO_ASK=1 /bin/bash "$HOME/dotfiles/bootstrap_new_mac.sh"
```

If Homebrew already records the `onedrive` cask but its app is missing, use `brew reinstall --cask onedrive` before rerunning bootstrap.

Bootstrap exits unsuccessfully when a required verification check fails. A missing Mac verifier also prevents success.
If a desktop setup step needs attention, the final summary gives a retry command or a manual step.
See the [first-login checklist](manual-settings.md#first-login-checklist) to test signed-in workflows.
Verification checks Git's global ignore-file setting and the selected GitHub transport.
HTTPS uses the expected API account, `gh` credential helper, and a private Git read.
SSH-selected machines retain active-config, trust, and authentication checks.
Authentication needs network access. Treat transport failures separately from credential failures.
Use [GitHub setup and recovery](github-authentication.md) on future machines.

## Preinstalled Mac apps

After verification, bootstrap moves installed copies of Keynote, Numbers, Pages, and removable Tips from `/Applications` to Trash.
It skips the macOS copy of Tips in `/System/Applications`.
The cleanup runs once per user after a successful pass. If an app is open, quit it before you retry.

```sh
swift ~/dotfiles/scripts/set-mac-desktop.swift remove-apps
```

To restore an app, open Trash in Finder, select the app, and choose **File → Put Back**.

## Mac scrolling direction

Bootstrap turns off **Natural scrolling**. To check or change it, open **System Settings → Trackpad → Scroll & Zoom**.
You can also change the setting in **System Settings → Mouse** when a mouse is connected.

## Mac terminal login summary

Open a new Ghostty window after updating the checkout.
The macOS Zsh startup hook reads [the bundled Fastfetch config](../fastfetch/config.jsonc).
It shows the Apple logo, user and host, OS, host model, kernel, uptime, packages, shell, terminal, CPU, GPU, memory, root disk, and battery where available.
The hook runs once per interactive shell and skips VS Code.
If Fastfetch runs outside the hook, it uses its normal config search.

## Mac wallpaper and Dock

Run bootstrap in your signed-in desktop session. The wallpaper step reads the dark image from Apple's Golden Gate video.
It saves the still image in `~/Library/Application Support/mac_setup/` and applies it to connected displays.
The Dock step pins the five apps in the [new Mac walkthrough](../README.md#new-mac) and hides recent app suggestions.

If a step fails, run its command from Terminal after you restore internet access or install a missing Dock app.

```sh
swift ~/dotfiles/scripts/set-mac-desktop.swift wallpaper
swift ~/dotfiles/scripts/set-mac-desktop.swift dock
```

Check **System Settings → Wallpaper** for Golden Gate Dark. Check the left edge of the desktop for the Dock and app order.
Each successful step records completion in `~/Library/Application Support/mac_setup/`. Later bootstrap runs skip that step.

## Desktop widgets

On macOS 14 or later, bootstrap turns off the **On Desktop** and **In Stage Manager** widget settings.
To retry, run `swift ~/dotfiles/scripts/set-mac-desktop.swift hide-widgets`.
Check both **Show Widgets** boxes under **System Settings → Desktop & Dock**.

macOS can still show saved widgets when you reveal the desktop. To clear those placements, Control-click the wallpaper.
Choose **Edit Widgets** and click the remove button on each desktop widget.

## Michael's Mac screen saver

Bootstrap uses the Apple silicon build on macOS 13 or later.
Git includes the [release ZIP](../assets/MichaelsMac-AppleSilicon.zip) in the checkout.
If the final summary reports a screen saver warning, read the earlier screen saver message.
To retry this step, run `bash ~/dotfiles/scripts/install-michaels-mac-saver.sh` from Terminal on that Mac.
The installer also accepts the path to another copy of the bundled ZIP.
If macOS asks for Automation permission, allow Terminal to control System Events.

Check **System Settings → Wallpaper → Screen Saver** for the selected name and preview.
If the installer reports that the saver is installed and cannot confirm selection, choose **Custom → Other → Michael's Mac** there.
Bootstrap checks both battery and AC display sleep settings. It keeps a delay that already starts early enough.
Otherwise, it uses two minutes, or half the shortest enabled display sleep timer when that timer is two minutes or less.
To reapply the timing after a power settings change, run `bash ~/dotfiles/scripts/set-screen-saver-delay.sh`.
To undo the selection, choose the previous saver or **Automatic** in the same panel.

For a new build, replace the ZIP and update its SHA-256 in the same commit. Verify the signature after extraction.
See the [screen saver distribution decision](decisions/0007-install-private-screen-saver.md).

## Repository checks

Use the existing project checks and review the exact diff.
Check changed documentation links, instruction loading, and tracking rules.
For documentation-only recovery, reverse the specific documentation commit after reviewing subsequent changes.
Do not restore live databases, restart jobs, or overwrite source inputs as a documentation recovery step.
Record any unverified platform or unavailable check explicitly.
