# Sway Setup

Sway on Ubuntu, next to GNOME. Pick the session on the GDM login screen
(gear icon: "Sway" or "Ubuntu").

## Status: working — Ubuntu 26.04, Sway 1.11 (2026-09-26)

---

## Install

```bash
sudo apt install sway swaybg swayidle swaylock waybar mako-notifier rofi wlogout \
    grim slurp swappy wlsunset wl-clipboard cliphist libnotify-bin \
    blueman udiskie mate-polkit brightnessctl wireplumber pulseaudio-utils \
    imagemagick jq kitty stow \
    qimgv mpv qtwayland5 qt5-image-formats-plugins wf-recorder fzf zoxide kew python-is-python3 wtype
```

- All programs, also for the terminal: `~/Documents/notes/tech/sway/sway_cheatsheet.md`, the last part.
- WezTerm is not in Ubuntu's repo. Add its apt repo (`apt.fury.io/wez`, steps on
  wezterm.org), then `sudo apt install wezterm`.
- `wl-mirror` is left out. Only the projector "mirror" option in the Displays menu needs it.

Then link the configs:

```bash
cd ~/dotfiles
stow sway swaylock waybar mako rofi kitty wlogout bin
```

Brightness keys need the `video` group (then log out and back in):

```bash
sudo usermod -aG video $USER
```

Lid close: does nothing on power, suspends on battery (the default). With an
external monitor connected it also does nothing (system default):

```bash
sudo mkdir -p /etc/systemd/logind.conf.d
printf '[Login]\nHandleLidSwitchExternalPower=ignore\n' \
    | sudo tee /etc/systemd/logind.conf.d/lid.conf
```

The power button opens the power menu. Without this file it turns the laptop off at once:

```bash
printf '[Login]\nHandlePowerKey=ignore\n' \
    | sudo tee /etc/systemd/logind.conf.d/power-button.conf
```

Both take effect after a reboot.

Wallpapers: put images in `~/Pictures/Wallpapers`, then open Rofi (Alt+u)
and type `wallpaper`.
The images are not in this repo. Copy the folder from another machine. They are from
these GitHub repos: `zhichaoh/catppuccin-wallpapers`, `Apeiros-46B/everforest-walls`,
`AngelJumbo/gruvbox-wallpapers`, `linuxdotexe/nordic-wallpapers`, `rose-pine/wallpapers`,
`tokyo-night/wallpapers`, `orangci/walls`.

Voice typing: Voxtype, hold Caps Lock and speak. The key comes from `kanata`. Set the
microphone volume first (gear menu, Mic): too loud makes bad text.

```bash
v=1.4.3; f=voxtype-$v-linux-x86_64-onnx-avx2
mkdir -p ~/.local/opt/voxtype && cd ~/.local/opt/voxtype
for file in $f $f.gguf-worker SHA256SUMS.txt; do
    curl -fLO https://github.com/peteonrails/voxtype/releases/download/v$v/$file
done
sha256sum -c --ignore-missing SHA256SUMS.txt
chmod +x $f $f.gguf-worker && ln -sfn $PWD/$f ~/.local/bin/voxtype
cd ~/dotfiles && stow --no-folding voxtype kanata
voxtype setup --download --model parakeet-tdt-0.6b-v3-Q8_0.gguf
```

Themes: open Rofi (Alt+u) and type `theme`. The colors are in `theme-menu`. Each theme has
3 wallpapers (`gruvbox-1`, `gruvbox-2`, `gruvbox-3`). Number 1 is set together with the theme.

---

## Differences from the Arch setup

- Wallpaper: `swaybg` instead of `awww` (no Ubuntu package). `wallpaper-menu`
  links the pick to `~/.local/state/wallpaper`, and the sway config loads that link.
- Polkit agent path: `/usr/libexec/polkit-mate-authentication-agent-1`.
- Screenshot (Print): plain `grim` + `slurp` + `swappy`, no `wayfreeze`.
- Dictation removed.

---

## Open items

- [ ] Log into GNOME and check it still works (dropdowns, Rofi, Flameshot).

---

## Notes

- **WezTerm runs under XWayland on Sway.** Version 20240203 crashes on native
  Wayland (`Attempted to dispatch unknown opcode 0 for wl_shm`). So
  `wezterm-dropdown` matches it with `[class=...]`, not `[app_id=...]`.
  Kitty runs native Wayland and uses `[app_id=...]`.
- **Rofi on GNOME needs XWayland.** GNOME has no layer-shell support, so the GNOME
  keybinding forces X11 (see `SETUP-GUIDE.md`). On Sway, plain `rofi -show drun` works.
- **Waybar ignores config changes?** Run `waybar -l info` and look at
  "Using configuration file". If it says `/etc/xdg/waybar/...`, the link in
  `~/.config/waybar` is broken. Fix: `stow -R waybar`.

---

## Rollback

If something breaks in GNOME:
1. Log into GNOME session
2. Check which script changed last: `git log --oneline`
3. Revert with `git revert <commit>`
4. Or restore one file: `git checkout <commit> -- path/to/file`
