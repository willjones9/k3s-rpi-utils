#!/bin/bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

########################
# k3s-drain.sh
#
# This script drains this Kubernetes node, runs k3s-killall.sh, and writes a file
# that specifies that it was responsible for the cordoning of this node.
# It also slowly blinks the power and activity LEDs on a Raspberry Pi 5 simultaneously
# (resulting in an orange light) whilst this operation is in progress.
# This script is intended to be run on node shutdown
########################

export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
KUBECTL=/var/lib/rancher/k3s/data/current/bin/kubectl
NODE=$(hostname)
KILLALL=/usr/local/bin/k3s-killall.sh

# Blink the ACT (green) and PWR (red) LEDs together, in sync, for the
# duration of this script - visible proof-of-life since the power button
# kills SSH access immediately and there's otherwise no way to tell whether
# this is still running or has hung.

for LED in /sys/class/leds/ACT /sys/class/leds/PWR; do
    # shellcheck disable=SC2015
    [ -d "$LED" ] && echo none > "$LED/trigger" 2>/dev/null || true
done

blink_leds() {
    local state=0
    while true; do
        if [ "$state" -eq 0 ]; then
            # "on": ACT active-low, so 0 lights it; PWR normal, so 1 lights it
            [ -d /sys/class/leds/ACT ] && echo 0 > /sys/class/leds/ACT/brightness 2>/dev/null
            [ -d /sys/class/leds/PWR ] && echo 1 > /sys/class/leds/PWR/brightness 2>/dev/null
            state=1
        else
            [ -d /sys/class/leds/ACT ] && echo 1 > /sys/class/leds/ACT/brightness 2>/dev/null
            [ -d /sys/class/leds/PWR ] && echo 0 > /sys/class/leds/PWR/brightness 2>/dev/null
            state=0
        fi
        sleep 1
    done
}
blink_leds &
BLINK_PID=$!
trap 'kill "$BLINK_PID" 2>/dev/null || true' EXIT

# Fall back to a plain 'kubectl' on PATH if the versioned path above doesn't exist
if [ ! -x "$KUBECTL" ]; then
    KUBECTL=$(command -v kubectl || command -v k3s)
    [ "$(basename "$KUBECTL")" = "k3s" ] && KUBECTL="$KUBECTL kubectl"
fi

echo "Getting current cordon status..."
NODE_CORDONED=$(kubectl get node "$(hostname)" -o jsonpath='{.spec.unschedulable}')
if [ -z "$NODE_CORDONED" ]; then
  echo "Node not already cordoned, setting uncordon flag"
  mkdir -p /var/lib/k3s-drain
  touch /var/lib/k3s-drain/cordoned-by-script
else
  echo "Node already cordoned, skipping uncordon flag"
fi

echo "Draining node $NODE before shutdown..."
set +e
$KUBECTL drain "$NODE" \
    --ignore-daemonsets \
    --delete-emptydir-data \
    --force \
    --timeout=60s || echo "Drain did not fully complete within timeout, continuing shutdown anyway"
set -e

$KILLALL || echo "k3s-killall.sh reported an error, continuing shutdown anyway"
