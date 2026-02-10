#!/bin/bash

echo "Void-kampff protocol started..."

set -e

GREEN="\033[0;32m"
NOCOLOR="\033[0m"

validate_file_exists () {
    pkg_file=$1
    if [ ! -f "$pkg_file" ]; then
        echo "The file package was not found."
        exit 1
    fi
}

install_distro_packages () {
    local -n current_pkg_array=$1

    for pkg in "${current_pkg_array[@]}"; do
        if pacman -Qi "$pkg" &> /dev/null; then
            echo "$pkg is already in the collective."
        else
            echo "Installing pacman package: $pkg"
            sudo pacman -S "$pkg" --noconfirm
        fi
    done
}

validate_file_exists "./packages/pacman.conf"
source ./packages/pacman.conf

echo -e "${GREEN}Updating system...${NOCOLOR}"
sudo pacman -Syu --noconfirm

# Installation of yay to get access to AUR
if ! command -v yay &> /dev/null; then
  echo -e "${GREEN}Installing yay...${NOCOLOR}"
  sudo pacman -S --needed git base-devel --noconfirm

  git clone https://aur.archlinux.org/yay.git

  cd yay

  makepkg -si --noconfirm
  cd ..
  rm -rf yay
else
  echo "yay is already in the collective"
fi


echo -e "${GREEN}Installing system utilities...${NOCOLOR}"
install_distro_packages SYSTEM_PKGS

echo -e "${GREEN}Installing development utilities...${NOCOLOR}"
install_distro_packages DEV_PKGS

validate_file_exists "./packages/flatpak.conf"
source ./packages/flatpak.conf

echo -e "${GREEN}Installing flatpak utilities...${NOCOLOR}"
for pkg in "${FLATPAK_PKGS[@]}"; do
    if ! flatpak list --app | grep -q "$pkg" &> /dev/null; then
        echo "Installing flatpak package: $pkg"
        flatpak install flathub "$pkg" --noninteractive --assumeyes
    else
        echo "$pkg is already in the collective."
    fi
done 

source ./dotfiles/dot.sh

echo -e "${GREEN}Finished. System is now empathetic.${NOCOLOR}"
