# Hetzner Storage Box Setup для MailCow

## 1. Покупка и настройка Storage Box

1. **Купить Storage Box** на [Hetzner](https://www.hetzner.com/storage/storage-box)
2. **Сбросить пароль** для root аккаунта
3. **Подключиться и создать структуру папок:**
   ```bash
   ssh -p 23 uXXXXXX@uXXXXXX.your-storagebox.de
   mkdir -p mail/mailcow-backups
   mkdir -p mail/restore-temp
   exit
   ```

## 2. Создание subaccount

1. **Создать subaccount** в панели Hetzner:
   - Samba: ❌ disabled
   - WebDAV: ❌ disabled  
   - SSH: ✅ enabled
   - External reachability: ✅ enabled (временно)
   - Read-only: ❌ disabled
   - Base directory: `mail`

2. **Сбросить пароль** для subaccount

## 3. Создание SSH ключей

```bash
# Создать SSH ключ для бэкапов
ssh-keygen -t ed25519 -f ~/.ssh/mailcow_backup -C "mailcow-backup"

# Отредактировать публичный ключ
nano ~/.ssh/mailcow_backup.pub
```

**Добавить в начало публичного ключа:**
```
from="IP_ВАШЕГО_MAILCOW_СЕРВЕРА",command="borg serve --append-only --restrict-to-path /home/mail/mailcow-backups/",no-pty,no-agent-forwarding,no-port-forwarding,no-X11-forwarding,no-user-rc 
```

## 4. Установка SSH ключа

```bash
# Создать .ssh директорию для subaccount
ssh -p 23 uXXXXXX-sub1@uXXXXXX-sub1.your-storagebox.de mkdir .ssh

# Скопировать публичный ключ
scp -P 23 ~/.ssh/mailcow_backup.pub uXXXXXX-sub1@uXXXXXX-sub1.your-storagebox.de:.ssh/authorized_keys
```

## 5. Безопасность

1. **Отключить External reachability** для subaccount
2. **Проверить подключение:**
   ```bash
   ssh -p 23 -i ~/.ssh/mailcow_backup uXXXXXX-sub1@uXXXXXX-sub1.your-storagebox.de
   # Должно выполнить только команду borg serve
   ```

## 6. Подготовка секретов для Bitwarden

```bash
# Конвертировать приватный ключ в base64
echo $(cat ~/.ssh/mailcow_backup | base64 -w 0)
```

**Сохранить в Bitwarden:**
- Username: `uXXXXXX-sub1`
- Password: пароль от subaccount  
- Host: `uXXXXXX-sub1.your-storagebox.de`
- Private Key (base64): результат команды выше

## 7. Структура папок в Storage Box

```
/home/
├── mail/
│   ├── mailcow-backups/     # Основные бэкапы
│   └── restore-temp/        # Временные файлы для восстановления
└── other-projects/          # Другие проекты
    ├── mattermost/
    └── nextcloud/
```

## 8. Мониторинг бэкапов

Настроить [healthchecks.io](https://healthchecks.io) для мониторинга:
1. Создать новый check
2. Скопировать ping URL
3. Добавить в Bitwarden как "HealthChecks MailCow Backup"
