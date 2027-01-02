#!/bin/bash
set -euo pipefail

packages=(
  # alacritty
  alsa-pipewire
  alsa-pipewire-32bit
  ark
  base-devel
  bash-completion
  bash-language-server
  bat
  bluez
  brightnessctl
  btop
  cava
  clang-tools-extra
  cmake
  cryptsetup
  dconf
  ddcutil
  dmidecode
  docker
  docker-compose
  docker-buildx
  dolphin
  duf
  edk2-ovmf
  exfatprogs
  fastfetch
  fd
  firefox
  fprintd
  fzf
  # fuzzel
  gimp
  glmark2
  gnome-disk-utility
  gparted
  gsettings-desktop-schemas
  gwenview
  incus
  inkscape
  intel-gpu-tools
  intel-media-driver
  jq
  keepassxc
  kitty
  kwalletmanager
  kwallet-pam
  lazygit
  libdrm-32bit
  libgcc-32bit
  libglvnd-32bit
  libpulseaudio-32bit
  libreoffice-calc
  libreoffice-fonts
  libreoffice-gnome
  libreoffice-i18n-ru
  libreoffice-impress
  libspa-bluetooth
  libstdc++-32bit
  libva-32bit
  libva-utils
  lld
  llvm
  lm_sensors
  lsd
  lua-language-server
  lutris
  manpages-ru
  mesa-dri
  mesa-dri-32bit
  mesa-vulkan-intel
  mesa-vulkan-intel-32bit
  meson
  niri
  nmap
  noto-fonts-emoji
  ntfs-3g
  nvme-cli
  nvtop
  obs
  obs-pipewire-audio-capture
  okular
  openbsd-netcat
  openjdk25
  papirus-icon-theme
  pipewire
  poppler
  power-profiles-daemon
  python3-Pillow
  qbittorrent
  qemu-img
  qemu-system-amd64
  qt5-wayland
  qt5ct
  qt6ct
  ranger
  ripgrep
  rtkit
  shellcheck
  shfmt
  # starship
  steam
  swtpm
  tcpdump
  telegram-desktop
  thunderbird-i18n-ru
  # tmux
  udiskie
  uv
  v4l-utils
  virt-manager
  virtualbox-ose
  virtualbox-ose-dkms
  vlc
  void-release-keys
  vscode
  vsv
  vulkan-loader
  vulkan-loader-32bit
  wine
  wine-32bit
  wine-mono
  winetricks
  wireshark-qt
  wl-clipboard
  xdg-desktop-portal
  xdg-desktop-portal-gnome
  xdg-desktop-portal-gtk
  xdg-user-dirs
  xmirror
  xtools
  xorriso
  xwayland-satellite
  zellij
  zoxide
  # zsh
  # zsh-autosuggestions
  # zsh-completions
  # zsh-syntax-highlighting
  zstd
)

doas xbps-install -Suy "${packages[@]}"

xdg-user-dirs-update

