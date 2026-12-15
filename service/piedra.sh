#! /bin/bash
# Stop on any error, so systemd sees the failure and restarts the service.
set -e

echo "piedra.service: ## Starting ##" | systemd-cat -p info

cd /home/carlos/club-de-piedras-device/
# The virtualenv lives next to the repo, not inside it.
source ../env/bin/activate
# exec passes the exit code and signals straight through to systemd;
# -u makes print() output show up in the journal immediately.
exec python -u main.py
