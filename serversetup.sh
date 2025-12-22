#!/bin/bash

##############################################
# Server Setup Script
# Installs: nginx, git, ufw, fail2ban
# Creates user and configures firewall
##############################################

set -e  # Exit on any error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Log file
LOGFILE="/var/log/server-setup.log"

# Function to log messages
log_message() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1" | tee -a "$LOGFILE"
}

log_error() {
    echo -e "${RED}[$(date +'%Y-%m-%d %H:%M:%S')] ERROR:${NC} $1" | tee -a "$LOGFILE"
}

log_warning() {
    echo -e "${YELLOW}[$(date +'%Y-%m-%d %H:%M:%S')] WARNING:${NC} $1" | tee -a "$LOGFILE"
}

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}   Server Automation Setup Script${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Check if running as root
if [[ $EUID -ne 0 ]]; then
   log_error "This script must be run as root (use sudo)"
   exit 1
fi

# Update package list
log_message "[1/8] Updating package lists..."
apt update -y >> "$LOGFILE" 2>&1
log_message "✓ Package lists updated"

# Upgrade existing packages
log_message "[2/8] Upgrading existing packages..."
apt upgrade -y >> "$LOGFILE" 2>&1
log_message "✓ Packages upgraded"

# Install nginx
log_message "[3/8] Installing nginx..."
if ! command -v nginx &> /dev/null; then
    apt install nginx -y >> "$LOGFILE" 2>&1
    systemctl enable nginx >> "$LOGFILE" 2>&1
    systemctl start nginx >> "$LOGFILE" 2>&1
    log_message "✓ Nginx installed and started"
else
    log_warning "Nginx already installed"
fi

# Install git
log_message "[4/8] Installing git..."
if ! command -v git &> /dev/null; then
    apt install git -y >> "$LOGFILE" 2>&1
    log_message "✓ Git installed"
else
    log_warning "Git already installed"
fi

# Install and configure UFW (firewall)
log_message "[5/8] Installing and configuring UFW..."
if ! command -v ufw &> /dev/null; then
    apt install ufw -y >> "$LOGFILE" 2>&1
fi

ufw default deny incoming >> "$LOGFILE" 2>&1
ufw default allow outgoing >> "$LOGFILE" 2>&1
ufw allow ssh >> "$LOGFILE" 2>&1
ufw allow 'Nginx Full' >> "$LOGFILE" 2>&1
echo "y" | ufw enable >> "$LOGFILE" 2>&1
log_message "✓ UFW installed and configured"

# Install and configure fail2ban
log_message "[6/8] Installing and configuring fail2ban..."
if ! command -v fail2ban-client &> /dev/null; then
    apt install fail2ban -y >> "$LOGFILE" 2>&1
fi

# Create fail2ban local configuration
cat > /etc/fail2ban/jail.local << 'EOF'
[DEFAULT]
bantime = 3600
findtime = 600
maxretry = 5
destemail = admin@localhost
sendername = Fail2Ban
action = %(action_mwl)s

[sshd]
enabled = true
port = ssh
logpath = /var/log/auth.log
maxretry = 3

[nginx-http-auth]
enabled = true
port = http,https
logpath = /var/log/nginx/error.log
EOF

systemctl enable fail2ban >> "$LOGFILE" 2>&1
systemctl restart fail2ban >> "$LOGFILE" 2>&1
log_message "✓ Fail2ban installed and configured"

# Create deployment user
log_message "[7/8] Creating deployment user..."
USERNAME="deploy"
if id "$USERNAME" &>/dev/null; then
    log_warning "User $USERNAME already exists"
else
    useradd -m -s /bin/bash "$USERNAME"
    usermod -aG sudo "$USERNAME"
    
    # Setup SSH directory for user
    mkdir -p /home/$USERNAME/.ssh
    chmod 700 /home/$USERNAME/.ssh
    touch /home/$USERNAME/.ssh/authorized_keys
    chmod 600 /home/$USERNAME/.ssh/authorized_keys
    chown -R $USERNAME:$USERNAME /home/$USERNAME/.ssh
    
    log_message "✓ User $USERNAME created with sudo privileges"
fi

# Deploy a basic static website
log_message "[8/8] Deploying static website..."
cat > /var/www/html/index.html << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Automated Deployment Success</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
        }
        .container {
            text-align: center;
            padding: 40px;
            background: rgba(255, 255, 255, 0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            box-shadow: 0 8px 32px 0 rgba(31, 38, 135, 0.37);
            border: 1px solid rgba(255, 255, 255, 0.18);
        }
        h1 { font-size: 3em; margin-bottom: 20px; }
        p { font-size: 1.2em; margin: 10px 0; }
        .status { color: #4ade80; font-weight: bold; }
        .info { background: rgba(255, 255, 255, 0.2); padding: 20px; border-radius: 10px; margin-top: 30px; }
        .info p { margin: 8px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🚀 Deployment Successful!</h1>
        <p class="status">Server Automated Successfully</p>
        <div class="info">
            <p><strong>Server Hostname:</strong> $(hostname)</p>
            <p><strong>Deployed:</strong> $(date)</p>
            <p><strong>Services Running:</strong> Nginx, UFW, Fail2ban</p>
            <p><strong>Automation:</strong> Ansible Playbook</p>
        </div>
    </div>
</body>
</html>
EOF

systemctl reload nginx >> "$LOGFILE" 2>&1
log_message "✓ Static website deployed"

# Display final status
echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}   Setup Completed Successfully!${NC}"
echo -e "${GREEN}========================================${NC}\n"

echo "Service Status:"
echo "---------------"
systemctl is-active nginx && echo -e "${GREEN}✓ Nginx: Running${NC}" || echo -e "${RED}✗ Nginx: Stopped${NC}"
systemctl is-active fail2ban && echo -e "${GREEN}✓ Fail2ban: Running${NC}" || echo -e "${RED}✗ Fail2ban: Stopped${NC}"
ufw status | grep -q "Status: active" && echo -e "${GREEN}✓ UFW: Active${NC}" || echo -e "${RED}✗ UFW: Inactive${NC}"

echo -e "\n${BLUE}Firewall Rules:${NC}"
ufw status numbered

echo -e "\n${BLUE}Fail2ban Status:${NC}"
fail2ban-client status sshd

echo -e "\n${GREEN}Log file: $LOGFILE${NC}"
echo -e "${GREEN}Visit http://$(hostname -I | awk '{print $1}') to see the deployed website${NC}\n"