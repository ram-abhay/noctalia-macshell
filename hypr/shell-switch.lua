-- noctalia-macshell: shell switcher for Hyprland (Lua config, Hyprland >= 0.55).
-- Linked to ~/.config/hypr/shell-switch.lua by setup.sh; load it with   require("shell-switch")   in hyprland.lua.
-- Remove any other autostart line for noctalia / macshell-start: this one starts the shell picked last for Hyprland
-- (MacShell by default; `shell-switch noctalia` switches and is remembered).
hl.on("hyprland.start", function()
    hl.exec_cmd("sh -c '~/.local/bin/shell-switch --autostart'")
end)
hl.bind("SUPER + CTRL + ALT + N", hl.dsp.exec_cmd("sh -c '~/.local/bin/shell-switch noctalia'"), { description = "Shell: switch to Noctalia" })
hl.bind("SUPER + CTRL + ALT + M", hl.dsp.exec_cmd("sh -c '~/.local/bin/shell-switch macshell'"), { description = "Shell: switch to MacShell" })

-- MacShell's layers (from upstream's README): blur behind the visible parts only (ignore_alpha), no slide animation.
hl.layer_rule({ name = "macdock",  match = { namespace = "macdock" },  blur = true, ignore_alpha = 0.2,  no_anim = true })
hl.layer_rule({ name = "macspot",  match = { namespace = "macspot" },  blur = true, ignore_alpha = 0.05, no_anim = true })
hl.layer_rule({ name = "macbarbg", match = { namespace = "macbarbg" }, blur = true, ignore_alpha = 0.05, no_anim = true })
hl.layer_rule({ name = "macshot",  match = { namespace = "macshot" },  no_anim = true })
-- Noctalia's layers, when you switch to it
hl.layer_rule({ name = "noctalia", match = { namespace = "^noctalia-(bar|dock|panel|notification|osd)" }, blur = true, ignore_alpha = 0.1 })
