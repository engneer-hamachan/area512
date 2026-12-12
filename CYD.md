# AREA512 on CYD/ES3C28P

> [!WARNING]
> CYD/ES3C28P support is still under development. Expect missing features and
> changes between releases.

## Supported Boards

| Board | Panel | Firmware |
| --- | --- | --- |
| ES3C28P | ILI9341 | `firmware/Area512ES3C28P.bin` |
| ESP32-2432S028R | ILI9341 | `firmware/Area5122432S028R.bin` |
| ESP32-2432S028Rv2 | ILI9341 with inverted colors | `firmware/Area5122432S028Rv2.bin` |
| ESP32-2432S028Rv3 | ST7789 | `firmware/Area5122432S028Rv3.bin` |

> [!NOTE]
> The ESP32-2432S028R and ESP32-2432S028Rv2 firmware has not been tested on
> real hardware yet. If you flash either one and get it working, I would be
> happy to hear about it in an [issue](https://github.com/engneer-hamachan/area512/issues).

## Install

Install esptool and flash the firmware for your board:

```sh
pip install esptool

# ES3C28P
esptool.py -c esp32s3 -b 460800 write_flash --flash_mode dio --flash_size 8MB --flash_freq 80m 0x0 firmware/Area512ES3C28P.bin

# ESP32-2432S028R
esptool.py -c esp32 -b 460800 write_flash --flash_mode dio --flash_size 4MB --flash_freq 40m 0x0 firmware/Area5122432S028R.bin

# ESP32-2432S028Rv2
esptool.py -c esp32 -b 460800 write_flash --flash_mode dio --flash_size 4MB --flash_freq 40m 0x0 firmware/Area5122432S028Rv2.bin

# ESP32-2432S028Rv3
esptool.py -c esp32 -b 460800 write_flash --flash_mode dio --flash_size 4MB --flash_freq 40m 0x0 firmware/Area5122432S028Rv3.bin
```

Insert a FAT32-formatted microSD card before powering on. On first boot,
AREA512 copies the preinstalled files to `Area512_data/` on the card.

## Touch Calibration

Run the calibration once after installing:

1. Tap `TRM` in the bar at the bottom of the file list to open the terminal.
2. Type `touch-setting` on the on-screen keyboard and tap `Enter`.
   `-` is on the `123` layer.

### Step 1/2: Position

A cross appears in each of the four corners, one at a time. Press and hold
the center of each cross, then release.

If no cross is pressed for 20 seconds, the screen shows
`Calibration stopped. Nothing was changed` and the setting ends.

### Step 2/2: Drag / Swipe

The new calibration is already applied on this screen. Tap `-` / `+` to change
each distance in steps of 2px:

| Setting | Meaning |
| --- | --- |
| Drag start | How far a finger moves before a touch becomes a drag |
| Drag axis | How far a drag moves before it is treated as vertical or horizontal |
| Swipe | How far a horizontal drag moves before it counts as a swipe |

Tap, drag, or swipe inside the `Try here` box to see which gesture is
recognized.

- `SAVE`: keep the calibration and the distances, and write them to
  `etc/touch` on the microSD card.
- `CANCEL`: restore the previous calibration and distances.

The settings in `etc/touch` are loaded at every boot. `fullupdate` does not
overwrite them.

## Building from Source

See [Building for Contributors](README.md#building-for-contributors).
