# fix

## HP: the Corne keeps dropping on Bluetooth (2026-12-27)

The problem is in the HP: its Bluetooth chip (Realtek RTL8821CE) or the Linux driver. The Corne is fine.

After a reconnect, the Corne often goes silent in the first second. After 4 seconds the laptop ends the connection and tries again. This can repeat for many minutes. When a connection stays, it is usually stable.

To do:

- [x] Flash both halves with sleep mode off. Fewer wake-ups = fewer reconnects. Turn the battery switches off for the night.
- [ ] Check it: no typing for 20 minutes, then press a key. It should type right away.
- [x] Turn the Wi-Fi fix on again. It works after the next restart. It was off for a test:
  ```bash
  sudo mv /etc/modprobe.d/rtw88.conf.off /etc/modprobe.d/rtw88.conf
  ```
- [ ] Buy a USB Bluetooth adapter, like the TP-Link UB500. It worked with the HP and the Corne in April 2026. Pair the Corne with it on a free slot.
- [ ] Count the drops with the adapter: `bash ~/corne-drop-test.sh check`. Then delete that file and `/root/corne-bluetooth-info.bak`.

Tests (drops / reconnects):

- Phone: 0 / 3
- HP, normal: 4 / 6
- HP, connection timing 11.25 ms: 4 / 6
- HP, Wi-Fi off: 5 / 6
- HP, right half off: 6 / 6
- HP, without the Wi-Fi fix: 5 / 6
- HP, chip power saving off (`btusb enable_autosuspend=0`): 4 / 6

Also not the cause:

- Latency 30: with latency 0 the Corne went silent too.
- 2M mode: the HP chip does not support it, so `CONFIG_BT_CTLR_PHY_2M=n` does not help.
- Sleep mode: it only adds more reconnects.

## HP: Wi-Fi driver errors (2026-12-27)

### What happened

- After the Ubuntu install the Corne did not connect by Bluetooth. It still had the old pairing from Windows. Fixed: ADJUST + `Q` (slot 1), ADJUST + `Esc`, then pair again.
- New firmware is on both halves (left bottom key = F13, voice typing).
- After flashing, Bluetooth disconnected and connected every 5 seconds for about a minute. Then it stopped by itself. See the section above.
- The Wi-Fi driver writes about 180 errors a minute: `firmware failed to leave lps state`, `failed to send h2c command`. Wi-Fi still works.
- Wi-Fi and Bluetooth are on the same chip (RTL8821CE), but these errors do not cause the Bluetooth drops.

### The fix

The chip has a known problem with deep power saving. Turn it off:

- [x] Create the setting file:
  ```bash
  echo 'options rtw88_core disable_lps_deep=Y' | sudo tee /etc/modprobe.d/rtw88.conf
  ```
  The first try did not work: the copied command was cut, so the file was named `r…`. Linux reads only `.conf` files. Renamed.
- [x] Unplug the Corne USB cable and restart the laptop.
- [x] After the restart, check that the setting is on. It must show `Y`:
  ```bash
  cat /sys/module/rtw88_core/parameters/disable_lps_deep
  ```
- [x] Wait a few minutes, then count the errors. It should show `0`:
  ```bash
  journalctl -k -b --no-pager | grep -c 'rtw88.*failed to'
  ```
- [x] Check that the Corne connects by itself after the restart, without the USB cable.

If the errors are still there, turn off ASPM too (it uses more battery), then restart:

```bash
echo 'options rtw88_pci disable_aspm=Y' | sudo tee -a /etc/modprobe.d/rtw88.conf
```

To undo everything: `sudo rm /etc/modprobe.d/rtw88.conf`, then restart.

Links:

- https://lkml.iu.edu/2603.1/02883.html (the same chip, the laptop froze)
- https://lkml.iu.edu/2604.2/05161.html (Linux fix for one HP model)

## Corne: right-half keys come late (2026-12-27)

Letters came in the wrong order (`the` → `teh`). Keys from the right half reached the left half late.

Fixed: turned the battery off and on.

If it comes back often, add this line to `config/corne_handwired.conf` and flash both halves. It makes the radio signal stronger. Test it well: an old note from January says it caused false key presses.

```ini
CONFIG_BT_CTLR_TX_PWR_PLUS_8=y
```

Docs: https://zmk.dev/docs/troubleshooting/connection-issues
