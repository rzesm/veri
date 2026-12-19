#!/usr/bin/env bash

output=$(hyprctl activewindow -j)
is_floating=$(printf '%s' "$output" | jq -r '.floating // "false"')

if [ "$is_floating" = "true" ]; then
    hyprctl dispatch 'hl.dsp.window.float({ action = "unset" })'
else
    hyprctl dispatch 'hl.dsp.window.float({ action = "set" })'
    hyprctl dispatch 'hl.dsp.window.pin({ action = "set" })'
    hyprctl dispatch 'hl.dsp.window.resize({ x = 800, y = 600 })'
    hyprctl dispatch 'hl.dsp.window.center()'
fi

