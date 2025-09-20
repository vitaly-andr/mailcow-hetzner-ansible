# Секреты для создания в Bitwarden

## 📝 Чек-лист секретов для MailCow

### 1. ✅ **Hetzner Storage Box MailCow** (Login)
```
Type: Login
Name: Hetzner Storage Box MailCow
Username: u491413-sub3
Password: [пароль от subaccount - введите вручную]
URI: ssh://u491413-sub3.your-storagebox.de:23
Notes: MailCow backup storage subaccount
```

### 2. ✅ **MailCow Admin Password** (Login)
```
Type: Login
Name: MailCow Admin Password
Username: admin
Password: [создайте сильный пароль, например: MailCow2024!Admin#]
URI: https://mail.andrianoff.online
Notes: MailCow web interface admin password
```

### 3. ✅ **MailCow Backup Passphrase** (Login)
```
Type: Login
Name: MailCow Backup Passphrase
Username: mailcow-backup
Password: [создайте сильный пароль, например: MailCow2024!SecureBackup#]
Notes: Passphrase for encrypting MailCow backups with Borg
```

### 3. ✅ **MailCow Backup SSH Key** (Secure Note)
```
Type: Secure Note
Name: MailCow Backup SSH Key
Note: LS0tLS1CRUdJTiBPUEVOU1NIIFBSSVZBVEUgS0VZLS0tLS0KYjNCbGJuTnphQzFyWlhrdGRqRUFBQUFBQkc1dmJtVUFBQUFFYm05dVpRQUFBQUFBQUFBQkFBQUFNd0FBQUF0emMyZ3RaVwpReU5UVXhPUUFBQUNCMFVYb2l5Wm5RRFd1eGo4UWtuVmdGQzdWUlJFRkY2d0VqaDdVenB0TVcwUUFBQUtqUEN0Nkh6d3JlCmh3QUFBQXR6YzJndFpXUXlOVFV4T1FBQUFDQjBVWG9peVpuUURXdXhqOFFrblZnRkM3VlJSRUZGNndFamg3VXpwdE1XMFEKQUFBRURlclBuV1J3cFJjVUYzMk45eFVWK2wyMlNKR3RnN3JBSmgvM05ZMGNuUjZIUlJlaUxKbWRBTmE3R1B4Q1NkV0FVTAp0VkZFUVVYckFTT0h0VE9tMHhiUkFBQUFKVzFoYVd4amIzY3RZbUZqYTNWd1FHMWhhV3d1WVc1a2NtbGhibTltWmk1dmJtCnhwYm1VPQotLS0tLUVORCBPUEVOU1NIIFBSSVZBVEUgS0VZLS0tLS0K
```

### 4. ⚠️ **HealthChecks MailCow Backup** (Login) - ПРОПУСТИТЬ ЕСЛИ НЕ НУЖНО
```
Type: Login
Name: HealthChecks MailCow Backup
Username: mailcow-backup
URI: https://hc-ping.com/your-uuid-here
Notes: Webhook для мониторинга бэкапов MailCow (создать только если используете healthchecks.io)
```

### 5. ✅ **MailCow Server SSH Key** (Secure Note)
```
Type: Secure Note
Name: MailCow Server SSH Key
Note: ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHRReiLJmdANa7GPxCSdWAULtVFEQUXrASOHtTOm0xbR mailcow-backup@mail.andrianoff.online
```

## 🚀 После создания секретов:

1. **Экспорт секретов:**
   ```bash
   source scripts/bw-unlock.sh
   source scripts/export-mailcow-secrets.sh
   source .env
   ```

2. **Развертывание:**
   ```bash
   # Настроить inventory
   cp inventory-existing.yml inventory.yml
   # Отредактировать IP сервера: 157.180.72.27
   
   # Настроить конфигурацию
   cp config-existing-server.yml config.yml
   
   # Развернуть
   ansible-playbook ansible/site-existing-server.yml --extra-vars "@config.yml"
   ```

## 🔒 Безопасность:

- ✅ SSH ключ работает только с IP: `157.180.72.27`
- ✅ Ограничен только командой `borg serve --append-only`
- ✅ Доступ только к папке `/home/mail/`
- ✅ Режим append-only (нельзя удалять бэкапы)

## 📁 Структура Storage Box:

```
/home/mail/
├── mailcow-backups/     # Основные бэкапы MailCow
└── restore-temp/        # Временные файлы для восстановления
```

## ⚡ Следующие шаги:

1. Создать все секреты в Bitwarden
2. Отключить "External reachability" для subaccount
3. Настроить inventory.yml с IP сервера
4. Запустить развертывание MailCow
