#!/bin/bash
# ===============================
# Aiyus' Automated DevOps Deployment Script
# Stage 1 DevOps Project (No PEM Key Version)
# ===============================

set -e
LOG_DIR="./deploy_logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/aiyus_deploy_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1
trap 'echo "[ERROR] Something failed. Check $LOG_FILE for details." >&2' ERR

echo -e "\033[1;34m============================================\033[0m"
echo -e "\033[1;34m[AIYUS INFO] Starting Automated Deployment\033[0m"
echo -e "\033[1;34m============================================\033[0m"

# === 1. User Inputs ===
read -p "Enter Git Repository URL (default: https://github.com/aiyus2020/hng13-stage1-devops.git): " GIT_URL
GIT_URL=${GIT_URL:-https://github.com/aiyus2020/hng13-stage1-devops.git}

read -p "Enter branch name (default: main): " BRANCH
BRANCH=${BRANCH:-main}

read -p "Enter remote SSH username (default: ubuntu): " SSH_USER
SSH_USER=${SSH_USER:-ubuntu}

read -p "Enter remote host IP or DNS: " SSH_HOST

read -p "Enter SSH port (default: 22): " SSH_PORT
SSH_PORT=${SSH_PORT:-22}

echo "[INFO] Git: $GIT_URL | Branch: $BRANCH"
echo "[INFO] Target Server: $SSH_USER@$SSH_HOST:$SSH_PORT"

# === 2. Validate SSH Connection ===
echo "[INFO] Checking SSH connectivity..."
if ssh -o BatchMode=yes -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" "echo connected" >/dev/null 2>&1; then
    echo "[INFO] SSH connection successful!"
else
    echo "[WARN] SSH connection requires password. You may be prompted."
    if ssh -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" "echo connected"; then
        echo "[INFO] SSH connection established."
    else
        echo "[ERROR] Unable to connect. Check credentials or SSH settings."
        exit 1
    fi
fi

# === 3. Clone or Update Repo Locally ===
if [ -d "aiyus-deploy-project" ]; then
    echo "[INFO] Repo found. Pulling latest changes..."
    cd aiyus-deploy-project && git pull origin "$BRANCH" && cd ..
else
    echo "[INFO] Cloning repository..."
    git clone -b "$BRANCH" "$GIT_URL" aiyus-deploy-project
fi

# === 4. Sync Project Files to Server Using rsync ===
echo "[INFO] Syncing project files to server using rsync..."
rsync -avz -e "ssh -p $SSH_PORT" --delete ./aiyus-deploy-project/ "$SSH_USER@$SSH_HOST:~/aiyus-deploy-project/"

# === 5. Prepare Server (Docker + Nginx) ===
ssh -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" bash <<'EOF'
set -e
echo "[REMOTE] Updating server..."
sudo apt-get update -y

echo "[REMOTE] Installing Docker..."
sudo apt-get install -y docker.io
sudo systemctl enable docker
sudo usermod -aG docker $USER

echo "[REMOTE] Installing Nginx..."
sudo apt-get install -y nginx
sudo systemctl enable nginx
sudo systemctl start nginx
EOF

# === 6. Deploy Docker Container ===
ssh -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" bash <<'EOF'
set -e
cd ~/aiyus-deploy-project

if sudo docker ps -a --format '{{.Names}}' | grep -q "aiyusapp"; then
    echo "[REMOTE] Removing old container..."
    sudo docker stop aiyusapp || true
    sudo docker rm aiyusapp || true
fi

echo "[REMOTE] Building Docker image..."
sudo docker build -t aiyusapp .

echo "[REMOTE] Running container..."
sudo docker run -d --name aiyusapp -p 8080:80 aiyusapp
EOF

# === 7. Configure Nginx Reverse Proxy ===
ssh -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" bash <<'EOF'
set -e
sudo bash -c 'cat > /etc/nginx/sites-available/default <<NGINXCONF
server {
    listen 80;
    server_name _;
    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }
}
NGINXCONF'

sudo nginx -t
sudo systemctl reload nginx
EOF

# === 8. Verify Deployment ===
ssh -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" bash <<'EOF'
set -e
sudo docker ps | grep aiyusapp && echo "[REMOTE] Container active"
curl -I http://localhost | grep "200 OK" && echo "[REMOTE] App responding"
EOF

# === 9. Cleanup ===
ssh -p "$SSH_PORT" "$SSH_USER@$SSH_HOST" "sudo docker system prune -f >/dev/null 2>&1 || true"

echo -e "\033[1;32m[SUCCESS] Deployment completed successfully!\033[0m"
echo "[INFO] Log file saved as: $LOG_FILE"