cp -r bat cava fastfetch fish kitty lazygit niri noctalia nvim ranger zellij btop gtk-3.0 gtk-4.0 qt5ct qt6ct keepassxc kdeglobals xdg-desktop-portal /home/gluow/.config/
# cp -r alacritty fuzzel tmux starship.toml /home/gluow/.config/
# cp -r .zshrc .bashrc /home/gluow/
mkdir -p /home/gluow/.local/share/color-schemes
cp color-schemes/GruvboxDark.colors /home/gluow/.local/share/color-schemes/
cp images/* /home/gluow/Изображения/
cp lavat.sh .gitconfig /home/gluow/

dbus-run-session -- sh -ec '
gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark
gsettings set org.gnome.desktop.interface cursor-theme Adwaita
gsettings set org.gnome.desktop.interface cursor-size 16
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
'

mkdir -p /home/gluow/.local/state/noctalia
touch /home/gluow/.local/state/noctalia/.setup-complete

git clone https://github.com/void-linux/void-packages.git /home/gluow/void-packages
cd /home/gluow/void-packages
./xbps-src binary-bootstrap
echo XBPS_ALLOW_RESTRICTED=yes >etc/conf

echo 'repository=https://github.com/gluow3377/void-repo/releases/download/current' | doas tee /etc/xbps.d/20-gluow3377.conf
doas xbps-install -Suy
packages2=(
  adw-gtk3
  ayugram-desktop
  font-jetbrains-mono-nerd
  lavat
  noctalia
  noctalia-greeter
  opencode
  opencode-desktop
  pokemon-colorscripts
  throne
)

doas xbps-install -Suy "${packages2[@]}"

git clone https://github.com/gluow3377/void-repo.git /home/gluow/void-repo
cp -r /home/gluow/void-repo/srcpkgs/* srcpkgs/
rm -rf /home/gluow/void-repo

./xbps-src pkg font-times-new-roman
./xbps-src pkg PrismLauncher-offline
./xbps-src pkg obsidian
./xbps-src pkg max-messenger
./xbps-src pkg rar

doas xbps-install -Suy --repository hostdir/binpkgs/nonfree font-times-new-roman
doas xbps-install -Suy --repository hostdir/binpkgs PrismLauncher-offline
doas xbps-install -Syu --repository hostdir/binpkgs/nonfree obsidian
doas xbps-install -Syu --repository hostdir/binpkgs/nonfree max-messenger
doas xbps-install -Syu --repository hostdir/binpkgs/nonfree rar

fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher'
fish -c 'fisher install IlanCosman/tide@v6'
fish -c "tide configure --auto --style=Rainbow --prompt_colors='16 colors' --show_time='24-hour format' --rainbow_prompt_separators=Round --powerline_prompt_heads=Sharp --powerline_prompt_tails=Round --powerline_prompt_style='Two lines, character' --prompt_connection=Disconnected --powerline_right_prompt_frame=No --prompt_spacing=Compact --icons='Many icons' --transient=Yes"

mkdir -p /home/gluow/.config/pipewire/pipewire.conf.d
ln -s /usr/share/examples/wireplumber/10-wireplumber.conf /home/gluow/.config/pipewire/pipewire.conf.d/
ln -s /usr/share/examples/pipewire/20-pipewire-pulse.conf /home/gluow/.config/pipewire/pipewire.conf.d/

doas mkdir -p /etc/alsa/conf.d
doas ln -s /usr/share/alsa/alsa.conf.d/50-pipewire.conf /etc/alsa/conf.d
doas ln -s /usr/share/alsa/alsa.conf.d/99-pipewire-default.conf /etc/alsa/conf.d

doas sed -i 's/^command = .*/command = "noctalia-greeter-session -- --user gluow --session-wrapper dbus-run-session"/' /etc/greetd/config.toml

doas tee /var/lib/noctalia-greeter/greeter.toml >/dev/null <<'EOF'
[appearance]
scheme = "Gruvbox"
password_style = "random"

[keyboard]
layout = "us,ru"
options = "grp:alt_shift_toggle"

[auth]
allow_empty_password = true
request_timeout = 60
EOF

doas sed -i 's/^#\?CGROUP_MODE=.*/CGROUP_MODE=unified/' /etc/rc.conf
doas sed -i '/auth       requisite    pam_nologin.so/a auth       [success=1 default=ignore] pam_unix.so nodelay\nauth       sufficient   pam_fprintd.so max-tries=1 timeout=30' /etc/pam.d/greetd
doas sed -i '/auth       include      system-local-login/a auth       optional     pam_kwallet5.so force_run' /etc/pam.d/greetd
doas sed -i '/session    include      system-local-login/a session    optional     pam_kwallet5.so force_run' /etc/pam.d/greetd

doas usermod -aG libvirt,bluetooth,wireshark,_incus-admin,docker gluow
doas ln -s /etc/sv/{libvirtd,virtlockd,virtlogd,bluetoothd,power-profiles-daemon,incus,greetd,docker} /var/service/
doas touch /etc/sv/{incus,docker}/down

fprintd-enroll -f right-index-finger "$USER"

doas bash noctalia/setup-fan-permissions.sh gluow

doas xbps-reconfigure -fa

doas zfs snapshot -r zroot@postinstall

doas reboot
