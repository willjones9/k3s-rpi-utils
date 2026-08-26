# Clean Shutdown

This utility installs a systemd service that ensures a clean shutdown of the Kubernetes workloads in response to a system shutdown, performing the following actions
* If the node isn't cordoned, writes an `un-cordon` flag to the filesystem
* Runs `kubectl drain` against the current node and waits 60 seconds
* Runs `k3s-killall.sh`
* Slowly blinks the Power and Activity lights simultaneously (for an orange light, tested on Raspberry Pi 5 only)

It also installs an override to run a script on k3s start. This script:
* Checks for the `un-cordon` flag written by the shutdown procedure
* If found, un-cordons the node to allow workloads to resume automatically