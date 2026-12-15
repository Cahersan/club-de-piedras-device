#! /bin/bash
# Copies the code to the Raspberry Pi and restarts the service.
# To also follow the log: ./deploy.sh --logs
# Ctrl+C closes the log; the service keeps running.
# To use another address: PI=carlos@192.168.1.50 ./deploy.sh
set -e

case "${1:-}" in
    ""|--logs) ;;
    *) echo "Usage: $0 [--logs]" >&2; exit 1 ;;
esac

cd "$(dirname "${BASH_SOURCE[0]}")"

PI="${PI:-carlos@clubdepiedras2.local}"

# Skips everything in .gitignore (db.json, env/, audio), so device data is safe.
# Files deleted or renamed here are not removed from the Pi.
rsync -rtv --exclude=.git --exclude-from=.gitignore ./ "$PI:club-de-piedras-device/"

ssh -t "$PI" 'sudo systemctl restart piedra'
echo "Deployed. The service is restarting on the Pi."

if [ "${1:-}" = "--logs" ]; then
    ssh -t "$PI" 'sudo journalctl -u piedra -f -n 20'
fi
