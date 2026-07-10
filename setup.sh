```bash
#!/usr/bin/env bash

# ==========================================================
#               JTG PREMIUM INSTALLER
#                  Made By JISHNU
# ==========================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
CYAN='\033[1;36m'
NC='\033[0m'

REPO="https://github.com/JishnuTheGamer/Jtg.git"
DIR="Jtg"

banner() {
clear
echo -e "${CYAN}"
cat << "EOF"
╔══════════════════════════════════════════════════════════════════════╗
║                    🚀 JTG PANEL INSTALLER v1.0                      ║
║                  Premium Automated Installation                    ║
╚══════════════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"
}

log() {
    echo -e "${GREEN}[✔]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

error() {
    echo -e "${RED}[✖]${NC} $1"
}

system_check() {

banner

echo -e "${BLUE}Running System Compatibility Check...${NC}"

if [ "$(id -u)" != "0" ]; then
    error "Please run this installer as root."
    exit 1
fi

if ! command -v apt >/dev/null 2>&1; then
    error "Only Debian & Ubuntu are supported."
    exit 1
fi

OS=$(grep PRETTY_NAME /etc/os-release | cut -d= -f2 | tr -d '"')
ARCH=$(uname -m)
RAM=$(free -h | awk '/Mem:/ {print $2}')
CPU=$(nproc)

log "Operating System : $OS"
log "Architecture     : $ARCH"
log "CPU Cores        : $CPU"
log "Memory           : $RAM"

if grep -qa docker /proc/1/cgroup 2>/dev/null; then
    warn "Docker Environment Detected"
fi

if [ -n "$CODESANDBOX_HOST" ]; then
    warn "CodeSandbox Environment Detected"
fi

ping -c1 github.com >/dev/null 2>&1 || {
    error "Internet connection unavailable."
    exit 1
}

log "System Check Passed."

sleep 2
}

install_dependencies() {

echo
echo -e "${BLUE}Installing Required Dependencies...${NC}"

export DEBIAN_FRONTEND=noninteractive

apt update

PKGS=(
curl
wget
git
unzip
zip
tar
xz-utils
nano
vim
jq
screen
tmux
htop
build-essential
gcc
g++
make
pkg-config
python3
python3-pip
python3-dev
openssl
ca-certificates
apt-transport-https
software-properties-common
gnupg
lsb-release
)

for pkg in "${PKGS[@]}"
do
    if dpkg -s "$pkg" >/dev/null 2>&1; then
        log "$pkg already installed."
    else
        echo "Installing $pkg..."
        apt install -y "$pkg"
    fi
done

log "Dependencies Installed."
}

install_node() {

echo
echo -e "${BLUE}Checking Node.js...${NC}"

if command -v node >/dev/null 2>&1; then
    log "Node.js $(node -v) detected."
else
    warn "Installing Node.js 20 LTS..."

    curl -fsSL https://deb.nodesource.com/setup_20.x | bash -

    apt install -y nodejs

    log "Node.js Installed."
fi

if command -v npm >/dev/null 2>&1; then
    log "NPM $(npm -v)"
fi

if command -v pm2 >/dev/null 2>&1; then
    log "PM2 Already Installed."
else
    npm install -g pm2
    log "PM2 Installed."
fi
}

install_panel() {

system_check

install_dependencies

install_node

echo
echo -e "${BLUE}Installing JTG Panel...${NC}"

if [ -d "$DIR" ]; then
    warn "Existing directory found."
    rm -rf "$DIR"
fi

git clone "$REPO"

cd "$DIR"

echo
echo "Installing Node Modules..."
npm install

echo
echo "Creating Administrator..."
npm run createuser

echo
echo "Building Production..."
npm run build

echo
echo "Starting Panel..."
pm2 start ecosystem.config.cjs

pm2 save

echo
log "Panel Installed Successfully."

echo
echo "Useful Commands"
echo "------------------------------"
echo "pm2 status"
echo "pm2 logs"
echo "pm2 restart all"
echo "pm2 stop all"

}
```
```bash
install_cloudflare() {

echo
echo -e "${BLUE}Installing Cloudflare Tunnel...${NC}"

if command -v cloudflared >/dev/null 2>&1; then
    log "Cloudflared is already installed."
else
    curl -fsSL https://pkg.cloudflare.com/install.sh | bash
    apt update
    apt install -y cloudflared
    log "Cloudflared installed successfully."
fi

echo
echo "=========================================="
echo "Run the following command to authenticate:"
echo
echo "cloudflared tunnel login"
echo
echo "After authentication you can create a"
echo "tunnel and point it to your panel."
echo "=========================================="

}

restart_panel() {

echo
echo -e "${BLUE}Restarting Panel...${NC}"

if command -v pm2 >/dev/null 2>&1; then
    pm2 restart all
    pm2 save
    log "Panel restarted successfully."
else
    error "PM2 is not installed."
fi

}

pause() {

echo
read -p "Press ENTER to continue..."

}

show_menu() {

banner

echo "1) 🚀 Install JTG Panel"
echo "2) ☁ Install Cloudflare Tunnel"
echo "3) 🔄 Restart Panel"
echo "4) 📊 Panel Status"
echo "5) 📜 Panel Logs"
echo "6) ❌ Exit"

echo

}

while true
do

show_menu

read -p "Select Option [1-6]: " option

case $option in

1)
install_panel
pause
;;

2)
install_cloudflare
pause
;;

3)
restart_panel
pause
;;

4)

if command -v pm2 >/dev/null 2>&1; then
    pm2 status
else
    error "PM2 is not installed."
fi

pause
;;

5)

if command -v pm2 >/dev/null 2>&1; then
    pm2 logs --lines 50
else
    error "PM2 is not installed."
fi

pause
;;

6)

clear

echo
echo "Thank you for using JTG Premium Installer."
echo "Made By JISHNU"
echo

exit 0
;;

*)

error "Invalid option."

sleep 2

;;

esac

done
```
