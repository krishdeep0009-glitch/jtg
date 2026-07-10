#!/usr/bin/env bash
set -e

REPO="https://github.com/krishdeep0009-glitch/jtg.git"
DIR="jtg"

banner() {
clear
cat <<'EOF'
========================================
      JTG PANEL INSTALLER v1.0
========================================
1) Install JTG Panel
2) Install Cloudflare Tunnel
3) Restart Panel
4) Exit
EOF
}

install_panel() {
echo "[*] Updating packages..."
apt update
apt install -y sudo git curl wget unzip zip nano vim

if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
  apt install -y nodejs
fi

if ! command -v pm2 >/dev/null 2>&1; then
  npm install -g pm2
fi

if [ -d "$DIR/.git" ]; then
  cd "$DIR"
  git pull
else
  git clone "$REPO" "$DIR"
  cd "$DIR"
fi

npm install
npm run createuser
npm run build
pm2 start ecosystem.config.cjs || pm2 restart ecosystem.config.cjs
pm2 save

echo
echo "Panel installed successfully."
}

install_cloudflare() {
apt update
apt install -y curl gpg
mkdir -p --mode=0755 /usr/share/keyrings
curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | gpg --dearmor -o /usr/share/keyrings/cloudflare-main.gpg
echo "deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main" >/etc/apt/sources.list.d/cloudflared.list
apt update
apt install -y cloudflared
echo "Run: cloudflared tunnel login"
}

restart_panel() {
pm2 restart all
pm2 save
}

while true; do
banner
read -rp "Select Option [1-4]: " opt
case "$opt" in
1) install_panel; read -rp "Press Enter..." ;;
2) install_cloudflare; read -rp "Press Enter..." ;;
3) restart_panel; read -rp "Press Enter..." ;;
4) exit 0 ;;
*) echo "Invalid option"; sleep 1 ;;
esac
done
