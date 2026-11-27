-- noctalia-macshell: shell switcher for Hyprland (Lua config, Hyprland >= 0.55).
-- Copy to ~/.config/hypr/shell-switch.lua and add   require("shell-switch")   to hyprland.lua (setup.sh does both).
-- Remove any other autostart line for noctalia / macshell-start, this one starts the shell you picked last.
hl.on("hyprland.start", function()
    hl.exec_cmd("sh -c '~/.local/bin/shell-switch --autostart'")
end)
hl.bind("SUPER + CTRL + ALT + N", hl.dsp.exec_cmd("sh -c '~/.local/bin/shell-switch noctalia'"))
hl.bind("SUPER + CTRL + ALT + M", hl.dsp.exec_cmd("sh -c '~/.local/bin/shell-switch macshell'"))
