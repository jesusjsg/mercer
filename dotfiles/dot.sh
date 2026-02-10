#!/bin/bash

HOME_DIR="$HOME"
DOWNLOAD_DIR="$HOME/dotfiles"

REPO_OWNER="jesusjsg"
REPO_NAME="dotfiles"
REPO_URL="https://github.com/${REPO_OWNER}/${REPO_NAME}.git"

if [ ! -d "$DOWNLOAD_DIR" &> /dev/null ]; then
    echo "Downloading dotfiles..."
    git clone "${REPO_URL}" "$DOWNLOAD_DIR"
else
    echo "Dotfiles already exists. Pulling the last changes..."
    cd "$DOWNLOAD_DIR" && git pull && cd - > /dev/null
fi

if [ $? -eq 0 ]; then
    cd "$DOWNLOAD_DIR"
    stow wallpapers --adopt
    stow kitty --adopt
    stow zsh --adopt
fi
