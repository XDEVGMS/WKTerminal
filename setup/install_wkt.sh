#!/bin/bash
clear
cat << "EOF"
__        __   _     _  __           ___  ____  
\ \      / /__| |__ | |/ /___ _   _ / _ \/ ___| 
 \ \ /\ / / _ \ '_ \| ' // _ \ | | | | | \___ \ 
  \ V  V /  __/ |_) | . \  __/ |_| | |_| |___) |
   \_/\_/ \___|_.__/|_|\_\___|\__, |\___/|____/ 
                              |___/             
							  
----- WebKeyOS Terminal Web  -----	
EOF

echo ""

# Prompt the user to agree to the GPLv3 SNK Navi license
read -p "Install WebKeyOS Terminal Web, ¿do you want to continue? (y/n) " agree

if [[ $agree != "y" ]]; then
  echo "Starting preparations for WebKeyOS Core."
  exit 1
fi

HOMEDIR=$( getent passwd "$USER" | cut -d: -f6 )

if [ $USER = root ] ; then
  echo "You are root";
  sudo=""
else
  sudo="sudo "
fi

# Install the functions to compile the version for debian
sudo apt-get install -y unzip wget build-essential autoconf automake libtool libssl-dev libpam0g-dev zlib1g-dev
sudo apt install ufw

ufw allow 22/tcp
ufw allow 8080/tcp
ufw allow 6175/tcp
ufw allow from localhost to any port 6175

ufw enable

mkdir -p /tmp/wkterminal && cd /tmp/wkterminal
wget -O wkterminal "https://github.com/XDEVGMS/WKTerminal/releases/download/Main/wkterminal.zip"
unzip -o wkterminal

chmod +x configure depcomp install-sh missing config.guess config.sub ltmain.sh

set -e
./configure --disable-ssl
sed -i '/HAVE_OPENSSL/d' config.h
sed -i '/#include "config.h"/a #include <stdint.h>' libhttp/server.c
make clean
make
$sudo make install

rm -rf /tmp/wkterminal
echo "Wk Terminal installed"

$sudo tee /etc/systemd/system/wkterminal.service > /dev/null <<'EOF'
[Unit]
Description=Wk Terminal
After=network.target

[Service]
ExecStart=/usr/local/bin/shellinaboxd -p 6175 --no-beep -t --css /usr/local/share/doc/shellinabox/black-on-white.css
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

$sudo systemctl daemon-reload
$sudo systemctl enable wkterminal
$sudo systemctl restart wkterminal
