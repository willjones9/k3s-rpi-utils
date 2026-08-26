#!/bin/bash
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

########################
# k3s-uncordon.sh
#
# This script un-cordons this Kubernetes node if it
# was cordoned as a result of running k3s-drain.sh
########################

MARKER=/var/lib/k3s-drain/cordoned-by-script

# If the marker isn't there, either the node was never cordoned, or it was
# cordoned manually (e.g. for maintenance) rather than by our shutdown
# script - in either case, leave it alone rather than silently undoing
# someone's deliberate cordon.
if [ ! -f "$MARKER" ]; then
    echo "No cordoned-by-script marker found, nothing to do"
    exit 0
fi

export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
KUBECTL=/var/lib/rancher/k3s/data/current/bin/kubectl
NODE=$(hostname)

if [ ! -x "$KUBECTL" ]; then
    KUBECTL=$(command -v kubectl || command -v k3s)
    [ "$(basename "$KUBECTL")" = "k3s" ] && KUBECTL="$KUBECTL kubectl"
fi

# k3s.service being "started" doesn't guarantee the API server is actually
# answering requests yet - poll until it is, rather than racing it.
echo "Waiting for the API server to be ready..."
for _ in $(seq 1 30); do
    if $KUBECTL get node "$NODE" >/dev/null 2>&1; then
        break
    fi
    sleep 2
done

echo "Uncordoning $NODE..."
if $KUBECTL uncordon "$NODE"; then
    rm -f "$MARKER"
else
    echo "Uncordon failed - leaving marker in place so this is retried next boot"
fi
