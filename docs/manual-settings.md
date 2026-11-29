# Manual settings backup and restore

Reviewed: 2026-10-09. Sources: this repository, local file inventory, and the linked vendor documentation.
These instructions do not establish that an export or restore succeeded on another machine.

## Before replacing a Mac

1. Run `./verify.sh`. Record failures before changing anything.
2. Save exports and screenshots in a private backup outside every Git checkout.
3. Use an encrypted backup destination with an off-device copy. Confirm that you can read it.
4. Record the app version and export date. Keep account recovery information in your password manager.
5. Exclude credentials, authentication databases, browser profiles, and agent conversation directories.

Find the required app serial numbers in the **Serials for Mac** note in 1Password.

Review exports before sharing them. Device identifiers, private hosts, snippets, and clipboard records can be sensitive.
Do not export browser passwords to CSV or copy session tokens between devices.

## Settings with a specific backup route

| App or configuration  | Before replacement                                                                                                                                                   | Restore and verify                                                                                                                                                                        |
| --------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| iStat Menus 7         | Export through the app. Keep the full export private. Follow [the refresh rules](../istat-menus/README.md) before updating the reviewed repo copy.                   | Export the target settings for rollback. Import through iStat Menus, activate separately, and check menu items. The sanitized repo copy's import remains unverified.                      |
| Bartender 7           | Use **Settings → Advanced → Export Configuration**. Follow the [review and refresh steps](../bartender/README.md#refresh-the-export).                                | Use **Import Configuration** in the same settings panel. Activate Bartender as needed and check visible and hidden menu items.                                                            |
| Raycast               | Run **Export Settings & Data**. Save the export privately. Retain its export passphrase separately when requested.                                                   | Run **Import Settings & Data** and select the required categories. Check hotkeys, extensions, snippets, and quicklinks. Authorize extensions separately.                                  |
| OpenLogi              | Quit the GUI and resident agent. Copy `${XDG_CONFIG_HOME:-$HOME/.config}/openlogi/config.toml` to the private backup. Record the app version.                        | Back up the target file, then copy the reviewed file into the same configuration path. Relaunch OpenLogi. Check device selection, DPI, buttons, and per-app mappings.                     |
| Microsoft Edge Beta   | Check **Settings > Profiles > Sync** for every profile. Export important favorites through the Favorites menu as a private HTML fallback.                            | Sign in to the same profiles and select sync categories. Check favorites and extensions. Import the HTML fallback only when needed to avoid duplicates. Reauthorize sites and extensions. |
| Windows App           | Use the app's PC export control when available. Save RDP files privately. Record workspace/feed URLs, gateways, and display options separately.                      | Import saved PCs through the app. Re-add feeds and gateways where necessary. Reenter credentials through the app or password manager. Test one intended connection.                       |
| OneDrive              | Record accounts, sync-folder locations, **Account > Choose Folders** selections, and offline-folder choices. Check sync errors and unsynced files.                   | Bootstrap installs OneDrive when needed. Sign in, select the intended folder location, and reapply per-account folder choices. Confirm sync status and open a representative file.        |
| Cursor and Zed        | Open user settings and keybindings from the editor. Back up customized text files when present. Record extensions and themes. Review files for embedded credentials. | Restore compatible settings and keybindings. Reinstall extensions and authorize accounts. Check shortcuts and one project. Do not copy entire editor profiles or caches.                  |
| btop                  | If customized, back up `${XDG_CONFIG_HOME:-$HOME/.config}/btop/btop.conf` after closing btop.                                                                        | Preserve the target file before replacing it. Run btop and check layout, colors, and controls. Default settings need no private backup.                                                   |
| Local shell overrides | Back up `.zshrc.private` when present. Save custom `.zprofile` additions separately from Homebrew initialization.                                                    | Restore reviewed overrides manually. Bootstrap restores Homebrew initialization. Open a fresh terminal and test the relevant command.                                                     |

OpenLogi stores physical device keys in its configuration. Inspect them before transferring settings to different hardware.
Its current schema can differ from an older export. Fix reported compatibility errors before testing device behavior.
Do not back up its lock file as configuration.

Raycast exports can include clipboard history, snippets, notes, and account-related extension settings.
Keep them private. Import only needed categories; do not use **Import AI chats as copies** for a settings-only restore.
That operation can replace cloud-synced chat data across devices.

OneDrive folder selections are specific to each computer and account.
Cloud-only files are not offline backups. Download needed files before including them in an offline backup.
Bootstrap does not choose folders, enable folder backup, or move user files.

Windows App also provides documented bookmark export commands.
Use the installed version's help before exporting through its CLI:

```sh
'/Applications/Windows App.app/Contents/MacOS/Windows App' --script bookmark export help
```

The command above displays help only. Do not publish exported connection details.
Saved PC exports do not replace workspace sign-in or stored credentials.

## Preferences that require manual recreation or account setup

No app-specific export route was verified for the preferences below.
Save private screenshots or short notes, then recreate the settings through the installed app.
Use an app's supported export if your version provides one. Back up target settings before importing.

Bootstrap reminds you to open Fantastical and activate it.

| App or area                                           | Record and restore                                                                                                                                                                                           | Observable check                                                                                       |
| ----------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------ |
| Fantastical and Microsoft Office                      | Calendar/mail accounts, display choices, default apps, and custom shortcuts. Back up local templates, macros, and signatures separately when used.                                                           | Check the intended account and one calendar, document template, or signature.                          |
| Screens 5                                             | Sign in to the Mac App Store. Restore your existing purchase in Screens if needed. Set up the saved computer and its credentials.                                                                            | Connect to the intended Mac and check display and input.                                               |
| Sill                                                  | On a new Mac, grant Screen Recording and Accessibility through macOS when prompted; allow local-network access if requested. Pair the intended iPhone or iPad through Sill. Bootstrap installs the app only. | Check a shared window and input from the paired device.                                                |
| ProtonVPN and Tailscale                               | Custom connection choices and split-routing preferences when used. Sign in and enroll the new device through the app.                                                                                        | Check the intended connection and reachable resource. Retire old devices separately.                   |
| VLC, GeForce NOW, GrandPerspective                    | Customized playback, streaming, shortcuts, scan exclusions, and display preferences.                                                                                                                         | Test playback, one game session, or one selected scan.                                                 |
| 1Password, Notion, Todoist, Linear, Raindrop, Spotify | Use their normal account sign-in and recovery. Record local shortcuts and account choices privately.                                                                                                         | Confirm the expected account and one known item.                                                       |
| Claude, Codex, ChatGPT                                | Repo-managed instructions and Claude settings restore through setup. Reauthorize plugins and connectors. Keep volatile agent homes local.                                                                    | Check instruction links and one intended connector. Configuration files do not prove connector access. |
| macOS                                                 | Login items, default browser, keyboard shortcuts, displays, and app permissions. Reapply through System Settings.                                                                                            | Check permissions and the affected app workflow.                                                       |

The repo already restores Ghostty, Zsh, Powerlevel10k, Tmux, SSH, and shared agent files through managed links.
Use [Omarchy's separate capture workflow](../omarchy/README.md) for personal Linux desktop settings.
Neovim remains machine-local under [ADR 0001](decisions/0001-neovim-config-is-machine-local.md).
Dropbox remains optional. Its shell helper does not install or configure Dropbox.

## After bootstrap

Run `./verify.sh` and check the bootstrap summary for desktop steps that need attention.
Use the checklist below, then complete the manual restore checks for the apps you use.
Keep the old machine and private backups until the required workflows work on the replacement.
File equality, application presence, and successful sign-in each prove different parts of restoration.
Record actual imports and workflow results before describing a restore as verified.

### First-login checklist

1. **1Password and Edge Beta.** Sign in to 1Password. Install its Edge extension if needed. Unlock it and test a passkey on a site where you already use one. [1Password browser guide](https://support.1password.com/getting-started-browser/)
2. **OneDrive.** Sign in, confirm the expected folder choices, and open one synced file.
3. **Tailscale and Screens 5.** Sign in to Tailscale. Connect to the Mac mini through Screens and check the display and input.
4. **Time Machine.** If you use it, confirm that the first backup completes. [Apple Time Machine guide](https://support.apple.com/en-us/104984)

## Vendor references

- [Raycast import and export](https://manual.raycast.com/import-export)
- [OpenLogi configuration and recovery](https://github.com/AprilNEA/OpenLogi/blob/master/docs/CONFIGURATION.md)
- [Edge sync settings](https://support.microsoft.com/en-us/edge/change-and-customize-sync-settings-in-microsoft-edge)
- [Windows App macOS CLI](https://learn.microsoft.com/en-us/windows-app/cli-macos)
- [OneDrive folder selection](https://support.microsoft.com/en-us/onedrive/choose-which-onedrive-folders-you-want-to-sync-on-windows-or-macos)
- [Office cask package choices](https://github.com/Homebrew/homebrew-cask/blob/master/Casks/m/microsoft-office.rb)
- [OneDrive cask](https://formulae.brew.sh/cask/onedrive)
- [Sill installation, permissions, and pairing](https://getsill.app/download.html) (reviewed 2026-10-19)
