#!/bin/bash
clear

# Capture the actual absolute path when the script starts
SCRIPT_PATH="$(realpath "$0")"
# Cleanup script safely
cleanup() {
  sudo rm -f -- "$SCRIPT_PATH"
}
trap cleanup EXIT

cat << "EOF"
__        __   _     _  __           ___  ____  
\ \      / /__| |__ | |/ /___ _   _ / _ \/ ___| 
 \ \ /\ / / _ \ '_ \| ' // _ \ | | | | | \___ \ 
  \ V  V /  __/ |_) | . \  __/ |_| | |_| |___) |
   \_/\_/ \___|_.__/|_|\_\___|\__, |\___/|____/ 
                              |___/             

----- WebKeyOS Terminal Linux Web  -----
EOF

echo ""

read -p "Install Terminal Linux Web, ¿do you want to continue? (y/n) " agree

if [[ $agree != "y" ]]; then
  echo "Starting preparations for WebKeyOS Core."
  exit 1
fi

set -e

# Use sudo only if we are not root
if [ "$(id -u)" -eq 0 ]; then
  sudo=""
else
  sudo="sudo "
fi

# Build dependencies
echo "Update and Build dependencies"
$sudo apt-get update
$sudo apt autoremove -y
$sudo apt-get install -y unzip wget build-essential autoconf automake libtool libssl-dev libpam0g-dev zlib1g-dev


# Firewall
echo "Intall Firewall and Update conf."
if command -v ufw >/dev/null 2>&1; then
  # ufw is already installed: only open the terminal port
  echo "ufw is already installed, opening only port 6175"
  $sudo ufw allow 6175/tcp
else
  # ufw is not installed: install it, open the ports and enable it
  echo "ufw is not installed, installing and configuring it"
  $sudo apt-get install -y ufw
  $sudo ufw allow 22/tcp
  $sudo ufw allow 8080/tcp
  $sudo ufw allow 6175/tcp
  $sudo ufw --force enable
fi
clear

echo "Download and extract WKTerminal"
# Download and extract
rm -rf /tmp/wkterminal
mkdir -p /tmp/wkterminal
cd /tmp/wkterminal
wget -O wkterminal.zip "https://github.com/XDEVGMS/WKTerminal/releases/download/Main/wkterminal.zip"
unzip -o wkterminal.zip

# The zip loses the execute permissions: restore them
chmod +x configure depcomp install-sh missing config.guess config.sub ltmain.sh

# Build and install
./configure --disable-ssl
sed -i '/HAVE_OPENSSL/d' config.h
sed -i '/#include "config.h"/a #include <stdint.h>' libhttp/server.c
make clean
make
$sudo make install

cd /
rm -rf /tmp/wkterminal
echo "WkTerminal installed"

# systemd service
$sudo tee /etc/systemd/system/wkterminal.service > /dev/null <<'UNIT'
[Unit]
Description=Wk Terminal
After=network.target

[Service]
ExecStart=/usr/local/bin/shellinaboxd -p 6175 --no-beep -t --css /usr/local/share/doc/shellinabox/black-on-white.css
Restart=on-failure

[Install]
WantedBy=multi-user.target
UNIT

$sudo systemctl daemon-reload
$sudo systemctl enable wkterminal
$sudo systemctl restart wkterminal

#WkTerminal ready on localhost and port 6175"
clear

echo "--WKTerminal"
echo ""
ip_address=$(hostname -I | awk '{print $1}')
echo "--ENG"
echo "WkTerminal ready at http://$ip_address:6175"
echo "You can also create a shortcut on your WebKeyOS desktop using the same IP and port."
echo ""
echo "--ESP"
echo "WkTerminal lista en http://$ip_address:6175"
echo "Puede crear un acceso directo en su escritorio WebKeyOS con la misma IP y puerto."
echo ""


