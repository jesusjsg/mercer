#!/bin/bash

HOME_DIR="$HOME"
DOWNLOAD_DIR="$HOME/dotfiles"

REPO_OWNER="jesusjsg"
REPO_NAME="dotfiles"
REPO_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}.git"

if [ ! -d "$DOWNLOAD_DIR" ]; then
    echo "No dotfiles detected. Cloning the collective memory..."
    git clone "${REPO_URL}" "$DOWNLOAD_DIR"
else
    echo "Dotfiles already exist. Pulling the latest memories..."
    git -C "$DOWNLOAD_DIR" pull
fi

stow_package() {
    echo "Stowing $1 into the collective..."
    stow -d "$DOWNLOAD_DIR" -t "$HOME_DIR" "$1" --adopt
}

stow_package wallpapers
stow_package kitty
stow_package zsh
stow_package hypr
stow_package tmux
