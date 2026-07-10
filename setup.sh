#!/usr/bin/env bash

# ==========================================================
#                 JTG PREMIUM INSTALLER
#                 Made by JISHNU
# ==========================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
NC='\033[0m'

clear

banner() {
echo -e "${CYAN}"
cat << "EOF"
╔══════════════════════════════════════════════════════════════════════╗
║                    🚀 JTG PANEL INSTALLER v1.0                      ║
║                  Premium Automated Installation                    ║
╚══════════════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"
}

system_check() {

echo -e "${BLUE}Checking system...${NC}"

if [ "$(id -u)" != "0" ]; then
    echo -e "${RED}Please run as root.${NC}"
    exit 1
fi

if ! command -v apt >/dev/null 2>&1; then
    echo -e "${RED}Only Debian/Ubuntu based systems are supported.${NC}"
    exit 1
fi

ARCH=$(uname -m)

echo -e "${GREEN}Operating System : $(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')${NC}"
echo -e "${GREEN}Architecture     : $ARCH${NC}"
echo -e "${GREEN}System Check Passed ✔${NC}"

sleep 2

}

install_panel() {

system_check

echo -e "${YELLOW}Updating packages...${NC}"
apt update -y

echo -e "${YELLOW}Installing dependencies...${NC}"
apt install -y \
curl \
git \
wget \
unzip \
build-essential \
ca-certificates

echo -e "${YELLOW}Installing Node.js 20...${NC}"
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

echo -e "${YELLOW}Installing PM2...${NC}"
npm install -g pm2

echo -e "${YELLOW}Cloning JTG...${NC}"

rm -rf Jtg

git clone https://github.com/JishnuTheGamer/Jtg.git

cd Jtg

echo -e "${YELLOW}Installing Node Modules...${NC}"
npm install

echo -e "${YELLOW}Creating Admin User...${NC}"
npm run createuser

echo -e "${YELLOW}Building Panel...${NC}"
npm run build

echo -e "${YELLOW}Starting Panel...${NC}"
pm2 start ecosystem.config.cjs
pm2 save

echo
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}JTG PANEL INSTALLED SUCCESSFULLY!${NC}"
echo -e "${GREEN}=========================================${NC}"

}

install_cloudflare() {

system_check

echo -e "${YELLOW}Installing Cloudflare Tunnel...${NC}"

curl -fsSL https://pkg.cloudflare.com/install.sh | bash

apt install -y cloudflared

echo
echo -e "${GREEN}Cloudflared Installed Successfully.${NC}"
echo
echo "Login using:"
echo
echo "cloudflared tunnel login"
echo

}

restart_panel() {

echo
echo -e "${YELLOW}Restarting Panel...${NC}"
pm2 restart all
pm2 save

echo
echo -e "${GREEN}Panel Restarted Successfully.${NC}"

}

while true
do

clear

banner

echo "1) Install JTG Panel"
echo "2) Install Cloudflare Tunnel"
echo "3) Restart Panel"
echo "4) Exit"

echo
read -p "Select Option [1-4]: " option

case $option in

1)
install_panel
read -p "Press Enter..."
;;

2)
install_cloudflare
read -p "Press Enter..."
;;

3)
restart_panel
read -p "Press Enter..."
;;

4)
clear
exit
;;

*)
echo "Invalid Option"
sleep 2
;;

esac

done
