#!/bin/bash

# Exit immediately if a command exits with a non-zero status
set -e

echo "Starting deployment setup for K-Nearest Neighbors API on Port 5004..."

# 1. System Updates
echo "Updating system packages..."
sudo apt-get update -y
sudo apt-get upgrade -y

# 2. Install Python, Pip, and Venv if not installed
echo "Installing Python and dependencies..."
sudo apt-get install -y python3 python3-pip python3-venv

# 3. Create and Activate Virtual Environment
echo "Creating virtual environment..."
python3 -m venv venv
source venv/bin/activate

# 4. Install Python Requirements
echo "Installing Python packages..."
pip install -r requirements.txt

# 5. Train Model (If not already trained)
echo "Training the KNN model..."
python train.py

# 6. Setup systemd service for Gunicorn
echo "Configuring systemd service..."

SERVICE_FILE="/etc/systemd/system/knn_flask.service"

sudo bash -c "cat > $SERVICE_FILE" << EOF
[Unit]
Description=Gunicorn instance to serve KNN Application
After=network.target

[Service]
User=ubuntu
Group=www-data
WorkingDirectory=$(pwd)
Environment="PATH=$(pwd)/venv/bin"
ExecStart=$(pwd)/venv/bin/gunicorn --workers 3 --bind 0.0.0.0:5004 app:app

[Install]
WantedBy=multi-user.target
EOF

# 7. Enable and Start the Service
echo "Enabling and starting the service..."
sudo systemctl daemon-reload
sudo systemctl start knn_flask
sudo systemctl enable knn_flask

# 8. Check Service Status
echo "Deployment Complete. Service Status:"
sudo systemctl status knn_flask --no-pager

echo ""
echo "KNN Application deployed successfully and should be running on Port 5004."
echo "You can check live logs with: sudo journalctl -u knn_flask -f"
