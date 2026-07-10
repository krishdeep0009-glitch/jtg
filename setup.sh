```bash
#!/usr/bin/env bash

set -e

REPO="https://github.com/krishdeep0009-glitch/jtg.git"
DIR="jtg"

clear

echo "========================================"
echo "      JTG PANEL INSTALLER v1.0"
echo "========================================"
echo
echo "1) Install JTG Panel"
echo "2) Install Cloudflare Tunnel"
echo "3) Restart Panel"
echo "4) Exit"
echo

read -p "Select Option [1-4]: " option

case "$option" in

1)

echo "Updating packages..."
apt update
apt upgrade -y

echo "Installing dependencies..."
apt install -y sudo git curl wget unzip zip nano vim

echo "Installing Node.js 20..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

echo "Installing PM2..."
npm install -g pm2

echo "Downloading JTG..."
rm -rf "$DIR"

git clone "$REPO" "$DIR"

cd "$DIR"

echo "Installing NPM packages..."
npm install

echo "Creating admin user..."
npm run createuser

echo "Building panel..."
npm run build

echo "Starting panel..."
pm2 start ecosystem.config.cjs
pm2 save
pm2 startup

echo
echo "========================================"
echo "JTG PANEL INSTALLED SUCCESSFULLY!"
echo "========================================"
;;

2)

echo "Installing Cloudflare Tunnel..."

curl -fsSL https://pkg.cloudflare.com/install.sh | bash

apt update
apt install -y cloudflared

echo
echo "Run:"
echo "cloudflared tunnel login"
;;

3)

pm2 restart all
pm2 save

echo "Panel restarted successfully."
;;

4)

echo "Goodbye!"
exit 0
;;

*)

echo "Invalid option."
;;

esac
```
