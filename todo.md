## Sway, tmux, nvim setup

sudo apt install --only-upgrade tmux

### What I would choose

- Terminal: kitty. It shows images inside markdown files and has the cursor animation, and the WezTerm version here is from February 2024.
- Menus: one rule for all. A click outside closes them. (done)
- Voice: Voxtype. It types into any window and works without internet. It may be slow on this CPU, so test it first.

### 1. Terminal

- [ ] consider tmux alternative like Rex or Herbr (what I kow it can show a message when you done or ask me something in the window tha I don't see now)

### 2. Medium

- [ ] something like which key fore tmux and terinal command. At least it could be global popup like my alt+t with main command like grep, find etc... it would wokr like the program for clipboard, I meant I could search selet and past it.
  - One text file with commands and tmux keys, opened in Rofi like the clipboard list (Alt+p). Enter copies the command. No tmux plugin.
- [ ] would be good to make claude code run in some popup by default with Sonnet medium effort I believe for some simple taks. It shoue work similat to how Wezter work but probablu in the 30% (around that) on the right side or maybe left of the screen. When I run it onece it should be opened that allow me to ask Sonnet (would be good to have a choice ot use deepseeck with open code in casse I ran of Claude tokens, very raery but it happens) to add some some in my notes or tell me something from my todo, fix/check some dotfiles/cofigs, explain grammar rule etc.
  - Same kind of script as the drop-down terminals, 35% wide, on the right. Sonnet, medium effort. OpenCode with DeepSeek: later, only if the tokens really run out.
- [ ] Themes. Can my tmux, nvim work in sync with Sway themes?
  - Yes. `theme-menu` already writes colors for kitty and WezTerm. Add tmux and nvim. nvim needs 2 new themes: nord and everforest.
- [ ] tmux is transparent now as well claude code. At leat for tokio night it looks good. What about nvim, can it be transparent as well.
  - Yes. Do it together with the theme sync, because each nvim theme has its own setting for it.
- [ ] brighness button to waybar... need to think maybe it is better to make waybar more cleaner and add button setting add put some thing not really need inside
  - One settings button that opens a Rofi menu: brightness, theme, wallpaper, screens, sound. Then remove what is not needed from the bar.
- [ ] Similar popup or maybe it should be widgets with calender, cpu, ram, ssd on the right side of the screen then turns on/off by keybinding.
  - No widgets: they need one more program running all the time. The calendar is already there (mouse over the clock). Click on CPU or memory opens btop, which also shows the disk.

### 3. Try, then decide

- [ ] add some key that will work like kyebinding for claude code voice. Need to consider if it is better to use that web version of the voice that can fill in any input on my laptop
  - Alt+k already works in Claude Code. For all other windows try Voxtype: it works without internet. Check the speed on this CPU first.
- [ ] something that will allow to me use use nvim kyebinding for Telegram and WhatUp
  - Telegram Web and WhatsApp Web in Chrome with the Vimium extension. No terminal app for WhatsApp: WhatsApp can block the account.

### 4. New ideas

- [ ] A key that copies text from a part of the screen. Good for errors that can't be selected.
- [ ] Warmer screen colors in the evening.
- [ ] Consider to use Pi harness with Haiku for simple task
- [ ] Consider to add one more layer for Kanata that will shift the left bottom raw as I did before (still can't decide waht is better)
- [ ] need to check all Kanata setup according to the new Corne layers
- [ ] nvim on the other laptops, after `git pull`. nvim-next is now the normal nvim. Close nvim, then:
  ```bash
  for d in ~/.local/share ~/.local/state ~/.cache; do rm -rf $d/nvim; mv $d/nvim-next $d/nvim; done
  ln -s nvim ~/.local/share/nvim-next   # the installed tools still use the old path
  ln -sfn ~/dotfiles/nvim ~/.config/nvim && rm ~/.config/nvim-next
  ln -sfn ~/.local/opt/nvim-0.13/bin/nvim ~/.local/bin/nvim
  ```
- [ ] need to clean zsh config, also zsh would be good to have in the terminal-drill
- [ ] I can switch from nvim to claude code in tmux with ctrl+hl but I can't go to claude if I'm in nvim termux, can it be fixed?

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
