#!/usr/bin/env bash
set -euo pipefail

mkdir -p ~/.local/share/veri/hyprland-plugins
cd ~/.local/share/veri/hyprland-plugins || exit 1

rm -rf hyprexpo
git clone https://github.com/sandwichfarm/hyprexpo.git
make -C hyprexpo -j"$(nproc)"