# Dotfiles

My personal config files, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Stow makes symlinks from this repo into my home folder, so I edit a file here once and it
works everywhere.

**New here? Start with [SETUP-GUIDE.md](SETUP-GUIDE.md)** — the short, step-by-step setup.

## What's inside

**Stow packages** (linked into home by `./install.sh`):

| Package                                                                  | What it is                                           |
| ------------------------------------------------------------------------ | ---------------------------------------------------- |
| `bash`                                                                   | shell config (`.bashrc`, `.profile`)                 |
| `git`                                                                    | git config (`.gitconfig`, `.gitmessage`)             |
| `tmux`                                                                   | tmux config                                          |
| `wezterm`                                                                | WezTerm terminal                                     |
| `misc`                                                                   | small dotfiles (`.dircolors`)                        |
| `zsh`                                                                    | shell config (`.zshrc`, `.zshenv`)                   |
| `sway`, `swaylock`, `waybar`, `mako`, `rofi`, `wlogout`, `swappy`        | Sway desktop, see [SWAY-SETUP.md](SWAY-SETUP.md)     |
| `bin`                                                                    | scripts in `~/.local/bin` and the Rofi menu entries  |
| `yazi`, `lazygit`, `lazydocker`, `btop`, `flameshot`, `kanata`, `clangd` | optional tools                                       |
| `claude`                                                                 | Claude Code keybindings (`.claude/keybindings.json`) |

