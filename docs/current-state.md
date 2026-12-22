# Current state

## Evidence boundary

Documentation baseline: 2026-09-05. Source: local file layout, project instructions, and README.
This records repository context, not a new live-system verification.

## Purpose and maintained sources

Maintain shared configuration and platform setup for macOS and Omarchy.
See [the overview](../README.md), [project instructions](../AGENTS.md), and [the document index](README.md).
Accepted [decisions](decisions/README.md) govern architecture. Existing detailed references retain their evidence dates.

## Runtime and data boundary

Use the README for bootstrap and setup. Follow AGENTS.md for the checks required by each changed file.
Keep credentials, private source records, live databases, and generated state outside shared context.
Use separate development checkouts. Do not install production schedules merely because a checkout exists.

## Known gaps and next work

- 2026-12-21: Superpowers is disabled in `claude/settings.json`, and both bootstraps no longer install it.
  Its always-loaded trigger text and approval steps conflict with the global instructions in `codex/AGENTS.md`.
  Compound Engineering 3.41.0 covers planning, debugging, review, and worktrees. Existing machines keep the plugin files but load it as disabled.
  Compound Engineering reports missing `bun` packages. A search of its skills found no runtime use, so the bootstraps do not install `bun`.

- 2026-12-21: `verify.sh` reports missing Mac apps as warnings and repeats all issues in its summary. Required checks still fail.
  OneDrive is intentionally absent on the Mac mini. This supersedes earlier claims that verification requires every app bundle.
  Both bootstraps no longer install the `claude-md-management` or `skill-creator` Claude plugins.

- 2026-12-12: Mac bootstrap includes the Homebrew `powershell` formula.
  The local `pwsh --version` check reported PowerShell 7.7.1. The isolated bootstrap test checks installation and reuse.

- 2026-11-30: `brewall` uses `brew upgrade --greedy` to include Office and other casks that plain `brew upgrade` can skip.
  Local Homebrew checks list Office as outdated with `--greedy` only. The shell test verifies the command sequence with a stub.

- 2026-11-30: Mac bootstrap no longer installs Cursor or Sill. This supersedes the October 19 Sill setup entry.
  The cask inventory and isolated bootstrap checks confirm the change.

- 2026-11-29: Mac bootstrap installs 1Password after Homebrew and prompts for sign-in while setup continues.
  It installs `ripgrep`, checks for `rg`, and lists failed desktop setup steps with recovery instructions at the end.
  The manual guide includes a first-login checklist for 1Password, OneDrive, and Screens over Tailscale.
  Isolated tests cover install order, retries, package checks, and the desktop summary. Live sign-in and first-login checks remain unverified.

- 2026-11-29: The macOS login hook uses the bundled Fastfetch config for its Apple logo and fixed list of stats.
  An isolated interactive shell on the Mini showed the requested rows and only the root disk.
  The VS Code fixture skipped the summary. The Mini has no battery, so the laptop battery row remains unverified.

- 2026-11-29: The new Mac installed Michael's Mac and did not select it during bootstrap.
  The installer now attempts selection when its initial read fails and retries confirmation when macOS returns a temporary error.
  The bootstrap fixture checks that the final summary reports a failed screen saver step.
  The original error and the result of a rerun on the new Mac remain unverified.

- 2026-11-29: Mac bootstrap installs the `reminders-menubar` Homebrew cask and prompts you to allow access to Reminders.
  The isolated bootstrap test checks installation and skips the cask on reruns. A live installation and first launch remain unverified.

- 2026-11-29: The checkout includes a Bartender 7.2.0 export with the Default profile and menu bar preferences.
  The file matches the private source export. Review covered JSON structure and embedded menu-item data.
  Bootstrap prints the import instructions and file path. A live import on the MacBook Pro remains pending.

- 2026-11-29: A new MacBook Pro stopped at verification with a missing OneDrive bundle.
  Homebrew's Office cask version `16.115.26112215` excludes OneDrive. Bootstrap now installs the standalone cask when the bundle is missing.
  This supersedes the October 9 package assumption below. Bootstrap also skips Homebrew's routine package confirmations.
  Isolated tests verify the install and existing-bundle paths. A new-Mac rerun remains pending.

- 2026-11-29: Mac bootstrap turns off Natural scrolling after final verification.
  The bootstrap fixture checks the saved preference and the fallback if the write fails.
  A live scrolling test on the new MacBook Pro remains pending.

