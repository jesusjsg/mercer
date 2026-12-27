#!/bin/bash

# Mercer — a personal "Empathy box" for provisioning.
# Sources the collectives from packages/ and administers the Voight-Kampff test.

set -e

GREEN="\033[0;32m"
RED="\033[0;31m"
NOCOLOR="\033[0m"

FLATPAK_FILE="${FLATPAK_FILE:-./packages/flatpak.conf}"

validate_file_exists() {
    pkg_file=$1
    if [ ! -f "$pkg_file" ]; then
        echo -e "${RED}The file $pkg_file was not found. Mercer cannot summon what does not exist.${NOCOLOR}"
        exit 1
    fi
}

install_distro_packages() {
    local -n current_pkg_array=$1

    for pkg in "${current_pkg_array[@]}"; do
        if pacman -Qi "$pkg" &>/dev/null; then
            echo "$pkg is already in the collective."
        elif pacman -Si "$pkg" &>/dev/null; then
            echo "Installing pacman package: $pkg"
            sudo pacman -S "$pkg" --noconfirm
        else
            echo "$pkg is not in the official archives. Sending it through the AUR..."
            yay -S "$pkg" --needed --noconfirm
        fi
    done
}

normalize_name() {
    printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cd '[:alnum:]'
}

# Scores catalog rows against the query and emits "id<TAB>name<TAB>score".
# Input columns: name<TAB>application. Higher score wins; ties keep catalog order.
flatpak_match_awk='
{
    id = tolower($2); gsub(/[^a-z0-9]/, "", id)
    nm = tolower($1); gsub(/[^a-z0-9]/, "", nm)
    score = 0
    if (nm == query) score = 4
    else if (nm ~ "^" query) score = 3
    else if (query ~ "^" nm && length(nm) >= 3) score = 2
    else if (length(query) >= 3 && (nm ~ query || id ~ query)) score = 1
    if (score > 0) print $2 "\t" $1 "\t" score
}'

# Resolves a manifest name (e.g. "zen-browser") to a flatpak app ID.
# The appstream search index misses some apps, so the full flathub catalog is the fallback.
resolve_flatpak_id() {
    local query=$1
    local query_norm
    query_norm=$(normalize_name "$query")

    # An empty query must never resolve
    if [[ -z "$query_norm" ]]; then
        return 0
    fi

    # Full flatpak IDs pass straight through
    if [[ "$query" == *.* ]]; then
        printf '%s\n' "$query"
        return 0
    fi

    local catalog
    catalog=$(
        flatpak search --columns=name,application "$query" 2>/dev/null || true
        flatpak remote-ls --app --columns=name,application flathub 2>/dev/null || true
    )

    printf '%s\n' "$catalog" | awk -F'\t' -v query="$query_norm" "$flatpak_match_awk" \
        | sort -s -t$'\t' -k3,3nr | head -n1 | cut -f1
}

# Reads flatpak.conf lines: strips comments, trims whitespace, drops empties.
# Each line is a raw entry (typically pasted straight from flathub).
read_flatpak_entries() {
    sed -e 's/#.*$//' -e 's/^[[:space:]]*//;s/[[:space:]]*$//' "$FLATPAK_FILE" | grep -v '^$'
}

# Accepts pasted flathub commands ("flatpak install flathub com.brave.Browser"),
# plain app names ("brave") or full flatpak IDs ("com.brave.Browser").
parse_flatpak_entry() {
    local entry
    entry=$(printf '%s' "$1" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
    if [[ "$entry" == *flatpak*install* ]]; then
        entry="${entry##* }"
    fi
    printf '%s' "$entry"
}

install_flatpak_apps() {
    if ! command -v flatpak &>/dev/null; then
        echo -e "${RED}flatpak is not installed. The off-world colonies stay closed.${NOCOLOR}"
        return 0
    fi

    if ! flatpak remotes | grep -q "^flathub"; then
        echo "Opening a channel to the off-world colonies (flathub)..."
        flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    fi

    while IFS= read -r raw_entry; do
        local app
        app=$(parse_flatpak_entry "$raw_entry")
        local app_id
        app_id=$(resolve_flatpak_id "$app")
        if [ -z "$app_id" ]; then
            echo -e "${RED}$app failed the Voight-Kampff test: no flatpak match found.${NOCOLOR}"
            continue
        fi
        if flatpak list --app --columns=application 2>/dev/null | grep -qix "$app_id"; then
            echo "$app ($app_id) is already in the collective."
        else
            echo "Ascending $app to the off-world colonies ($app_id)..."
            flatpak install -y flathub "$app_id" \
                || echo -e "${RED}$app could not ascend. Check the manifest entry.${NOCOLOR}"
        fi
    done < <(read_flatpak_entries)
}

parse_curl_name() {
    printf '%s' "${1%%::*}"
}

parse_curl_url() {
    printf '%s' "${1#*::}"
}

install_curl_apps() {
    local bin_dir="$HOME/.local/bin"
    mkdir -p "$bin_dir"

    for entry in "${CURL_APPS[@]}"; do
        local name url
        name=$(parse_curl_name "$entry")
        url=$(parse_curl_url "$entry")
        if [[ -z "$url" || "$name" == "$url" ]]; then
            echo -e "${RED}Malformed curl entry '$entry'. Expected name::url.${NOCOLOR}"
            continue
        fi
        if [ -e "$bin_dir/$name" ]; then
            echo "$name is already in the collective."
        else
            echo "Retrieving $name from the off-world archives..."
            if curl -fsSL "$url" -o "$bin_dir/$name"; then
                chmod +x "$bin_dir/$name"
            else
                echo -e "${RED}Could not retrieve $name from $url.${NOCOLOR}"
                rm -f "$bin_dir/$name"
            fi
        fi
    done
}

install_tpm() {
    local tpm_dir="$HOME/.tmux/plugins/tpm"
    if [ -d "$tpm_dir/.git" ]; then
        echo "tpm is already in the collective."
    else
        echo "Cloning tpm. Extending the tmux continuum..."
        mkdir -p "$HOME/.tmux/plugins"
        git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
    fi
}

main() {
    echo "Void-kampff protocol started..."

    validate_file_exists "./packages/pacman.conf"
    validate_file_exists "$FLATPAK_FILE"
    validate_file_exists "./packages/curl.conf"
    source ./packages/pacman.conf
    source ./packages/curl.conf

    echo -e "${GREEN}Updating system...${NOCOLOR}"
    sudo pacman -Syu --noconfirm

    source ./yay-install.sh

    echo -e "${GREEN}Installing system utilities...${NOCOLOR}"
    install_distro_packages SYSTEM_PKGS

    echo -e "${GREEN}Installing development utilities...${NOCOLOR}"
    install_distro_packages DEV_PKGS

    echo -e "${GREEN}Deploying the Tyrell Corporation interface (Hyprland)...${NOCOLOR}"
    install_distro_packages HYPR_PKGS

    echo -e "${GREEN}Ascending applicants to the off-world colonies (flatpak)...${NOCOLOR}"
    install_flatpak_apps

    echo -e "${GREEN}Retrieving from the off-world archives (curl)...${NOCOLOR}"
    install_curl_apps

    source ./dotfiles/dot.sh

    echo -e "${GREEN}Summoning the electric sheep (oh-my-zsh)...${NOCOLOR}"
    install_ohmyzsh

    echo -e "${GREEN}Assigning the default shell...${NOCOLOR}"
    set_default_shell

    echo -e "${GREEN}Extending the tmux continuum (tpm)...${NOCOLOR}"
    install_tpm

    echo -e "${GREEN}Finished. System is now empathetic.${NOCOLOR}"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
