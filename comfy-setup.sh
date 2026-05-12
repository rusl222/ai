#!/usr/bin/env bash

set -e

SERVICE_NAME="comfyui"
INSTALL_DIR="$HOME/ComfyUI"
USER_NAME="$(whoami)"

echo "========================================="
echo " Установка ComfyUI"
echo "========================================="

echo "[1/8] Обновление системы..."
sudo apt update
sudo apt upgrade -y

echo "[2/8] Установка зависимостей..."
sudo apt install -y \
    git \
    python3 \
    python3-venv \
    python3-pip \
    wget \
    curl \
    build-essential

echo "[3/8] Клонирование ComfyUI..."
cd "$HOME"

if [ ! -d "$INSTALL_DIR" ]; then
    git clone https://github.com/comfyanonymous/ComfyUI.git
fi

cd "$INSTALL_DIR"

echo "[4/8] Создание virtualenv..."
python3 -m venv venv

echo "[5/8] Установка Python зависимостей..."
source venv/bin/activate

pip install --upgrade pip

# NVIDIA CUDA 12.1
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

pip install -r requirements.txt

echo "[6/8] Создание systemd service..."

sudo tee /etc/systemd/system/${SERVICE_NAME}.service > /dev/null <<EOF
[Unit]
Description=ComfyUI Service
After=network.target

[Service]
Type=simple
User=${USER_NAME}
WorkingDirectory=${INSTALL_DIR}
ExecStart=${INSTALL_DIR}/venv/bin/python ${INSTALL_DIR}/main.py --listen 0.0.0.0
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "[7/8] Активация службы..."

sudo systemctl daemon-reload
sudo systemctl enable ${SERVICE_NAME}
sudo systemctl restart ${SERVICE_NAME}

echo "[8/8] Проверка статуса..."

sleep 3
sudo systemctl --no-pager status ${SERVICE_NAME}

echo ""
echo "========================================="
echo " ComfyUI установлен и запущен"
echo "========================================="
echo ""
echo "Web UI:"
echo "http://$(hostname -I | awk '{print $1}'):8188"
echo ""
echo "Полезные команды:"
echo ""
echo "Статус:"
echo "sudo systemctl status ${SERVICE_NAME}"
echo ""
echo "Логи:"
echo "journalctl -u ${SERVICE_NAME} -f"
echo ""
echo "Рестарт:"
echo "sudo systemctl restart ${SERVICE_NAME}"
echo ""
echo "Остановка:"
echo "sudo systemctl stop ${SERVICE_NAME}"
echo ""