#!/bin/bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

echo "Uninstalling k3s-clean-shutdown"

K3S_UTILS_DIR=/usr/local/bin/k3s-clean-shutdown
SYSTEMD_CONFIG_DIR=/etc/systemd/system

echo "Disabling shutdown handler"
systemctl disable k3s-node-shutdown.service

echo "Removing shutdown handler"
# Remove shutdown handler
rm $SYSTEMD_CONFIG_DIR/k3s-node-shutdown.service

echo "Removing uncordon boot handler"
# Remove automatic uncordon override
rm $SYSTEMD_CONFIG_DIR/k3s.service.d/k3s-uncordon.conf

echo "Removing utility scripts"
# Remove utility scripts
rm -rf $K3S_UTILS_DIR

echo "Reloading systemd"
# Reload systemd
systemctl daemon-reload

echo "Done"
