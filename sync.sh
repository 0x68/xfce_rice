#!/usr/bin/env bash
# Snapshot the rice that is live in $HOME into this repo (the reverse of install.sh).
# Run it after tweaking your desktop, then commit. Paths under $HOME are stored as @HOME@.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DST="$REPO/home"

# Everything that makes up the rice, relative to $HOME.
FILES=(
  .Xresources
  .assets
  .themes/Lavanda-Dark-Compact-Tokyonight
  .themes/cirkles
  .local/share/backgrounds
  .local/share/fonts/overpass-bold.ttf
  .local/share/fonts/overpass-extrabold.ttf
  .local/share/fonts/overpass-extralight.ttf
  .local/share/fonts/overpass-heavy.ttf
  .local/share/fonts/overpass-italic.ttf
  .local/share/fonts/overpass-light.ttf
  .local/share/fonts/overpass-regular.ttf
  .local/share/fonts/overpass-semibold.ttf
  .local/share/fonts/overpass-thin.ttf
  .local/share/fonts/feather.ttf
  .local/share/fonts/SymbolsNerdFontMono-Regular.ttf
  .local/bin/eww-toggle
  .local/bin/lock.sh
  .local/bin/miserable-clock
  .local/bin/miserable-lock
  .local/bin/miserable-login-lock
  .local/bin/miserable-power
  .local/bin/skippy.sh
  .config/autostart/picom.desktop
  .config/autostart/skippy-xd.desktop
  .config/autostart/keyboard-tweaks.desktop
  .config/autostart/xss-lock.desktop
  .config/autostart/lock-on-login.desktop
  .config/autostart/light-locker.desktop
  .config/autostart/xfce4-screensaver.desktop
  .config/eww
  .config/fastfetch
  .config/ghostty
  .config/gtk-3.0/gtk.css
  .config/gtk-4.0/gtk.css
  .config/Kvantum
  .config/picom.conf
  .config/rofi
  .config/skippy-xd
  .config/starship.toml
  .config/xfce4/helpers.rc
  .config/xfce4/panel
  .config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/xfce4-keyboard-shortcuts.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/xfce4-notifyd.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/xfce4-terminal.xml
  .config/xfce4/xfconf/xfce-perchannel-xml/thunar.xml
)


rm -rf "$DST"
mkdir -p "$DST"
cd "$HOME"
for f in "${FILES[@]}"; do
  if [ -e "$f" ]; then
    cp -a --parents "$f" "$DST/"
  else
    echo "skip (missing): ~/$f" >&2
  fi
done

# Drop backups, and replace personal data with templates
find "$DST" -name '*.bak-*' -delete
printf '{"address": ""}\n' > "$DST/.config/eww/gmail.json"
cat > "$DST/.config/eww/weather.conf" <<'EOF'
# Dashboard weather. Leave CITY empty to let wttr.in guess from your IP address,
# or set it, e.g. CITY="Oldenburg". UNIT is metric or imperial.
CITY=""
UNIT="metric"
EOF

# The systray remembers every tray item it has seen, Wi-Fi network names included: drop those lists
sed -i '/<property name="known-legacy-items"/,/<\/property>/d; /<property name="known-items"/,/<\/property>/d' \
  "$DST/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml"

# Make paths portable: /home/<you> -> @HOME@ in every text file
grep -rlIF "$HOME" "$DST" | while IFS= read -r f; do
  sed -i "s|$HOME|@HOME@|g" "$f"
done

# Icon theme as one archive (tens of thousands of small files otherwise)
mkdir -p "$REPO/assets"
if [ -d "$HOME/.local/share/icons/Zafiro" ]; then
  tar -C "$HOME/.local/share/icons" -cJf "$REPO/assets/Zafiro.tar.xz" Zafiro
fi

echo "Synced into $DST"
