#!/bin/bash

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