- 2026-11-29: Mac bootstrap moves Keynote, Numbers, Pages, and removable Tips to Trash after final verification.
  The macOS 27.2.1 host has Tips under `/System/Applications`. The cleanup skips that system copy.
  Isolated checks cover current and older iWork bundles, unrelated apps, protected Tips, and retry after an individual failure.

- 2026-11-29: Mac bootstrap hides desktop widgets in standard use and in Stage Manager on macOS 14 or later.
  The bootstrap fixture checks the setting order, manual fallback, and reminder for removing saved placements.
  A temporary preference domain confirmed both values and the one-time setup marker.

- 2026-11-29: New-Mac bootstrap applies a Golden Gate Dark still and sets a left-side Dock with five pinned apps.
  The bootstrap fixture checks execution order and manual fallbacks. Swift type-checking passes on macOS 27.2.1.
  Isolated checks produced a 4480 × 3088 image from Apple and confirmed the Dock preferences and pin order.
  A temporary live test confirmed the wallpaper selection and left Dock in System Settings after the Mac was unlocked.
  The test restored Sequoia Light across all Spaces and the original Dock position, pin order, and recent-app setting.

- 2026-11-26: System Settings showed a two-minute screen saver delay on the Mini. Display sleep remains five minutes.
  This supersedes the earlier twenty-minute delay below. Bootstrap checks the shortest enabled display sleep timer.

- 2026-11-26: The Git checkout now supplies the Michael's Mac ZIP. This supersedes the iCloud Drive source below.
  The repack removes macOS file metadata. The signed bundle contents and signature match the tested build.

- 2026-11-26: On macOS 27.2.1, the screen saver installer read the private iCloud Drive ZIP and installed Michael's Mac.
  System Events selected the saver and confirmed it after a delay. A second run reused the installed bundle.
  System Settings rendered the native preview. The Sequoia desktop wallpaper stayed selected.
  The display sleeps after five minutes. The saver starts after twenty minutes, so real idle playback remains unverified.
  iCloud reports the ZIP uploaded. Delivery to a second Mac remains unverified.

- 2026-11-26: New-Mac bootstrap saves Column View as the Finder default after final verification.
  Isolated checks cover a successful write and the manual fallback when a write fails.
  The host already reported the same preference value. A fresh Finder session remains unverified.

- 2026-11-26: New-Mac bootstrap enables Dark Mode after final verification.
  The bootstrap fixture checks success and the manual fallback when Automation access fails.
  The AppleScript compiles on macOS. A live appearance change during bootstrap remains unverified.

