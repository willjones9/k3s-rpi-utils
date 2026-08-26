#!/bin/bash
# SPDX-License-Identifier: Apache-2.0

########################
# clean-shutdown
#
# This downloads and installs the clean-shutdown utility,
# which will gracefully terminate Kubernetes workloads
# running on its host node in response to a system shutdown,
# and un-cordon the node upon restart
#
# One-line download and install:
# curl https://raw.githubusercontent.com/willjones9/k3s-rpi-utils/main/clean-shutdown/install.sh | sudo /bin/bash
#
########################

set -euo pipefail
DOWNLOAD=1

usage() {
  cat <<EOF
  Clean Shutdown for k3s

  Downloads and installs the clean-shutdown utility, which will gracefully terminate Kubernetes workloads
  running on its host node in response to a system shutdown, and un-cordon the node upon restart

  Usage: $0

      [ -h | --help ]           Show this usage information
      [ -n | --skip-download ]  Skip the download and run the installer from the current directory.
                                Useful for if you've cloned the git repository and wish to install from source
EOF
}

args=$(getopt -o "hn" -l "help,skip-download" -- "$@") || exit

eval "set -- ${args}"
while true; do
    case "${1}" in
        (-h | --help)
          usage
          exit
        ;;
        (-n | --skip-download)
            DOWNLOAD=0
            shift
        ;;
        (--)
            shift
            break
        ;;
        (*)
            exit 1    # error
        ;;
    esac
done

if [ $DOWNLOAD -eq 1 ]; then
  echo "Downloading and installing k3s-clean-shutdown"

  # Repository source
  REPOSITORY="https://raw.githubusercontent.com/willjones9/k3s-rpi-utils/main/clean-shutdown"
  # File list
  FILES="k3s-drain.sh k3s-uncordon.sh k3s-node-shutdown.service k3s-uncordon.conf"
  # Download location
  TMP_DIR=$(mktemp -d)
  initialPwd=$PWD
  readonly REPOSITORY FILES TMP_DIR initialPwd

  # Clean up temporary files on exit
  # shellcheck disable=SC2064
  trap "{ echo 'Cleaning up'; cd $initialPwd; rm -rf $TMP_DIR &>/dev/null; }" SIGINT SIGTERM EXIT
  cd "$TMP_DIR"

  for file in $FILES; do
    filePath="$REPOSITORY/$file"
    echo "Downloading $filePath"
    http_response_code=$(curl -w "%{http_code}" -Ls "$filePath" -o "$file")
    if [ "$http_response_code" -ne 200 ]; then
      echo "curl failed. http code $http_response_code"
      exit 1
    fi
    # Mark shell scripts as executable
    if [[ $file == *.sh ]]; then
      chmod +x "$file"
    fi
  done

  echo "Download complete. Starting installation"
else
  echo "Installing k3s-clean-shutdown"
fi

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
