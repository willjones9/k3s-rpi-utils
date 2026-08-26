#!/bin/bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

########################
# clean-shutdown
#
# This installs the clean-shutdown utility, which will
# gracefully terminate Kubernetes workloads running on
# its host node in response to a system shutdown, and
# un-cordon the node upon restart
########################

echo "Installing k3s-clean-shutdown"

K3S_UTILS_DIR=/usr/local/bin/k3s-clean-shutdown
SYSTEMD_CONFIG_DIR=/etc/systemd/system

mkdir -p $K3S_UTILS_DIR

echo "Installing utility scripts"
# Install utility scripts
cp ./k3s-drain.sh $K3S_UTILS_DIR/k3s-drain.sh
cp ./k3s-uncordon.sh $K3S_UTILS_DIR/k3s-uncordon.sh

echo "Installing node shutdown handler"
# Install node shutdown handler
cp ./k3s-node-shutdown.service $SYSTEMD_CONFIG_DIR/k3s-node-shutdown.service

echo "Installing un-cordon boot handler"
# Install override to un-cordon auto-cordoned node on boot
systemctl edit --drop-in=k3s-uncordon.conf k3s.service --stdin < ./k3s-uncordon.conf

echo "Reloading systemd"
# Reload systemd
systemctl daemon-reload
systemctl start k3s-node-shutdown.service
systemctl enable k3s-node-shutdown.service

echo "Done"
