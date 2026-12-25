# Lumora Welcome Center

A Python + PySide6 first-run application for Lumora.

## Features in this build

- Desktop Layouts (Lumora, Cupertino, Redmond) use a clean reset-and-apply: all layout-managed extensions (Dash to Dock, Dash to Panel, ArcMenu, Kiwi, Kiwi Menu) are disabled, GNOME gets a moment, then only the chosen layout's extensions are enabled. Simple Pleasures is always on. The app then offers to log out, because panel and dock extensions only unload fully on a fresh login. Until you log out and back in, the layout buttons stay grayed out.
- Optional Features page with four independent toggles: Vitals, Emoji Picker (Emoji Copy), Wobbly Windows, Magic Lamp. Layout switching never touches them.
- Main menu using the existing Lumora branding and a native Qt layout.
- Interactive GNOME desktop tour with six short steps.
- NVIDIA PCI hardware detection and an opt-in button to install Ubuntu's recommended proprietary driver using `ubuntu-drivers install` after administrator authorization through PolicyKit.
- Main-menu **App Support** page with a reversible Wine Stable switch. Enabling it installs `winehq-stable`; disabling it asks for confirmation and removes that package through PolicyKit.
- Existing software catalog and install/remove workflow (7 original categories / 53 original entries preserved).
- Wine Stable entry using the already-configured WineHQ APT repository (`winehq-stable`).
- First-run Welcome Center launches automatically at the first GNOME login through XDG autostart; it no longer depends on a checkbox trigger. It stops auto-launching after the user finishes or closes the first-run experience.
- Software moved to the right-hand main-menu column, the center uses the full Lumora app mark, and the app icon artwork has slightly more padding so it appears smaller.

The previous Chat Room, Donate, Shop, Desktop Layout, and GitHub menu/footer items are not included.

## Build dependencies

On Ubuntu 26.04:

```bash
sudo apt install python3-pyside6.qtwidgets flatpak polkitd pkexec
```

## Configuration

System paths, executable names, URLs, package names, GNOME extension IDs, and desktop settings panels are defined in `/etc/lumora-welcome/config.json`. Set `LUMORA_WELCOME_CONFIG` to use a different JSON file. Individual overrides remain available through `LUMORA_WELCOME_DATA`, `LUMORA_LAYOUT_IMAGE_DIR`, `LUMORA_LAYOUT_SCRIPT`, and `LUMORA_WELCOME_LOGO`.

## Install into the Lumora build environment

From this directory:

```bash
sudo ./install.sh
```

Then launch it with:

```bash
lumora-welcome
```

## Notes

- Wine Stable assumes the WineHQ repository and signing key are already configured in the target Lumora image. The app does not add the repository.
- NVIDIA driver installation is optional, requires an internet connection and administrator approval, and may require a reboot. It delegates hardware matching to Ubuntu's `ubuntu-drivers` tool rather than selecting a driver version itself.
- Run `./test.sh` for Python syntax, shell syntax, and catalog/autostart checks. The Qt interface, XDG autostart behavior, Polkit prompts, and real APT install/remove still need an interactive test in a Lumora VM before shipping an ISO.
- To retest first-run autostart on an existing test account, remove `~/.config/lumora-welcome/done`, log out, and log back in.
