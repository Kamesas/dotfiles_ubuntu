## Sway, tmux, nvim setup

### What I would choose

- Terminal: kitty. It shows images inside markdown files and has the cursor animation, and the WezTerm version here is from February 2024.
- Menus: one rule for all. A click outside closes them. (done)

### 1. Terminal

- [x] Go through all key combinations: Sway, tmux, nvim. Look for keys that do two things, and keys I never use.

### 2. Medium

- [x] Make the laptop easy to use with a mouse, also for my daughter. The gear menu in the bar is done: big icons for files, Chrome, all apps, volume, microphone, brightness, Wi-Fi, wallpaper, theme, displays, sound output.
- [x] Popups from the bar: click on the clock opens a calendar, click on CPU or memory opens `btop` (also shows the disk)

### 3. Try, then decide

- [ ] Voice typing works on the laptop keyboard: hold Caps Lock (Voxtype). Still to do: flash the Corne (left bottom key = voice, already in `zmk-corne`, branch `main`), and the same setup on the HP (steps in SWAY-SETUP.md).

### 4. New ideas

- [ ] Battery menu on the HP. Now a click on the battery shows only "Needs TLP". The HP has no charge limit in Linux, and it has only 2 power modes: `balanced` and `power-saver` (`powerprofilesctl`, already installed, no sudo). To do:
  - Change `battery-menu`: show the 2 power modes when TLP is missing. Keep the charge part only for a laptop with TLP. Do not install TLP on the HP.
  - Look in the HP BIOS (F10 at start) for a battery care setting. Some HP laptops can stop charging at 80% there.
- [ ] Later: a key that copies text from a part of the screen, like a screenshot but you get text. Good for errors and pictures. Needs `tesseract-ocr tesseract-ocr-ukr`; idea for the key: `Super+Shift+t`.
- [x] Warmer screen colors in the evening (gear menu, Night light: 19:00 to 7:00).
- [ ] Consider to use Pi harness with Haiku for simple task
- [ ] Laptop keyboard: Z X C V are moved one key left (Z on Shift), like on the Corne. Try it until about 2027-01-03, then keep it or move them back.
- [x] need to check all Kanata setup according to the new Corne layers
- [ ] nvim on the other laptops (the HP is done), after `git pull`. nvim-next is now the normal nvim. Close nvim, then:
  ```bash
  for d in ~/.local/share ~/.local/state ~/.cache; do rm -rf $d/nvim; mv $d/nvim-next $d/nvim; done
  ln -s nvim ~/.local/share/nvim-next   # the installed tools still use the old path
  ln -sfn ~/dotfiles/nvim ~/.config/nvim && rm ~/.config/nvim-next
  ln -sfn ~/.local/opt/nvim-0.13/bin/nvim ~/.local/bin/nvim
  ```
- [ ] look at how btop works in general
- [ ] add zsh to the terminal-drill (the zsh config is clean now)

### Done

- [x] cmdline flash - I see ti evry time in nvim-next when use alt+arrows to move selected text
- [x] nvim left sidebar leader+e need to try to use as popup in the center
- [x] popus from waybar wold be good to close when I click somewhere outside them
- [x] I want to have only new wallpapers that were added today for themes. Then I want to add 3 walpaper for each of my Theme. I want them to name like for instance TokioNight-1 that will allow me to understan which one supposed to be used with which theme
- [x] Check image preview in nvim and yazi, it stopped working on wsl and I hope it will work in ubuntu sway
- [x] Need to decide what to use Wezterm, Kitty or something else (kitty, on Alt+w)
- [x] kitty cursor animation
- [x] would be very good to have some keybinding that will toggle tranparency, probably sometime I need it while sharing my screen or recording video. (Super+Shift+o)
- [x] A convenient viewer for photos and videos (qimgv, Enter in yazi)
- [x] Claude Code popups when it is done or asks something in a window I don't see
- [x] video record of my screen (Super+Shift+r)
- [x] zoxide and fuzzy finder: keys work in the terminal and yazi, tasks are in /terminal-drill
- [x] A backup with DeepSeek: `claude-deepseek` (needs `DEEPSEEK_API_KEY` in `~/.secrets.zsh`)
- [x] Screen recording with voice (Super+Shift+v)
- [x] nvim-next (version 13) are already tested so it can be moved to nvim and the old version can be removed (done on the Dell)
- [x] Audio player in the terminal: `kew`, 12 tracks for work in `~/Music/Focus`
