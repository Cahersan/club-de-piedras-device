#! /bin/bash
# Sets up the device. Safe to run again after updating the code.
if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
    echo "Don't source this script. Run it with: bash setup.sh"
    return 1
fi

# Stop on any error, and work from the repo folder wherever this is run from.
set -e
cd "$(dirname "${BASH_SOURCE[0]}")"

echo "==> Creating virtualenv in env/ and installing requirements..."
python3 -m venv env
env/bin/python -m pip install -r requirements.txt

echo "==> Installing ALSA config (asound.conf)..."
sudo cp ./service/asound.conf /etc/

echo "==> Installing piedra.sh startup script to /usr/local/bin..."
sudo cp ./service/piedra.sh /usr/local/bin
sudo chmod +x /usr/local/bin/piedra.sh

echo "==> Installing piedra.service systemd unit..."
sudo cp ./service/piedra.service /etc/systemd/system
sudo chmod 640 /etc/systemd/system/piedra.service

echo "==> Reloading systemd daemon..."
sudo systemctl daemon-reload

echo "==> Enabling piedra service (start on boot)..."
sudo systemctl enable piedra

echo "==> Starting piedra service (restarting it if already running)..."
sudo systemctl restart piedra

echo "==> Setup complete. Current service status:"
sudo systemctl status piedra.service --no-pager