- 2026-11-24: Screens 5 replaces Workbench in new-Mac setup. On the Mini, both Workbench bundles went to Trash.
  Process, filesystem, and launchd checks confirmed removal of the watchdog, daily job, plist, and installed updater copy.
  The Mini verifier found Screens 5.10.5 and the newly installed Linear 1.32.8. It reported zero failures.
  GitHub credential storage produced one warning. The authenticated private Git read succeeded.
  This supersedes the November 3 Workbench schedule. ChatGPT remains paused.
  Isolated checks cover checkout validation, early conflict detection, and retry after an app install failure.
  A full clean-Mac installation, Screens connection, and iStat settings import still need a disposable target.
  Confluence runbook version 37 includes the setup changes and a native table of contents.
  The [completed handoff](handoffs/2026-11-24-mac-runbook-sync.md) records publication and link verification.
  Confluence version 38 and the [README](../README.md#new-mac) give three steps for a new Mac.
  The published table of contents opens the New Mac section. The startup command matches the previous version.
  Confluence version 39 shortens Quick Start, the bootstrap overview, Health Check, GitHub recovery, and manual follow-up.
  The published Health Check link opens the section with the copyable `./verify.sh` command.

- 2026-11-03: Paused ChatGPT in the daily Mini app updater at Michael's request.
  The repository and installed script set its `enabled` flag to `False`; the guard returns
  before bundle reads, feed requests, installation, or app control in both run and check modes.
  Workbench retains the 04:00 America/Chicago schedule. No app was quit or restarted.
  Ten isolated updater tests and Ruff checks pass; the installed script matches the source.
  The LaunchAgent plist is unchanged. Re-enable ChatGPT only after review and redeployment.

- 2026-10-30: Installed the opt-in [daily Mini app updater](daily-app-updates.md).
  `launchctl print gui/501/com.michael.daily-app-updates` confirms a 04:00 local calendar event.
  The Mini's timezone resolves to America/Chicago. The installed script matches the repository source.
  An immediate launchd run exits 0 and reports ChatGPT build 22943 and Workbench build 1029 as current.
  Both installed bundles pass publisher, Gatekeeper, and CPU checks.
  Workbench quits and relaunches in both a direct check and a temporary Aqua background job; both checks pass.
  Its official DMG passes download, mount, copy, and staged-bundle validation without app replacement.
  Eight isolated tests and Ruff checks pass. Existing bootstrap, setup, SSH, and HTTPS fixture suites pass.
  Tests cover current-build checks, compatible release selection, failed-launch rollback, and failed-move recovery.
  No newer app release exists during this check, so a complete live update remains unverified.
  The first scheduled event, sleep recovery, and ChatGPT restart remain unverified.
  Confluence runbook version 36 adds operations and preserves all 504 prior text blocks.

- 2026-10-19: Added Sill for Mac through the official `saffsanity/sill/sill` Homebrew cask.
  The [vendor download page](https://getsill.app/download.html) links the tap;
  its [cask](https://github.com/Saffsanity/homebrew-sill/blob/main/Casks/sill.rb) declares
  version 0.5.1, a SHA-256-checked official DMG, Apple silicon, and macOS 14 or later.
  Read-only Info.plist checks confirm `/Applications/Sill.app` is 0.5.1 build 563 on the mini.
  Shell syntax checks and `tests/test-mac-bootstrap.sh` pass.
  No app installation, full bootstrap, permissions changes, or desktop interaction ran.
  Confluence synchronization completed in runbook version 35 after an explicitly authorized
  connector retry. Read-back checks confirm the Sill additions and preserve all 499 original
  paragraph, heading, and code blocks; see the [completed handoff](handoffs/2026-10-19-sill-confluence-sync.md).

- 2026-10-09, new-device walkthrough: README and Confluence now document browser authorization and automatic confirmation.
  The Mac bootstrap supports a standalone download before the first Git clone.
  It confirms working developer-tool Git and preserves conflicting clone targets.
  Isolated fixtures pass installation, stale selection, GUI fallback, failure, reuse, and target-preservation checks.
  These fixtures do not verify Apple's live installer or a complete fresh-device bootstrap.

- 2026-10-09, GitHub policy update: Both bootstraps now select HTTPS through a shared CLI authentication helper.
  They no longer generate or enroll GitHub SSH keys, start agents, or change repository remotes.
  This supersedes the mandatory SSH health-check claim in the earlier 2026-10-09 entry below.
  The Mac mini's API identity and private HTTPS Git read pass under existing credentials.
  The updated health check reports no failures and one legacy credential-storage warning.
  Existing credentials, keys, remote URLs, and launchd jobs remain unchanged.
  See [GitHub authentication](github-authentication.md) for setup, evidence, and remaining platform gaps.

- 2026-10-09: The Mac bootstrap includes Edge Beta and Windows App. Microsoft Office supplies OneDrive.
  `pngpaste` 0.2.3 and `btop` 1.4.7 installed locally through Homebrew.
  Verification now requires these tools, `fastfetch`, Microsoft app bundles, and managed Git ignore wiring.
  It checks the active SSH config and host key. Bootstrap stops when verification fails or cannot run.
  Shell syntax checks and both isolated test suites pass.
  The local read-only check finds a missing `~/.ssh/github-known-hosts` link and failed GitHub SSH authentication.
  The SSH helper reports `Host key verification failed`. No trust repair or full bootstrap ran.
  The [manual settings guide](manual-settings.md) documents private exports, account setup, and restore checks.
  Export and restore workflows remain unverified. Native Omarchy behavior remains unverified.

- 2026-09-25: Added the reviewed [iStat Menus 7 export](../istat-menus/README.md) from the local Documents file.
  The source file modification date is 2026-05-23. License and device fields are excluded.
  Plist validation and comparison confirm that all other settings match the source.
  Import of the sanitized copy remains unverified; current app settings were not changed.

- Native Omarchy behavior and the other Macs were not verified during this documentation baseline.
- Check current code, relevant issues, and live evidence before reusing historical claims.
- Record active task details in the existing issue or a [handoff](handoffs/README.md).
- Update this file when verified operating facts change; cite the check and its date.
