# OpenInTerminal One-Click Installer for macOS

A simple one-click macOS installer for [OpenInTerminal](https://github.com/Ji4n1ng/OpenInTerminal).

OpenInTerminal adds a Finder toolbar/dropdown shortcut that lets you quickly:

- Open the current Finder folder in Terminal
- Open the current folder in Finder
- Copy the current folder path

This repo contains a `.command` script that downloads the official latest OpenInTerminal release from GitHub and installs it into `/Applications`.

## Files

| File | Purpose |
| --- | --- |
| `install-openinterminal-one-click.command` | Main one-click installer script |

## What the installer does

1. Fetches the latest release metadata from GitHub:
   `https://api.github.com/repos/Ji4n1ng/OpenInTerminal/releases/latest`
2. Downloads the official `OpenInTerminal.zip` release asset.
3. Extracts `OpenInTerminal.app`.
4. Copies it to `/Applications/OpenInTerminal.app`.
5. Removes the macOS quarantine flag if present.
6. Launches OpenInTerminal once.
7. Tries to enable the Finder extension:
   `wang.jianing.app.OpenInTerminal.OpenInTerminalFinderExtension`
8. Restarts Finder.

## How to use

### Option A: Double-click

1. Download or copy this repo/folder to the Mac.
2. Double-click:

   ```text
   install-openinterminal-one-click.command
   ```

3. If macOS blocks it, right-click the file and choose **Open**.

### Option B: Run from Terminal

From inside this repo folder:

```bash
chmod +x install-openinterminal-one-click.command
./install-openinterminal-one-click.command
```

## If you see “appropriate access privileges” error

macOS may remove execute permissions when a `.command` file is sent through AirDrop, WhatsApp, email, Google Drive, etc.

Fix it with:

```bash
chmod +x /path/to/install-openinterminal-one-click.command
```

Example if the repo is on Desktop:

```bash
chmod +x ~/Desktop/openinterminal-one-click-installer/install-openinterminal-one-click.command
```

Then double-click the file again.

## If the Finder icon does not appear

macOS may require the Finder extension to be enabled manually.

Go to:

```text
System Settings
→ Privacy & Security
→ Extensions
→ Finder Extensions
→ Enable OpenInTerminal
```

Then restart Finder:

```bash
killall Finder
```

To add the icon to Finder toolbar:

1. Open any Finder window.
2. Right-click the toolbar.
3. Choose **Customize Toolbar**.
4. Drag the OpenInTerminal icon into the toolbar.

## Requirements

- macOS
- Internet connection
- `curl`, `ditto`, `/usr/bin/python3` available on the system

These are normally present on modern macOS installations.

## Security notes

- This script downloads only from the official OpenInTerminal GitHub repository.
- It does not collect data.
- It does not ask for credentials.
- It may ask for admin permission only if copying to `/Applications` requires it.
- Review the script before running it on someone else’s Mac.

## Uninstall

Remove the app:

```bash
rm -rf /Applications/OpenInTerminal.app
killall Finder
```

If permission is denied, remove it manually from Finder or use an admin account.

## License

This installer script is provided as-is. OpenInTerminal itself is owned by its original author and licensed under its own project license.
