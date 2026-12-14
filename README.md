# xfce_rice

A dark Tokyonight rice for XFCE on Debian: a floating dock, an eww dashboard, rofi menus, picom shadows and an i3lock-color lockscreen. One script installs it and a second one keeps the repo in sync with your desktop.

Built on [Miserable_Xfce](https://github.com/mehedirm6244/Miserable_Xfce) by mehedirm6244.

![Desktop](screenshots/desktop.jpg)

| Dashboard and system stats | Calendar |
|---|---|
| ![Dashboard](screenshots/dashboard.jpg) | ![Calendar](screenshots/calendar.jpg) |
| **App launcher (rofi)** | **Power menu (rofi)** |
| ![Launcher](screenshots/launcher.jpg) | ![Power menu](screenshots/power-menu.jpg) |

## What's in it

| Part | What |
|---|---|
| GTK / Qt | Lavanda-Dark-Compact-Tokyonight, Kvantum LavandaDark |
| Window manager | xfwm4 with the `cirkles` theme, picom |
| Icons / cursor | Zafiro, DMZ-White |
| Panel | Bottom dock (docklike) with custom launchers and gtk.css styling |
| Dashboard | eww sidebar (profile, weather, battery, Wi-Fi, Gmail, media), system stats, calendar |
| Extras | rofi launcher and power menu, skippy-xd overview (Super), i3lock-color lockscreen |
| Fonts | Overpass, feather, Symbols Nerd Font, JetBrainsMono Nerd Font (downloaded) |
| Wallpapers | 8 in `~/.local/share/backgrounds` |

## Shortcuts

| Key | Action |
|---|---|
| `Ctrl+Space` | rofi app launcher |
| `Super` | skippy-xd window overview |
| `Ctrl+Alt+L` | lock with i3lock-color |
| `Ctrl+Alt+T` | terminal |
| `Ctrl+Alt+F` | Thunar |
| `Ctrl+Shift+Esc` | task manager |
| `Shift+Print` / `Alt+Print` | screenshot of a region / window |

The dashboard, stats and calendar open from the dock and panel icons.

## Install

```bash
git clone <this repo> ~/wks/github/xfce_rice
cd ~/wks/github/xfce_rice
./install.sh
```

Options: `--no-deps` (skip apt), `--no-build` (skip building eww, skippy-xd and i3lock-color), `--no-fonts`, `-y`, `--autologin-lock` (see below).

The installer is for Debian/Ubuntu (apt). It:

1. installs the XFCE plugins and tools (and the build dependencies, unless you pass `--no-build`)
2. copies `home/` into `~`, replacing `@HOME@` with your home path. Every file it overwrites is backed up first to `~/.local/share/xfce_rice/backup-<date>/`
3. unpacks the Zafiro icons and downloads JetBrainsMono Nerd Font
4. builds `eww`, `skippy-xd` and `i3lock-color` into `~/.local/bin` if they are not already there
5. reloads xfwm4, the panel and the desktop

Then log out and back in once.

You can run it again safely: files that are already up to date are skipped.

After installing:
- weather city: `~/.config/eww/weather.conf`
- Gmail tile: `~/.config/eww/scripts/gmail --setup` (the app password is stored in the keyring)

## i3lock-color as the login screen

i3lock-color can only lock a running session, so it cannot replace the LightDM greeter. `./install.sh --autologin-lock` sets it up the other way round: LightDM logs you in without a password (`/etc/lightdm/lightdm.conf.d/50-xfce-rice-autologin.conf`), and `~/.config/autostart/lock-on-login.desktop` locks the session with i3lock-color straight away. Unlocking also unlocks the login keyring.

- The script only locks when LightDM's `autologin-user` is you, so a normal password login is not locked twice.
- LightDM autologs in once per boot. After **Abmelden** (logout) you get the LightDM greeter; use **Sperren** (lock) to get back to i3lock-color.
- The desktop can show for a moment before the lock appears. Use full-disk encryption if somebody else could boot the machine.
- Undo: `sudo rm /etc/lightdm/lightdm.conf.d/50-xfce-rice-autologin.conf`

## Updating the repo from your desktop

```bash
./sync.sh    # copies the live rice from ~ into home/ and assets/
```

The list of files lives at the top of `sync.sh`. It turns your home path into `@HOME@`, and it writes empty templates in place of your personal `gmail.json` and `weather.conf`.

## Credits

- [Miserable_Xfce](https://github.com/mehedirm6244/Miserable_Xfce): the base of the dashboard, lock script and layout
- [Lavanda GTK theme](https://github.com/vinceliuice/Lavanda-gtk-theme), [Zafiro icons](https://github.com/zayronxio/Zafiro-icons), [Tokyo Night](https://github.com/folke/tokyonight.nvim) colours
- [eww](https://github.com/elkowar/eww), [rofi](https://github.com/davatorium/rofi), [picom](https://github.com/yshui/picom), [skippy-xd](https://github.com/felixfung/skippy-xd), [i3lock-color](https://github.com/Raymo111/i3lock-color)

Wallpapers, themes and icons belong to their authors.

## License

GPL-3.0, see [LICENSE](LICENSE).