**Manual links** (Stow can't manage these — see below):

| Link                                                | What it is                                               |
| --------------------------------------------------- | -------------------------------------------------------- |
| `~/.config/nvim` → `nvim/`                          | Neovim config (whole folder)                             |
| `~/.claude/CLAUDE.md` → `.claude/CLAUDE.md`         | Claude Code rules                                        |
| `~/.claude/settings.json` → `.claude/settings.json` | Claude Code settings, hooks and status line (needs `jq`) |

**Windows** (`windows/`) — the AutoHotkey window manager, the dropdown terminals
and the PowerShell profile that make Windows 11 behave like Sway. Not stowed:
these are copies, moved either way by `sync-windows`. Read
[WINDOWS-SETUP.md](WINDOWS-SETUP.md) first.

**Machine rebuilds** — what to install, beyond the configs:

| Doc                                  | Covers                                                                           |
| ------------------------------------ | -------------------------------------------------------------------------------- |
| [WSL-SETUP.md](WSL-SETUP.md)         | Ubuntu on WSL2: packages, Docker, and the credential files kept out of this repo |
| [WINDOWS-SETUP.md](WINDOWS-SETUP.md) | the Windows half — WezTerm, AutoHotkey, kanata                                   |
| [packages/](packages/)               | package lists for Arch and Ubuntu                                                |

## Install

Everything at once:

```bash
sudo apt install stow
git clone git@github.com:Kamesas/dotfiles_ubuntu.git ~/dotfiles
cd ~/dotfiles
./install.sh          # backs up, stows packages, and creates the manual links
```

One piece at a time:

```bash
./install.sh install bash    # one Stow package (same as: stow bash)
./install.sh links           # just the manual links (nvim, Claude)
./install.sh list            # show all packages
./install.sh status          # show what's linked
```

Full steps and the second-laptop flow are in [SETUP-GUIDE.md](SETUP-GUIDE.md).

## Stow packages vs manual links

- **Stow package** — a folder laid out like home, e.g. `bash/.bashrc` → `~/.bashrc`, or
  `tmux/.config/tmux/...` → `~/.config/tmux/...`. `stow bash` makes the links.
- **Manual link** — something Stow can't manage cleanly:
  - `nvim/` is a flat folder, so it's linked as one whole dir to `~/.config/nvim`.
  - `CLAUDE.md` must sit inside `~/.claude/` next to private files, so we link just that file.

  `./install.sh links` (also part of `./install.sh`) creates these.

## Edit and save

Edit any file in `~/dotfiles/`. The change is live right away (symlinks).

```bash
cd ~/dotfiles
git add -A
git commit -m "Update configs"
git push
```

## Backup

`install.sh` makes a backup before it runs. You can also do it by hand:

```bash
./backup.sh create            # make a backup
./backup.sh list              # list backups
./backup.sh restore <name>    # restore one
```

Backups live in `~/.dotfiles-backups/`.

## If something breaks

- **Stow says "conflict"** — a real file is in the way:
  ```bash
  ./backup.sh create && rm ~/.bashrc && stow bash
  ```
- **A change is not showing** — check and re-link:
  ```bash
  ls -la ~/.bashrc      # should point into ~/dotfiles
  stow -R bash
  ```
- **A manual link is missing** — `./install.sh links`
- **Undo all Stow links** — `./install.sh uninstall`

## Add a new config

```bash
cd ~/dotfiles
mkdir -p newapp/.config/newapp
cp ~/.config/newapp/config newapp/.config/newapp/
stow newapp
git add newapp && git commit -m "Add newapp config" && git push
```

#### For cluade delete after read

Written 2026-12-26 on the HP (WSL). You now run on the Dell (Latitude E6540, i5-4300M, 8 GB,
Ubuntu 26.04, Sway). Do the steps in order. At the end, delete this whole section, commit and push.

**What changed today, tested only in a headless Sway on the HP**
- 7 keys removed (`Alt+n/m/a/s/d/o/y`). Kept: `Alt+u/t/w/f/p`. The menus are now Rofi entries:
  `bin/.local/share/applications/sway-*.desktop`.
- Waybar: search button opens Rofi. Click on network and battery, right-click on volume.
- Rofi: one click chooses. Sway: three-finger swipe changes the workspace.
- `theme-menu`: 6 themes. It writes colors to `~/.local/state/theme`. Sway, Waybar, Rofi, mako,
  `kitty/dropdown.conf` and `wezterm/dropdown.lua` read them.
- Deleted: `hyprland`, `fish`, `ulauncher`, `vscode`, `nvim-vscode`, `migrate-to-stow.sh`, 3 autostart files.

**1. Link the new files BEFORE any Sway reload or logout**
- The Sway config runs `~/.local/bin/theme-menu --sway-config`. It creates the default theme.
  Without that script, Waybar and mako do not start.
- First look: `ls -ld ~/.local ~/.local/bin ~/.local/share/applications`. `~/.local` may be a real
  folder or one link into `bin/.local`. Do a dry run: `stow -n -v -R bin sway waybar rofi mako kitty wezterm`.
- If `~/.local` is one link into the repo, the new files are already there. Do not let Stow split it.
- Then stow for real, run `~/.local/bin/theme-menu --sway-config`, and check that
  `~/.local/state/theme/waybar.css` exists. `sway --validate`, then `swaymsg reload`.
- Remove dead links left by the deleted folders (`~/.config/fish`, `ulauncher`, `autostart`).
  Only links that point into `~/dotfiles`. Show Alex real files first.

**2. Fix SSH.** From the HP: ping works, TCP port 22 opens, but no SSH banner comes, even after 40 s.
Same from Windows ssh. Check `systemctl status ssh ssh.socket`, `systemctl list-jobs`,
`journalctl -u ssh -b`. Alex types the `sudo` password.

**3. Test with Alex, one thing at a time**
- Every Rofi entry, one-click choice, each Waybar button, the swipe (this touchpad may not support 3 fingers).
- Each theme. WezTerm colors were never tested, only the syntax. Take screenshots with `grim`.
- The known weak places:
  - `sink-menu` has a fixed sound card, `pci-0000_00_1f.3`. Compare with `pactl list short cards`.
    It should find the card by itself. The HP will need this too.
  - `battery-menu` needs TLP and `/usr/local/bin/battery-charge-profile` and `power-mode`. They are
    not in this repo. If they are missing here, tell Alex and suggest what to do.
  - `idle-suspend-on-battery` reads `/sys/class/power_supply/AC/online`. Check the name.

**4. Performance.** `systemd-analyze blame`, memory and CPU when idle, start time of kitty and
WezTerm, what the scripts cost (Waybar polls `mic-status`, `mem-status`, `notification-indicator`
every 5 s). Measure first, then suggest.

**5. Wallpapers.** One picture per theme in `~/Pictures/Wallpapers`, named like the theme
(`gruvbox.jpg`), so `theme-menu` sets it. Do not clone the repos, they are large. Download single files:
`zhichaoh/catppuccin-wallpapers`, `linuxdotexe/nordic-wallpapers`, `rose-pine/wallpapers`,
`tokyo-night/wallpapers`. `AngelJumbo/gruvbox-wallpapers` and `Apeiros-46B/everforest-walls` have
no license: fine at home, never put them in this repo.

**What Alex wants**
- Fewer keys to remember. Rofi and the mouse when he is tired. A desktop that looks good.
- My advice so far: stay on Ubuntu + Sway, zsh, and kitty as the main terminal in Sway. He has not
  decided about kitty. No new programs unless they replace something.
- Ask him about a short header comment for `theme-menu`: the other scripts have one, this one does not.

**Later, not on the Dell:** the HP moves from Windows to Ubuntu 26.04. The plan is in
`D:\CLAUDE-START-HERE.md` on the HP. The backup from 2026-12-22 is too old. Make a new one before the install.
