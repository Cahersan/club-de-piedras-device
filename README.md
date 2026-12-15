# Club de Piedras: device

Code for the Raspberry Pi inside the stone. A sensor starts and stops a guided meditation, and a row of lights shows progress through the week.

The web app lives in a separate repo, `club-de-piedras-webapp`.

## How it behaves

- There is one audio per day, seven per week. A day counts as done when a session of at least 5 minutes ends.
- At midnight it moves on to the next day. It stays on day 1 until that day is done.
- Each day has a light:

| Colour | Meaning |
|---|---|
| Yellow | Today, not done yet |
| Blue | Meditation playing |
| Green | Done |
| Off | Missed, or still to come |

- The volume buttons only work while a meditation is playing. The volume is remembered.

## Connect to the Pi

The Pi must be on the same network as your laptop.

```bash
ssh carlos@clubdepiedras2.local
```

**From a new laptop**, install your SSH key once. It asks for the Pi's password:

```bash
ssh-copy-id carlos@clubdepiedras2.local
```

**If your key has a passphrase**, run `ssh-add` once per login session so you aren't asked every time.

**If the name isn't found**, look up the Pi's IP address in your router's device list and use that instead: `ssh carlos@<ip-address>`.

## Development flow

Edit and use Git on the laptop. The Pi only receives copies.

1. Create a branch and make your changes.
2. Try them on the Pi. There is no need to commit first:
   ```bash
   ./deploy.sh
   ```
   This copies the code, restarts the service and gives you the terminal back. To watch the log as it starts, use `./deploy.sh --logs`; Ctrl+C closes the log and the service keeps running.
3. When it works, commit, push and open a pull request.
4. After merging, put the final version on the Pi:
   ```bash
   git switch main
   git pull
   ./deploy.sh
   ```

Good to know:

- **Restarting stops any meditation that is playing.**
- **Device data is safe.** `deploy.sh` skips everything in `.gitignore`: `db.json`, `env/` and the audio.
- **Deleted or renamed files stay on the Pi.** Remove them there by hand.
- **After changing `requirements.txt` or anything in `service/`**, deploy and then run the setup again:
  ```bash
  ssh -t carlos@clubdepiedras2.local 'cd ~/club-de-piedras-device && bash setup.sh'
  ```
- **To deploy to another address**: `PI=carlos@<ip-address> ./deploy.sh`

## Check on the service

Run these on the Pi:

```bash
systemctl status piedra             # is it running?
sudo journalctl -u piedra -f        # follow the log
sudo systemctl restart piedra       # restart it
```

A healthy start ends with `ready!` in the log. If the program crashes, it restarts after 10 seconds.

## Set up a new Pi

> Written from the configuration of the current Pi. These steps have not been tried from start to finish on a blank one.

The current device is a Raspberry Pi Zero W running Raspbian 13 (trixie).

1. Install Raspberry Pi OS with SSH and Wi-Fi enabled. The user must be called `carlos`, because `service/piedra.sh` uses that home folder.
2. Install the system packages on the Pi:
   ```bash
   sudo apt install python3-venv rsync libsdl2-2.0-0 libsdl2-mixer-2.0-0
   ```
3. Turn on SPI (for the lights) and the sound card in `/boot/firmware/config.txt`, then reboot:
   ```
   dtparam=spi=on
   dtoverlay=hifiberry-dac
   dtoverlay=i2s-mmap
   ```
   Also comment out `dtparam=audio=on` if it is there.
4. From the laptop, copy the code. The restart at the end fails this first time, because the service isn't installed yet:
   ```bash
   PI=carlos@<new-pi> ./deploy.sh
   ```
5. Copy the audio, which is too large for Git, from wherever you keep it:
   ```bash
   rsync -rtv <path-to>/audios_cdp/mp3 carlos@<new-pi>:club-de-piedras-device/audios_cdp/
   ```
   The expected file names are listed in `Player` in `classes.py`.
6. Install and start everything. This takes about 5 minutes on a Pi Zero W:
   ```bash
   ssh -t carlos@<new-pi> 'cd ~/club-de-piedras-device && bash setup.sh'
   ```

## Hardware

| Part | Connection |
|---|---|
| Sensor | GPIO 5 |
| Volume up button | GPIO 23 |
| Volume down button | GPIO 24 |
| NeoPixel lights (8) | GPIO 10 (SPI) |
| Sound card | HiFiBerry DAC compatible |

## Files

| File | What it does |
|---|---|
| `main.py` | Starts the program, connects the sensor and buttons, schedules the midnight change |
| `classes.py` | Lights, audio player and meditation logic |
| `data_structures.py` | Shape of the day and session records |
| `service/` | Startup script, systemd service and sound configuration |
| `setup.sh` | Run on the Pi: installs libraries and the service |
| `deploy.sh` | Run on the laptop: copies the code to the Pi |
| `db.json` | Created on the Pi: progress, sessions and volume. Not in Git |
