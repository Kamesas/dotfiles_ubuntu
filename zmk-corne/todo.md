# fix

## HP: Wi-Fi driver errors, maybe also Bluetooth breaks (2026-12-27)

### What happened

- After the Ubuntu install the Corne did not connect by Bluetooth. It still had the old pairing from Windows. Fixed: ADJUST + `Q` (slot 1), ADJUST + `Esc`, then pair again.
- New firmware is on both halves (left bottom key = F13, voice typing).
- After flashing, Bluetooth disconnected and connected every 5 seconds for about a minute. Then it stopped by itself. The reason is not known.
- The Wi-Fi driver writes about 180 errors a minute: `firmware failed to leave lps state`, `failed to send h2c command`. Wi-Fi still works.
- Wi-Fi and Bluetooth are on the same chip (RTL8821CE), so the Bluetooth problem may come from this too. Not proven.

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

If it comes back often, add this line to `config/corne_handwired.conf` and flash both halves. It makes the radio signal stronger:

```ini
CONFIG_BT_CTLR_TX_PWR_PLUS_8=y
```

Docs: https://zmk.dev/docs/troubleshooting/connection-issues
