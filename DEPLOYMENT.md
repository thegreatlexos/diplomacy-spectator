# VPS Deployment Guide

Deploy the Diplomacy AI Spectator Platform to your VPS.

## Prerequisites

- Ubuntu 20.04+ VPS with root access
- Domain pointed to VPS IP (optional but recommended)
- Local machine with games data

## Step 1: VPS System Setup

```bash
# SSH into VPS
ssh root@your-vps-ip

# Update system
apt update && apt upgrade -y

# Install dependencies
apt install -y postgresql postgresql-contrib nginx python3 python3-pip git
```

## Step 2: Clone Repository

```bash
cd /var/www
git clone https://github.com/yourusername/diplomacy-spectator.git
cd diplomacy-spectator
```

## Step 3: Transfer Games Data

**From your local machine:**

```bash
# rsync games folder (one-time, ~500MB-1GB)
rsync -avz --progress /path/to/games/ root@your-vps-ip:/var/www/diplomacy-spectator/games/

# This will take 5-10 minutes depending on connection
```

## Step 4: Database Setup

```bash
# On VPS
sudo -u postgres psql

# Create database and user
CREATE DATABASE diplomacy_ai;
CREATE USER diplomacy WITH PASSWORD 'your-secure-password';
GRANT ALL PRIVILEGES ON DATABASE diplomacy_ai TO diplomacy;
\q

# Load schema
psql -U diplomacy -d diplomacy_ai -f database/schema.sql

# Load games
cd database
pip3 install psycopg2-binary
python3 load_games.py \
  --games-dir ../games \
  --db-url "postgresql://diplomacy:your-password@localhost/diplomacy_ai"

# Generate events
python3 generate_events.py \
  --db-url "postgresql://diplomacy:your-password@localhost/diplomacy_ai"

# Verify
psql -U diplomacy -d diplomacy_ai -c "SELECT COUNT(*) FROM games;"
# Should show 25 games
```

## Step 5: Backend Setup

```bash
cd /var/www/diplomacy-spectator/backend

# Install uv (if not already installed)
curl -LsSf https://astral.sh/uv/install.sh | sh

# Setup virtual environment
uv venv
uv pip install fastapi 'uvicorn[standard]' psycopg2-binary python-dotenv pydantic

# Create .env
cat > .env << EOF
DATABASE_URL=postgresql://diplomacy:your-password@localhost/diplomacy_ai
CORS_ORIGINS=https://yourdomain.com,http://yourdomain.com
EOF

# Test backend
source .venv/bin/activate
python3 main.py
# Press Ctrl+C after verifying it starts
```

## Step 6: Frontend Build

**On your local machine** (faster build):

```bash
cd diplomacy-spectator/frontend

# Create production env
cat > .env.production << EOF
VITE_API_URL=https://yourdomain.com/api
EOF

# Build
npm run build

# Upload to VPS
scp -r build root@your-vps-ip:/var/www/diplomacy-spectator/frontend-build/
```

**Alternative: Build on VPS** (slower):

```bash
cd /var/www/diplomacy-spectator/frontend
npm install
npm run build
mv build ../frontend-build
```

## Step 7: Nginx Configuration

```bash
# Create Nginx config
cat > /etc/nginx/sites-available/diplomacy-spectator << 'EOF'
server {
    listen 80;
    server_name yourdomain.com www.yourdomain.com;

    # Frontend
    location / {
        root /var/www/diplomacy-spectator/frontend-build;
        try_files $uri $uri/ /index.html;
        
        location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
            expires 1y;
            add_header Cache-Control "public, immutable";
        }
    }

    # Backend API
    location /api/ {
        rewrite ^/api/(.*) /$1 break;
        proxy_pass http://127.0.0.1:8000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    client_max_body_size 10M;
}
EOF

# Enable site
ln -s /etc/nginx/sites-available/diplomacy-spectator /etc/nginx/sites-enabled/

# Test and restart
nginx -t
systemctl restart nginx
```

## Step 8: Backend as Systemd Service

```bash
# Create service
cat > /etc/systemd/system/diplomacy-backend.service << 'EOF'
[Unit]
Description=Diplomacy AI Backend
After=network.target postgresql.service

[Service]
Type=simple
User=www-data
WorkingDirectory=/var/www/diplomacy-spectator/backend
Environment="PATH=/var/www/diplomacy-spectator/backend/.venv/bin:/usr/bin"
EnvironmentFile=/var/www/diplomacy-spectator/backend/.env
ExecStart=/var/www/diplomacy-spectator/backend/.venv/bin/python main.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

# Fix permissions
chown -R www-data:www-data /var/www/diplomacy-spectator

# Start service
systemctl daemon-reload
systemctl start diplomacy-backend
systemctl enable diplomacy-backend

# Check status
systemctl status diplomacy-backend
```

## Step 9: SSL Certificate (Optional but Recommended)

```bash
# Install certbot
apt install -y certbot python3-certbot-nginx

# Get certificate
certbot --nginx -d yourdomain.com -d www.yourdomain.com

# Auto-renewal is configured by default
certbot renew --dry-run
```

## Step 10: Verify Deployment

```bash
# Check backend
curl http://localhost:8000/

# Check from outside
curl https://yourdomain.com/
```

## Updating the Platform

### Update code only:

```bash
cd /var/www/diplomacy-spectator
git pull origin main

# Restart backend
systemctl restart diplomacy-backend

# Rebuild frontend (if frontend changed)
cd frontend
npm run build
rm -rf ../frontend-build
mv build ../frontend-build
```

### Update games data:

```bash
# From local machine
rsync -avz --progress /path/to/games/ root@your-vps-ip:/var/www/diplomacy-spectator/games/

# On VPS - reload database
cd /var/www/diplomacy-spectator/database
python3 load_games.py --games-dir ../games --db-url "postgresql://diplomacy:password@localhost/diplomacy_ai"
python3 generate_events.py --db-url "postgresql://diplomacy:password@localhost/diplomacy_ai"
```

## Troubleshooting

### Backend won't start

```bash
journalctl -u diplomacy-backend -n 50
```

### Frontend shows blank page

Check browser console for API errors. Ensure VITE_API_URL matches your domain.

### Database connection failed

```bash
systemctl status postgresql
psql -U diplomacy -d diplomacy_ai -c "SELECT 1;"
```

## Monitoring

```bash
# Backend logs
journalctl -u diplomacy-backend -f

# Nginx logs
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log
```

## Done!

Platform should be live at `https://yourdomain.com`

- Homepage: `/`
- Games list: `/games`
- Game detail: `/games/[game_id]`
