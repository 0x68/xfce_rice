#!/usr/bin/env bash
# xfce_rice installer: Tokyonight XFCE rice (Lavanda GTK, cirkles xfwm4, Zafiro icons,
# docklike panel, eww dashboard, rofi, picom, skippy-xd expose, i3lock-color lockscreen).
#
#   ./install.sh               everything
#   ./install.sh --no-deps     skip apt packages
#   ./install.sh --no-build    skip building eww / skippy-xd / i3lock-color
#   ./install.sh --no-fonts    skip downloading JetBrainsMono Nerd Font
#   ./install.sh -y            don't ask for confirmation
#   ./install.sh --autologin-lock   LightDM logs you in and i3lock-color is the login screen
#
# Files that would be overwritten are backed up to ~/.local/share/xfce_rice/backup-<date>/.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$REPO/home"
BACKUP="$HOME/.local/share/xfce_rice/backup-$(date +%Y%m%d-%H%M%S)"
BUILD_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/xfce_rice/build"
NF_VERSION="v3.5.1"

DO_DEPS=1 DO_BUILD=1 DO_FONTS=1 ASSUME_YES=0 DO_AUTOLOGIN=0
for a in "$@"; do
  case $a in
    --no-deps)  DO_DEPS=0 ;;
    --no-build) DO_BUILD=0 ;;
    --no-fonts) DO_FONTS=0 ;;
    -y|--yes)   ASSUME_YES=1 ;;
    --autologin-lock) DO_AUTOLOGIN=1 ;;
    -h|--help)  sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $a" >&2; exit 1 ;;
  esac
done

c_b='\033[1;34m' c_g='\033[1;32m' c_y='\033[1;33m' c_r='\033[1;31m' c_0='\033[0m'
step() { printf "${c_b}==>${c_0} %s\n" "$*"; }
ok()   { printf "${c_g}  ✓${c_0} %s\n" "$*"; }
warn() { printf "${c_y}  !${c_0} %s\n" "$*"; }
die()  { printf "${c_r}  ✗${c_0} %s\n" "$*" >&2; exit 1; }

[ "$(id -u)" -ne 0 ] || die "run as your normal user, not root (sudo is used where needed)"
[ -d "$SRC" ] || die "$SRC missing - run from a full clone of the repo"

echo
printf "${c_b}xfce_rice${c_0} will install into %s\n" "$HOME"
echo "  deps: $([ $DO_DEPS = 1 ] && echo yes || echo no)   build: $([ $DO_BUILD = 1 ] && echo yes || echo no)   fonts: $([ $DO_FONTS = 1 ] && echo yes || echo no)"
echo "  backups of replaced files: $BACKUP"
if [ $ASSUME_YES = 0 ]; then
  read -rp "Continue? [y/N] " r; [[ $r =~ ^[Yy] ]] || exit 0
fi

# ---------------------------------------------------------------- packages
APT_PKGS=(
  xfce4 xfce4-goodies xfconf
  xfce4-docklike-plugin xfce4-pulseaudio-plugin xfce4-clipman-plugin xfce4-xkb-plugin
  xfce4-power-manager-plugins xfce4-genmon-plugin xfce4-notifyd xfce4-screenshooter xfce4-taskmanager
  picom rofi xss-lock playerctl jq pulseaudio-utils libnotify-bin blueman
  dmz-cursor-theme qt5-style-kvantum qt6-style-kvantum
  imagemagick x11-utils x11-xserver-utils
  python3 python3-gi gir1.2-secret-1 curl unzip git fontconfig
)
BUILD_PKGS=(
  build-essential pkg-config autoconf automake cargo rustc
  libgtk-3-dev libgtk-layer-shell-dev libdbusmenu-gtk3-dev libpango1.0-dev libcairo2-dev libglib2.0-dev
  libx11-dev libxft-dev libxrender-dev libxcomposite-dev libxdamage-dev libxfixes-dev libxext-dev
  libxinerama-dev libxrandr-dev libjpeg-dev libpng-dev libgif-dev libimlib2-dev
  libpam0g-dev libxcb1-dev libxkbcommon-dev libxkbcommon-x11-dev libxcb-util-dev libxcb-xrm-dev
  libxcb-xinerama0-dev libxcb-randr0-dev libxcb-image0-dev libxcb-composite0-dev libxcb-xkb-dev libev-dev
)

