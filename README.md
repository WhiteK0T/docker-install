# Docker Installation Script for Debian & Ubuntu

Автоматизированный Bash-скрипт для установки Docker Engine на системах Debian и Ubuntu. Скрипт автоматически определяет тип ОС, настраивает официальный репозиторий Docker и устанавливает актуальную стабильную версию.

## 📋 Требования
- **ОС**: Debian 11+ или Ubuntu 22.04+ (с `systemd`)
- **Права**: `root` или `sudo`
- **Сеть**: Стабильное интернет-соединение
- **Утилиты**: `curl`, `apt`, `systemctl` (установлены по умолчанию)

## 🚀 Быстрый старт
```bash
# 1. Скачать скрипт
curl -fsSL https://raw.githubusercontent.com/WhiteK0T/docker-install/main/docker-install.sh -o docker-install.sh

# 2. Сделать исполняемым
chmod +x docker-install.sh

# 3. Запустить от root
sudo ./docker-install.sh
```

## ⚙️ Как это работает
1. **Проверка ОС**: Считывает `/etc/os-release` и выбирает соответствующий GPG-ключ, URI репозитория и кодовое имя версии.
2. **Очистка**: Безопасно удаляет конфликтующие пакеты (`docker.io`, `podman-docker` и др.), если они присутствуют.
3. **Репозиторий**: Добавляет официальный APT-источник Docker с поддержкой подписи GPG.
4. **Установка**: Ставит `docker-ce`, `docker-ce-cli`, `containerd.io`, `docker-buildx-plugin` и `docker-compose-plugin`.
5. **Проверка**: Запускает `systemctl status docker` и тестовый образ `hello-world`.

## ⚠️ Важные примечания
- Скрипт **не добавляет** текущего пользователя в группу `docker`. Для работы команд без `sudo` выполните после установки:
  ```bash
  sudo usermod -aG docker $USER
  # После этого необходимо выйти и зайти снова (или перезагрузиться)
  ```
- Docker будет обновляться вместе с системой через `apt upgrade`.
- Скрипт оптимизирован для минимального вмешательства в систему и безопасного отката при ошибках.

## 📜 Лицензия
MIT License
```