#!/bin/bash

# Colorful output helper functions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then
  echo -e "${RED}Error: Please run this script as root (sudo bash setup.sh or sudo ./setup.sh)${NC}"
  exit 1
fi

show_menu() {
    clear
    echo -e "${BLUE}===================================================${NC}"
    echo -e "${GREEN}          JTG PANEL & CLOUDFLARE MANAGER          ${NC}"
    echo -e "${BLUE}===================================================${NC}"
    echo -e "1) Install Jtg Panel (NodeJS 20.x, PM2, and dependencies)"
    echo -e "2) Install and Configure Cloudflare (cloudflared)"
    echo -e "3) Restart Panel (via PM2)"
    echo -e "4) Exit"
    echo -e "${BLUE}===================================================${NC}"
    echo -n "Please enter your choice [1-4]: "
}

install_panel() {
    echo -e "${YELLOW}[*] Updating package index...${NC}"
    apt update -y
    
    echo -e "${YELLOW}[*] Installing dependencies (curl, git, build-essential)...${NC}"
    apt install -y curl git build-essential ufw tar

    # Check if NodeJS is installed, if not, install NodeJS 20.x
    if ! command -v node &> /dev/null; then
        echo -e "${YELLOW}[*] NodeJS not found. Installing NodeJS 20.x...${NC}"
        curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
        apt install -y nodejs
    else
        echo -e "${GREEN}[✓] NodeJS is already installed ($(node -v))${NC}"
    fi

    # Install PM2 globally
    echo -e "${YELLOW}[*] Installing PM2 globally...${NC}"
    npm install -g pm2

    # Clone the panel
    if [ -d "Jtg" ]; then
        echo -e "${YELLOW}[!] Directory 'Jtg' already exists. Backing up...${NC}"
        mv Jtg Jtg_backup_$(date +%s)
    fi

    echo -e "${YELLOW}[*] Cloning Jtg Panel...${NC}"
    git clone https://github.com/JishnuTheGamer/Jtg

    cd Jtg || { echo -e "${RED}[-] Failed to enter Jtg directory${NC}"; return 1; }

    echo -e "${YELLOW}[*] Installing panel dependencies...${NC}"
    npm install

    echo -e "${YELLOW}[*] Creating admin user (interactive prompt)...${NC}"
    npm run createuser

    echo -e "${YELLOW}[*] Building the panel...${NC}"
    npm run build

    echo -e "${YELLOW}[*] Starting the panel with PM2...${NC}"
    if [ -f "ecosystem.config.cjs" ]; then
        pm2 start ecosystem.config.cjs --name "jtg-panel" || pm2 start ecosystem.config.cjs
    else
        pm2 start server.js --name "jtg-panel" || pm2 start index.js --name "jtg-panel"
    fi

    pm2 save
    # Setup PM2 startup script
    env PATH=$PATH:/usr/bin pm2 startup systemd -u root --hp /root

    echo -e "${GREEN}[✓] Jtg Panel installed and started successfully!${NC}"
    cd ..
    read -p "Press Enter to return to menu..."
}

install_cloudflare() {
    echo -e "${YELLOW}[*] Installing Cloudflare Tunnel (cloudflared)...${NC}"
    
    # Download cloudflared GPG key
    mkdir -p --mode=0755 /etc/apt/keyrings
    curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | tee /etc/apt/keyrings/cloudflare-main.gpg >/dev/null
    
    # Add Cloudflare apt repo
    echo 'deb [signed-by=/etc/apt/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared target-releases' | tee /etc/apt/sources.list.d/cloudflared.list
    
    # Install cloudflared
    apt update -y && apt install -y cloudflared

    echo -e "${GREEN}[✓] cloudflared installed successfully!${NC}"
    
    echo -e "${YELLOW}Do you have a Cloudflare Tunnel Token? (y/n):${NC} "
    read -r has_token
    if [ "$has_token" = "y" ] || [ "$has_token" = "Y" ]; then
        echo -n "Enter your Cloudflare Tunnel Token: "
        read -r cf_token
        if [ -n "$cf_token" ]; then
            echo -e "${YELLOW}[*] Running Cloudflare Tunnel as a service...${NC}"
            cloudflared service install "$cf_token"
            echo -e "${GREEN}[✓] Cloudflare Tunnel configured and started!${NC}"
        else
            echo -e "${RED}[-] Token was empty. Skipping service installation.${NC}"
        fi
    else
        echo -e "${YELLOW}To set up a tunnel manually, run:${NC}"
        echo -e "${BLUE}  cloudflared tunnel login${NC}"
    fi
    read -p "Press Enter to return to menu..."
}

restart_panel() {
    echo -e "${YELLOW}[*] Restarting panel via PM2...${NC}"
    pm2 restart all || {
        if [ -d "Jtg" ]; then
            cd Jtg && pm2 restart ecosystem.config.cjs
            cd ..
        else
            echo -e "${RED}[-] PM2 process not found or Jtg folder not found.${NC}"
        fi
    }
    echo -e "${GREEN}[✓] Panel restarted!${NC}"
    read -p "Press Enter to return to menu..."
}

# Main loop
while true; do
    show_menu
    case $REPLY in
        1) install_panel ;;
        2) install_cloudflare ;;
        3) restart_panel ;;
        4) echo -e "${GREEN}Goodbye!${NC}"; exit 0 ;;
        *) echo -e "${RED}Invalid option!${NC}" ; sleep 1 ;;
    esac
done
