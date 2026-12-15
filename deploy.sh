#! /bin/bash
# Copies the code to the Raspberry Pi, restarts the service and follows its log.
# Ctrl+C closes the log; the service keeps running.
# To use another address: PI=carlos@192.168.1.50 ./deploy.sh
set -e
cd "$(dirname "${BASH_SOURCE[0]}")"

PI="${PI:-carlos@clubdepiedras2.local}"

# Skips everything in .gitignore (db.json, env/, audio), so device data is safe.
# Files deleted or renamed here are not removed from the Pi.
rsync -rtv --exclude=.git --exclude-from=.gitignore ./ "$PI:club-de-piedras-device/"

ssh -t "$PI" 'sudo systemctl restart piedra && sudo journalctl -u piedra -f -n 20'