if [ $DO_DEPS = 1 ]; then
  step "Installing packages"
  if command -v apt-get >/dev/null; then
    pkgs=("${APT_PKGS[@]}"); [ $DO_BUILD = 1 ] && pkgs+=("${BUILD_PKGS[@]}")
    avail=()
    for p in "${pkgs[@]}"; do
      if apt-cache show "$p" >/dev/null 2>&1; then avail+=("$p"); else warn "package not available: $p"; fi
    done
    sudo apt-get update
    sudo apt-get install -y --no-install-recommends "${avail[@]}"
    ok "packages installed"
  else
    warn "no apt-get: install these yourself: ${APT_PKGS[*]}"
  fi
fi

# ---------------------------------------------------------------- dotfiles
step "Copying dotfiles"

# xfconfd keeps settings in memory and writes them back; stop it so our XML wins.
pkill -u "$USER" -x xfconfd 2>/dev/null || true

cd "$SRC"
RENDER=$(mktemp); trap 'rm -f "$RENDER"' EXIT
n=0
while IFS= read -r -d '' f; do
  rel="${f#./}"; dst="$HOME/$rel"
  # Keep the user's own eww personal settings if they exist
  case $rel in .config/eww/gmail.json|.config/eww/weather.conf) [ -e "$dst" ] && continue ;; esac
  src="$f"
  if [ ! -L "$f" ] && grep -qIF '@HOME@' "$f" 2>/dev/null; then
    src="$RENDER"; sed "s|@HOME@|$HOME|g" "$f" > "$src"; chmod --reference="$f" "$src"
  fi
  [ -e "$dst" ] && cmp -s "$src" "$dst" && continue          # already up to date
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mkdir -p "$BACKUP/$(dirname "$rel")"
    cp -a "$dst" "$BACKUP/$rel"
  fi
  mkdir -p "$(dirname "$dst")"
  rm -f "$dst"
  cp -a "$src" "$dst"
  n=$((n+1))
done < <(find . \( -type f -o -type l \) -print0)
ok "$n files installed or updated"
[ -d "$BACKUP" ] && ok "backup in $BACKUP"

step "Installing Zafiro icon theme"
mkdir -p "$HOME/.local/share/icons"
tar -C "$HOME/.local/share/icons" -xJf "$REPO/assets/Zafiro.tar.xz"
gtk-update-icon-cache -q -f "$HOME/.local/share/icons/Zafiro" 2>/dev/null || true
ok "Zafiro"

# ---------------------------------------------------------------- fonts
if [ $DO_FONTS = 1 ]; then
  step "Fonts"
  fdir="$HOME/.local/share/fonts/NerdFonts"
  if fc-list | grep -q "JetBrainsMono Nerd Font"; then
    ok "JetBrainsMono Nerd Font already installed"
  else
    mkdir -p "$fdir"; tmp=$(mktemp -d)
    curl -fL --progress-bar -o "$tmp/jbm.zip" \
      "https://github.com/ryanoasis/nerd-fonts/releases/download/$NF_VERSION/JetBrainsMono.zip"
    unzip -qo "$tmp/jbm.zip" '*.ttf' -d "$fdir"
    rm -rf "$tmp"
    ok "JetBrainsMono Nerd Font"
  fi
fi
fc-cache -f >/dev/null 2>&1 || true

# ---------------------------------------------------------------- builds
need_build() { [ ! -x "$HOME/.local/bin/$1" ]; }
clone() { # url dir
  if [ -d "$BUILD_DIR/$2/.git" ]; then git -C "$BUILD_DIR/$2" pull -q --ff-only || true
  else git clone -q --depth 1 --recursive "$1" "$BUILD_DIR/$2"; fi
}

