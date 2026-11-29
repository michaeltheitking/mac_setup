# Bartender settings

[settings.bartenderconfig](settings.bartenderconfig) contains the Default profile and menu bar preferences exported from Bartender 7.2.0 on 2026-11-29.

## Import on a Mac

1. Open Bartender 7.2 or later. Grant the macOS permissions you want Bartender to use.
2. If this Mac already has a configured layout, use **Settings → Advanced → Export Configuration** to save it privately.
3. Choose **Settings → Advanced → Import Configuration**. Select `~/dotfiles/bartender/settings.bartenderconfig`.
4. Check the visible and hidden menu bar items. Keep the private backup until the layout works as expected.

If Bartender requests a license key, use the **Serials for Mac** note in 1Password. A live import on the new Mac remains unverified.

## Refresh the export

1. Choose **Settings → Advanced → Export Configuration** and save the file outside the repository.
2. Review the export and any encoded menu-item data for credentials, private names, local paths, and network information.
3. Replace the reviewed copy and verify that it parses as JSON with `jq empty bartender/settings.bartenderconfig`.
4. Record the source app version, export date, and verification in this guide and the [current-state record](../docs/current-state.md).
