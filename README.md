# System Panel

KDE Plasma 6 widget that opens a full-screen control panel: application menu, quick settings and system monitor. It uses the colors, icons and font of your current theme.

![System Panel full window](screenshots/window.jpg)

**Contents:** [Features](#features) · [Supported versions](#supported-versions) · [Components](#components) · [Install](#install) · [Update, roll back and remove](#update-roll-back-and-remove) · [Troubleshooting](#troubleshooting) · [Keyboard](#keyboard) · [Customize](#customize) · [Code](#code) · [Publish](#publish) · [License](#license)

## Features

- **Applications:** favorites, categories and a search divided into sections: calculations and conversions (Enter copies the result), applications, System Settings pages, files and folders. Files come from KDE's index; if it is off, the search offers to turn it on. Right-click to add or remove favorites.
- **Quick settings:** Wi-Fi, Bluetooth, Do Not Disturb, Night Light, keep awake, power profile, volume and brightness. Right-clicking a card opens its page in System Settings, and the arrow opens the full setting right there. The volume arrow changes the output (speakers, headphones) and sets the volume of each application.
- **More settings:** the second tab of quick settings. Networks, sound, display, notifications, clipboard, disks, vaults, KDE Connect and others, with the same controls as KDE's tray and without leaving the window.
- **Music:** cover, progress and controls for whatever is playing in any player or browser that supports MPRIS.
- **System monitor:** CPU with temperature, memory, GPU (if the computer reports it), disks, battery and the last minute of network traffic. Clicking CPU, memory or GPU shows the applications that use the most and lets you close them.
- **Panel tray:** next to the icon you get the clipboard, notifications with their count, the active settings (Do Not Disturb, keep awake, Night Light, power profile, Bluetooth, battery, Wi-Fi, brightness and volume) and the icons of open applications. Clicking any of them opens its own small window, as in KDE; the main icon opens the full window. The mouse wheel over volume or brightness raises and lowers them, and the middle click does the same as in KDE: mute, airplane mode, turn Bluetooth off, Do Not Disturb, keep awake (battery) and pause Night Light (brightness; if it is not set up, its page opens). A dot on the icon shows that the computer is being kept awake or that Night Light is paused. This lets you remove KDE's tray; for applications, left click opens them and right click shows their menu.
- **Dynamic island:** a small window next to the panel that announces a change of song, Wi-Fi network or Bluetooth, plugging in the charger or a USB drive, a low battery, and an application using the microphone. While hovered, or with the cursor on the System Panel icon, it grows and shows the music, Wi-Fi, Bluetooth and volume controls. It does not appear while Do Not Disturb is on.
- **Top bar:** user, time, date, System Settings and the power and session menu.

Each control appears only if the computer has it. Sensors are read only while the panel is open.

![Dynamic island above the panel](screenshots/island.jpg)

## Supported versions

| Part | Minimum | Tested on |
|---|---|---|
| KDE Plasma | 6.4 | 6.4.5, 6.7.5 and 6.8.4 |
| KDE Frameworks | 6.14 | 6.17, 6.29 and 6.33 |
| Qt and QML (Qt Quick) | 6.8 | 6.9.2, 6.11.2 and 6.12.1 |

- The minimum is set by Plasma 6.4, the first version with all the QML components the widget uses. The Frameworks and Qt minimums are the ones Plasma 6.4 itself requires.
- Each Plasma version was tested with the Frameworks and Qt versions in the same position: 6.4.5 with 6.17 and 6.9.2, and so on.
- On versions earlier than 6.4, Plasma shows a message asking you to update it instead of the widget. It does not work on Plasma 5.
- It is written only in QML and JavaScript: nothing is compiled and it works on any architecture.

To see your versions, open **System Settings → About this System**, or in a terminal:

```bash
plasmashell --version   # Plasma
kinfo                   # Plasma, Frameworks and Qt, along with the computer (part of kinfocenter)
```

## Components

The window, the application menu, the music, the notifications and the session menu use only `plasma-workspace` and what it installs, so they are available on any Plasma. The rest depends on these packages, which a full installation already includes; if one is missing, that control disappears and everything else keeps working. Package names are the ones in Ubuntu and Debian; they may differ in KDE neon and other distributions.

| For | Package |
|---|---|
| Volume, sound outputs and volume per application | `plasma-pa` |
| Wi-Fi | `plasma-nm` |
| Bluetooth | `bluedevil` |
| Battery, power profile, brightness and keep awake | `powerdevil` |
| System monitor and applications that use the most | `ksystemstats` |
| Unit and currency conversion in the search | `plasma-runners-addons` |
| File search | `baloo6` |

The list of applications that use the most also needs the Plasma session to run with systemd, which is the default in KDE neon, Ubuntu, Fedora and Arch.

## Install

No `sudo` needed: it is installed only for your user, in `~/.local/share/plasma/plasmoids/com.github.yahir.systempanel`.

### From git

```bash
git clone https://github.com/Yahir-Hernandez/system_panel_KDE-plasma.git
cd system_panel_KDE-plasma
./install.sh
```

`install.sh` makes a backup of the previous version, keeps your settings and the `.git` folder if there is one, and restarts Plasma.

### From a `.plasmoid` file

```bash
kpackagetool6 --type Plasma/Applet --install system-panel-VERSION.plasmoid
```

It can also be done from the desktop: right-click the panel, **Add or Manage Widgets**, **Get New Widgets**, **Install Widget From Local File**.

### Add it to the panel

The first time: right-click the panel, **Add or Manage Widgets**, search for *System Panel* and drag it to the panel.

### Language

The widget is written in English and includes a Spanish translation in `po/es.po`. Plasma picks one according to the system language.

## Update, roll back and remove

| Action | With git | With the `.plasmoid` file |
|---|---|---|
| Update | `git pull && ./install.sh` | `kpackagetool6 --type Plasma/Applet --upgrade system-panel-VERSION.plasmoid` and restart Plasma |
| Go back to the previous version | `./rollback.sh` | `--upgrade` with the previous file |
| Remove | `kpackagetool6 --type Plasma/Applet --remove com.github.yahir.systempanel` | The same command |

To restart Plasma without logging out: `systemctl --user restart plasma-plasmashell.service`.

The backups made by `install.sh` are kept in `~/.local/state/system-panel`.

## Troubleshooting

- **A control is missing, such as Wi-Fi or brightness:** the computer does not have it or its package is missing; check [Components](#components).
- **The previous version still shows up:** restart Plasma with the command above.
- **The search does not find files:** turn the index on from the message in the search itself, or in **System Settings → File Search**.
- **Plasma 6.4 or 6.5 crashes when opening the CPU or memory detail in a virtual machine without a graphics card:** this is a bug in those Plasma versions, fixed in 6.6.
- **Something else:** report it in [Issues](https://github.com/Yahir-Hernandez/system_panel_KDE-plasma/issues) with your versions and the output of `journalctl --user -b -t plasmashell | grep systempanel`.

## Keyboard

| Key | Action |
|---|---|
| Any letter | Searches |
| Arrows | Pick a result; when not searching, the down arrow moves to the grid |
| Enter | Opens the selection |
| Escape | Closes the open menu or setting, then the search and then the panel |

## Customize

Right-click the icon, **Configure System Panel**:

- **Window:** panel icon, size and columns of the applications, side of the settings, opacity, corners, animations and what appears in the top bar.
- **Quick settings:** which buttons, sliders and "More settings" pages are shown and in which order, and whether the music appears.
- **System monitor:** which gauges are shown and how often they are updated.
- **Dynamic island:** which changes it announces, the percentage at which the battery is low, for how many seconds, where, and whether it opens on hover.
- **Panel icons:** size, spacing, order of the settings and visible applications.

Each page has **Restore defaults**. The keyboard shortcut is set on the shortcuts page.

## Code

| File | Content |
|---|---|
| `contents/ui/main.qml` | Panel icon and tray |
| `contents/ui/Controls.qml` | State of the settings, shared by the window and the tray |
| `contents/ui/AppTray.qml`, `AppMenu.qml` | Icons of open applications and their menus |
| `contents/ui/TrayPopup.qml` | Small window for the clipboard and the notifications |
| `contents/ui/Island.qml` | Dynamic island |
| `contents/ui/Dashboard.qml` | Full window and layout |
| `contents/ui/AppLauncher.qml` | Application menu |
| `contents/ui/QuickSettings.qml` | Quick settings |
| `contents/ui/KdePages.qml`, `SettingPage.qml` | KDE settings opened inside the window |
| `contents/ui/controls/MediaCard.qml` | Music player |
| `contents/ui/SystemMonitor.qml` | System monitor |
| `contents/ui/Config*.qml` | Settings pages |
| `contents/ui/controls/` | One file per control; if a Plasma component is missing, only that control disappears |
| `po/` | Translations; `po/update.sh` regenerates them |
| `screenshots/` | Images used in this document |

## License

LGPL 2.0 or later; the text is in [LICENSE](LICENSE).