if [ $DO_BUILD = 1 ]; then
  mkdir -p "$BUILD_DIR" "$HOME/.local/bin"

  if need_build eww; then
    step "Building eww (takes a few minutes)"
    clone https://github.com/elkowar/eww eww
    ( cd "$BUILD_DIR/eww" && cargo build -q --release --no-default-features --features x11 )
    install -m755 "$BUILD_DIR/eww/target/release/eww" "$HOME/.local/bin/eww"
    ok "eww"
  else ok "eww already in ~/.local/bin"; fi

  if need_build skippy-xd; then
    step "Building skippy-xd"
    clone https://github.com/felixfung/skippy-xd skippy-xd
    make -s -C "$BUILD_DIR/skippy-xd"
    install -m755 "$BUILD_DIR/skippy-xd/skippy-xd" "$HOME/.local/bin/skippy-xd"
    ok "skippy-xd"
  else ok "skippy-xd already in ~/.local/bin"; fi

  if need_build i3lock-color; then
    step "Building i3lock-color"
    clone https://github.com/Raymo111/i3lock-color i3lock-color
    ( cd "$BUILD_DIR/i3lock-color" && autoreconf -fi >/dev/null && mkdir -p build && cd build \
      && ../configure -q --prefix=/usr --sysconfdir=/etc --disable-sanitizers && make -s )
    install -m755 "$BUILD_DIR/i3lock-color/build/i3lock" "$HOME/.local/bin/i3lock-color"
    [ -e /etc/pam.d/i3lock ] || sudo install -m644 "$BUILD_DIR/i3lock-color/pam/i3lock" /etc/pam.d/i3lock
    ok "i3lock-color"
  else ok "i3lock-color already in ~/.local/bin"; fi
fi

# ---------------------------------------------------------------- apply
step "Applying settings"
# Lock screen command used by xflock4
command -v xfconf-query >/dev/null && \
  xfconf-query -c xfce4-session -p /general/LockCommand -n -t string -s "$HOME/.local/bin/miserable-lock" 2>/dev/null || true
# xss-lock (autostart) does idle and suspend locking; the power manager must not lock too,
# or a second i3lock starts and fails to grab the keyboard. light-locker is disabled via autostart.
command -v xfconf-query >/dev/null && \
  xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/lock-screen-suspend-hibernate -n -t bool -s false 2>/dev/null || true
# --autologin-lock: LightDM logs this user in without a password and the session locks
# itself with i3lock-color at once, so i3lock-color is what you see at boot.
if [ $DO_AUTOLOGIN = 1 ]; then
  sudo install -d -m755 /etc/lightdm/lightdm.conf.d
  sed "s|@USER@|$(id -un)|g" "$REPO/etc/50-xfce-rice-autologin.conf" |
    sudo tee /etc/lightdm/lightdm.conf.d/50-xfce-rice-autologin.conf >/dev/null
  ok "LightDM autologin + i3lock-color at login (undo: sudo rm /etc/lightdm/lightdm.conf.d/50-xfce-rice-autologin.conf)"
fi
[ -f "$HOME/.Xresources" ] && command -v xrdb >/dev/null && [ -n "${DISPLAY:-}" ] && xrdb -merge "$HOME/.Xresources" || true

if [ -n "${DISPLAY:-}" ] && pgrep -u "$USER" -x xfce4-session >/dev/null; then
  ( xfwm4 --replace >/dev/null 2>&1 & )
  xfce4-panel -r 2>/dev/null || true
  xfdesktop --reload 2>/dev/null || true
  pkill -u "$USER" -x light-locker 2>/dev/null || true
  pgrep -u "$USER" -x xss-lock >/dev/null || ( setsid xss-lock -- "$HOME/.local/bin/miserable-lock" >/dev/null 2>&1 & )
  pgrep -u "$USER" -x picom >/dev/null || ( setsid picom --config "$HOME/.config/picom.conf" >/dev/null 2>&1 & )
  ok "XFCE reloaded"
else
  warn "not inside a running XFCE session: log in to XFCE to see the rice"
fi

echo
printf "${c_g}Done.${c_0} Log out and back in once so every setting is picked up.\n"
echo "Optional: set your city in ~/.config/eww/weather.conf; Gmail tile: ~/.config/eww/scripts/gmail --setup"
[ -d "$BACKUP" ] && echo "Restore old files: cp -a $BACKUP/. ~/"
