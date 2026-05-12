#!/usr/bin/env bash

set -e

echo "=== Обновление системы ==="
sudo apt update && sudo apt upgrade -y

echo "=== Установка зависимостей ==="
sudo apt install -y \
    git \
    python3 \
    python3-venv \
    python3-pip \
    wget \
    build-essential

echo "=== Переход в home ==="
cd ~

echo "=== Клонирование ComfyUI ==="
if [ ! -d "ComfyUI" ]; then
    git clone https://github.com/comfyanonymous/ComfyUI.git
fi

cd ComfyUI

echo "=== Создание virtualenv ==="
python3 -m venv venv

echo "=== Активация virtualenv ==="
source venv/bin/activate

echo "=== Обновление pip ==="
pip install --upgrade pip

echo "=== Установка PyTorch CUDA 12.1 ==="
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

echo "=== Установка зависимостей ComfyUI ==="
pip install -r requirements.txt

echo "=== Готово ==="
echo ""
echo "Запуск:"
echo "cd ~/ComfyUI"
echo "source venv/bin/activate"
echo "python main.py --listen"
echo ""
echo "После запуска открой:"
echo "http://SERVER_IP:8188"