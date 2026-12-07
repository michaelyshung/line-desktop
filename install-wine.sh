#!/usr/bin/env bash
# Install WineHQ stable (+ winetricks, icoutils) on Ubuntu/Mint. Needs sudo.
set -euo pipefail

codename="$(. /etc/os-release; echo "${UBUNTU_CODENAME:-${VERSION_CODENAME:-}}")"
[[ -n "$codename" ]] || { echo "Could not detect the Ubuntu codename." >&2; exit 1; }
echo "==> Ubuntu base: $codename"

sudo dpkg --add-architecture i386
sudo mkdir -pm755 /etc/apt/keyrings
curl -fsSL https://dl.winehq.org/wine-builds/winehq.key \
  | sudo gpg --dearmor --yes -o /etc/apt/keyrings/winehq-archive.key
sudo curl -fsSL -o "/etc/apt/sources.list.d/winehq-$codename.sources" \
  "https://dl.winehq.org/wine-builds/ubuntu/dists/$codename/winehq-$codename.sources"

sudo apt-get update
sudo apt-get install -y --install-recommends winehq-stable winetricks icoutils osslsigncode

echo
wine --version
echo "==> Wine installed. Next: ./line-desktop setup"
