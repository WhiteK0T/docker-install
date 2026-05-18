#!/usr/bin/env bash

# Строгий режим выполнения: остановка при ошибках, пустых переменных и разрывах пайпов
set -euo pipefail

# 1. Проверка прав root
if [[ $EUID -ne 0 ]]; then
    echo "❌ Скрипт должен запускаться от root. Используйте: sudo $0"
    exit 1
fi

# 2. Определение ОС
if [[ ! -f /etc/os-release ]]; then
    echo "❌ Не удалось определить ОС. Файл /etc/os-release не найден."
    exit 1
fi

. /etc/os-release
OS_ID="${ID}"
ARH=$(dpkg --print-architecture)

echo "🔍 Определение операционной системы..."
if [[ "$OS_ID" == "debian" ]]; then
    OS_TYPE="debian"
    GPG_URL="https://download.docker.com/linux/debian/gpg"
    REPO_URI="https://download.docker.com/linux/debian"
    SUITE="$VERSION_CODENAME"
    REMOVE_PKGS="docker.io docker-compose docker-doc podman-docker containerd runc"
elif [[ "$OS_ID" == "ubuntu" ]]; then
    OS_TYPE="ubuntu"
    GPG_URL="https://download.docker.com/linux/ubuntu/gpg"
    REPO_URI="https://download.docker.com/linux/ubuntu"
    SUITE="${UBUNTU_CODENAME:-$VERSION_CODENAME}"
    REMOVE_PKGS="docker.io docker-compose docker-compose-v2 docker-doc podman-docker containerd runc"
else
    echo "❌ Поддерживаются только Debian и Ubuntu. Обнаружено: $OS_ID"
    exit 1
fi

echo "✅ Обнаружено: $OS_TYPE ($SUITE)"
echo "✅ Архитектура: $ARH"

# 3. Удаление конфликтующих пакетов (безопасная версия команды из мануала)
echo "🧹 Удаление конфликтующих пакетов (если установлены)..."
installed_conflicts=$(dpkg --get-selections $REMOVE_PKGS 2>/dev/null | cut -f1 || true)
if [[ -n "$installed_conflicts" ]]; then
    apt remove -y $installed_conflicts
else
    echo "ℹ️  Конфликтующие пакеты не найдены."
fi

# 4. Обновление и установка зависимостей
echo "📦 Обновление списков пакетов и установка зависимостей..."
apt update
apt install -y ca-certificates curl

# 5. Добавление официального GPG-ключа Docker
echo "🔑 Добавление официального GPG-ключа Docker..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL "$GPG_URL" -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

# 6. Добавление репозитория в источники Apt
echo "📂 Добавление Docker репозитория..."
tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: ${REPO_URI}
Suites: ${SUITE}
Components: stable
Architectures: ${ARH}
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# 7. Установка Docker
echo "🚀 Обновление списков и установка Docker Engine..."
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 8. Проверка статуса сервиса
echo "🔍 Проверка статуса Docker сервиса..."
systemctl status docker --no-pager || echo "⚠️  Статус проверен. Если сервис неактивен, запустите: sudo systemctl start docker"

# 9. Верификация установки
echo "🐳 Запуск тестового контейнера hello-world..."
docker run hello-world
docker ps -a
docker image ls

echo "✅ Установка Docker завершена успешно!"
