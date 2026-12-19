-- BINDS

local function update_zoom(zoom)
    zoom = math.max(1, math.min(10, zoom))
    hl.config({
        cursor = {
            zoom_factor = zoom,
            zoom_disable_aa = zoom >= 2.0
        }
    })
end


-- General

hl.bind("SUPER + U", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle_ui.sh"))

hl.bind("SUPER + PRINT", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot_screen.sh"))
hl.bind("SUPER + S", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot_region.sh"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenshot_interactive.sh"))


hl.bind("SUPER + mouse_up", function()
    local current = hl.get_config("cursor.zoom_factor") or 1.0
    update_zoom(math.min(current * 1.2))
end)

hl.bind("SUPER + mouse_down", function()
    local current = hl.get_config("cursor.zoom_factor") or 1.0
    update_zoom(math.max(current / 1.2))
end)

hl.bind("SUPER + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_screen.sh"))
hl.bind("SUPER + SHIFT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/record_region.sh"))

-- Apps

hl.bind("SUPER + C", hl.dsp.exec_cmd("kitty"))
hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("~/.config/hypr/scripts/open_quick_terminal.sh"))
hl.bind("SUPER + Q", hl.dsp.exec_cmd("pkill --exact rofi || hyprctl dispatch 'hl.dsp.window.close()'"))
hl.bind("SUPER + E", hl.dsp.exec_cmd("nautilus -w"))
hl.bind("SUPER + Space", hl.dsp.exec_cmd("pkill --exact rofi || rofi -show drun"))
hl.bind("SUPER + I", hl.dsp.exec_cmd("kitty --app-id=neovim nvim"))
hl.bind("SUPER + B", hl.dsp.exec_cmd("zen-browser"))
hl.bind("SUPER + V", hl.dsp.exec_cmd("pkill clipse-gui || clipse-gui"))
hl.bind("SUPER + Period", hl.dsp.exec_cmd("~/.config/hypr/scripts/unicode_picker.sh"))
hl.bind("SUPER + T", hl.dsp.exec_cmd("~/.config/hypr/scripts/open_btop.sh"))

-- Windows

hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind("SUPER + X", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle_float.sh"))
hl.bind("SUPER + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/toggle_pin.sh"))

hl.bind("SUPER + Left", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + Right", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + Up", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + Down", hl.dsp.focus({ direction = "down" }))
hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + L", hl.dsp.focus({ direction = "right" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }))

hl.bind("SUPER + SHIFT + H", hl.dsp.window.swap({ direction = "l" }))
hl.bind("SUPER + SHIFT + L", hl.dsp.window.swap({ direction = "r" }))
hl.bind("SUPER + SHIFT + K", hl.dsp.window.swap({ direction = "u" }))
hl.bind("SUPER + SHIFT + J", hl.dsp.window.swap({ direction = "d" }))
hl.bind("SUPER + SHIFT + Left", hl.dsp.window.swap({ direction = "l" }))
hl.bind("SUPER + SHIFT + Right", hl.dsp.window.swap({ direction = "r" }))
hl.bind("SUPER + SHIFT + Up", hl.dsp.window.swap({ direction = "u" }))
hl.bind("SUPER + SHIFT + Down", hl.dsp.window.swap({ direction = "d" }))

hl.bind("SUPER + CONTROL + H", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + CONTROL + L", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + CONTROL + K", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind("SUPER + CONTROL + J", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })
hl.bind("SUPER + CONTROL + Left", hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + CONTROL + Right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
hl.bind("SUPER + CONTROL + Up", hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
hl.bind("SUPER + CONTROL + Down", hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })

hl.bind("SUPER + P", hl.dsp.layout("swapsplit"))
hl.bind("SUPER + O", hl.dsp.layout("togglesplit"))

hl.bind("SUPER + mouse:272", hl.dsp.window.drag())
hl.bind("SUPER + mouse:273", hl.dsp.window.resize())
hl.bind("SUPER + mouse:274", hl.dsp.layout("togglesplit"))

-- Workspaces

hl.bind("SUPER + A", hl.dsp.exec_cmd("exec ~/.config/hypr/scripts/bin/switch_workspace left"), { repeating = true })
hl.bind("SUPER + D", hl.dsp.exec_cmd("exec ~/.config/hypr/scripts/bin/switch_workspace right"), { repeating = true })
hl.bind("SUPER + Z", hl.dsp.exec_cmd("exec ~/.config/hypr/scripts/relocate_window.sh"))

hl.bind("SUPER + SHIFT + A", hl.dsp.workspace.move({ monitor = "-1" }))
hl.bind("SUPER + SHIFT + D", hl.dsp.workspace.move({ monitor = "+1" }))

-- Function keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume raise"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume lower"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("swayosd-client --brightness raise"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("swayosd-client --brightness lower --min-brightness 0"), { locked = true, repeating = true })

hl.bind("SUPER + SHIFT + code:201", hl.dsp.exec_cmd("~/.config/hypr/scripts/bin/cursor_control"))
hl.bind("SUPER + SHIFT + code:201", hl.dsp.exec_cmd("pkill -SIGTERM -f ~/.config/hypr/scripts/bin/cursor_control"), { release = true })


-- Gestures

hl.gesture({
    fingers = 2,
    direction = "pinch",
    mods = "SUPER",

    action = {
        start = function(e)
            zoom_at_start = hl.get_config("cursor.zoom_factor") or 1.0
        end,

        update = function(e)
            update_zoom(zoom_at_start * e.scale)
        end
    }
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.gesture({
    fingers = 3,
    direction = "up",
    action = "fullscreen",
})
