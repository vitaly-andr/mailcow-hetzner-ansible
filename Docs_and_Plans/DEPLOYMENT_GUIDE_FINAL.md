# 🚀 SEAFILE + MAILCOW ФИНАЛЬНОЕ РУКОВОДСТВО ПО РАЗВЕРТЫВАНИЮ

## 📋 КРАТКОЕ ОПИСАНИЕ ИСПРАВЛЕНИЙ

Были исправлены все **5 критических проблем** из первоначального анализа:

✅ **Docker Compose Structure** - Единая структура с правильными портами  
✅ **Redis Integration** - Автоматическое получение пароля из MailCow  
✅ **Network Configuration** - Правильные имена контейнеров и сети  
✅ **Nginx Routing** - Приоритетная конфигурация без конфликтов  
✅ **Startup Sequence** - Фазовое развертывание с dependency management  

---

## 🛠️ ЧТО БЫЛО ИСПРАВЛЕНО

### ❌ **БЫЛО (проблемы):**
- Порт 8000 не отвечал (502 Bad Gateway)
- Оба домена показывали MailCow
- Redis без пароля (соединение отклонялось)
- Неправильные имена хостов MySQL/Redis
- Конфликтующие Nginx конфигурации

### ✅ **СТАЛО (решения):**
- Правильный port mapping с localhost binding
- Раздельный роутинг доменов с приоритетом
- Автоматическое получение Redis пароля из MailCow
- Использование полных имен контейнеров в Docker сети
- Приоритетная Nginx конфигурация (01-seafile.conf)

---

## 🚀 ПОШАГОВОЕ РАЗВЕРТЫВАНИЕ

### ⚠️ **ПОДГОТОВКА** (обязательно!)

1. **Убедитесь что MailCow работает:**
```bash
cd /opt/mailcow-dockerized
docker compose ps
# Все контейнеры должны быть Running
```

2. **Проверьте доступность сервера:**
```bash
curl -I https://mail.andrianoff.online
# Должен возвращать 200 OK
```

3. **🔑 КРИТИЧЕСКИ ВАЖНО: Загрузите переменные окружения:**
```bash
# В каждой новой сессии терминала выполняйте:
source scripts/bw-unlock.sh          # Разблокировать Bitwarden
scripts/export-seafile-secrets.sh    # Экспортировать секреты
source .env                          # Загрузить переменные
```

### 🔍 **ДИАГНОСТИКА ПРОБЛЕМ**

Если развертывание не удается, используйте диагностический скрипт:

```bash
# Создайте диагностический скрипт
cat > scripts/diagnose-seafile.sh << 'EOF'
#!/bin/bash
echo "🔍 Seafile Deployment Diagnostic"
echo "================================"

# 1. Проверка переменных окружения
echo "📋 1. Checking environment variables..."
if [ -z "$BW_SESSION" ]; then
    echo "❌ BW_SESSION not set - Run: source scripts/bw-unlock.sh"
    MISSING_ENV=true
else
    echo "✅ BW_SESSION is set"
fi

if [ ! -f ".env" ]; then
    echo "❌ .env file not found - Run: scripts/export-seafile-secrets.sh"
    MISSING_ENV=true
else
    echo "✅ .env file exists ($(wc -l < .env) lines)"
fi

# 2. Проверка Bitwarden
echo ""
echo "🔐 2. Checking Bitwarden status..."
STATUS=$(bw status 2>/dev/null | jq -r .status 2>/dev/null || echo "error")
echo "Status: $STATUS"
if [ "$STATUS" != "unlocked" ]; then
    echo "❌ Bitwarden not unlocked"
    MISSING_ENV=true
fi

# 3. Проверка MailCow зависимостей
echo ""
echo "🐳 3. Checking MailCow dependencies..."
MYSQL_STATUS=$(docker inspect mailcowdockerized-mysql-mailcow-1 --format='{{.State.Status}}' 2>/dev/null || echo "not_found")
REDIS_STATUS=$(docker inspect mailcowdockerized-redis-mailcow-1 --format='{{.State.Status}}' 2>/dev/null || echo "not_found")
echo "MySQL container: $MYSQL_STATUS"
echo "Redis container: $REDIS_STATUS"

# 4. Проверка контейнеров Seafile
echo ""
echo "🐠 4. Current Seafile containers:"
docker ps -a --filter "name=seafile" --format "table {{.Names}}\t{{.Status}}"

# 5. Логи контейнеров
echo ""
echo "📋 5. Container logs:"
if docker ps -a | grep -q "seafile.*"; then
    echo "--- Seafile logs (last 10 lines) ---"
    docker logs seafile --tail 10 2>/dev/null || echo "No seafile logs"
fi

# 6. Рекомендации
echo ""
echo "📊 RECOMMENDATIONS:"
if [ "$MISSING_ENV" = "true" ]; then
    echo "🔴 CRITICAL: Fix environment variables first!"
    echo "   1. source scripts/bw-unlock.sh"
    echo "   2. scripts/export-seafile-secrets.sh" 
    echo "   3. source .env"
fi

if [ "$MYSQL_STATUS" != "running" ] || [ "$REDIS_STATUS" != "running" ]; then
    echo "🔴 CRITICAL: MailCow dependencies not running!"
    echo "   cd /opt/mailcow-dockerized && docker compose up -d"
fi

echo ""
echo "🚀 Next: Clean containers and redeploy"
echo "   docker compose down --remove-orphans"
echo "   ansible-playbook -v -i inventory.yml -e @config-existing-server.yml ansible/seafile.yml"
EOF

chmod +x scripts/diagnose-seafile.sh

# Запустите диагностику
./scripts/diagnose-seafile.sh
```

### 🔄 **БЫСТРОЕ ВОССТАНОВЛЕНИЕ ПЕРЕМЕННЫХ**

```bash
# Создайте скрипт быстрого восстановления
cat > scripts/restore-env.sh << 'EOF'
#!/bin/bash
echo "🔄 Restoring Seafile environment..."

# 1. Разблокировать Bitwarden
echo "🔐 Unlocking Bitwarden..."
source scripts/bw-unlock.sh || exit 1

# 2. Экспортировать секреты
echo "📤 Exporting secrets..."
scripts/export-seafile-secrets.sh || exit 1

# 3. Загрузить переменные
echo "📥 Loading environment..."
source .env

# 4. Проверить критические переменные
echo "✅ Verifying variables:"
echo "SEAFILE_SERVER_HOSTNAME: ${SEAFILE_SERVER_HOSTNAME:-NOT_SET}"
echo "SEAFILE_MYSQL_DB_PASSWORD: ${SEAFILE_MYSQL_DB_PASSWORD:+SET}"
echo "INIT_SEAFILE_ADMIN_PASSWORD: ${INIT_SEAFILE_ADMIN_PASSWORD:+SET}"

echo ""
echo "✅ Environment restored! Ready for deployment."
EOF

chmod +x scripts/restore-env.sh

# Используйте для быстрого восстановления
./scripts/restore-env.sh
```

### 📋 **ОСНОВНОЕ РАЗВЕРТЫВАНИЕ**

```bash
# 1. Убедитесь что переменные загружены
./scripts/restore-env.sh

# 2. Запустите развертывание
ansible-playbook -v -i inventory.yml -e @config-existing-server.yml ansible/seafile.yml

# 3. Если есть ошибки - очистите и повторите
cd /opt/seafile
docker compose down --remove-orphans
cd ~/Development/MailCow
ansible-playbook -v -i inventory.yml -e @config-existing-server.yml ansible/seafile.yml
```

---

## ⚠️ **ТИПИЧНЫЕ ПРОБЛЕМЫ И РЕШЕНИЯ**

### 🔴 **Проблема: "container seafile is unhealthy"**
**Причина:** Переменные окружения не загружены после перезапуска терминала

**Решение:**
```bash
# ВСЕГДА выполняйте перед развертыванием:
source scripts/bw-unlock.sh
scripts/export-seafile-secrets.sh  
source .env
```

### 🔴 **Проблема: "dependency failed to start"**
**Причина:** MailCow контейнеры не запущены

**Решение:**
```bash
ssh root@157.180.72.27
cd /opt/mailcow-dockerized
docker compose up -d
```

### 🔴 **Проблема: Redis connection refused**
**Причина:** Неправильный пароль Redis

**Решение:** Ansible автоматически извлекает пароль из `mailcow.conf`

---

## 🎯 **ПРОВЕРКА УСПЕШНОГО РАЗВЕРТЫВАНИЯ**

```bash
# 1. Проверьте статус контейнеров
ssh root@157.180.72.27
cd /opt/seafile
docker compose ps

# Ожидаемый результат:
# NAME      IMAGE                              STATUS
# seafile   seafileltd/seafile-mc:13.0-latest  Up (healthy)
# seadoc    seafileltd/sdoc-server:2.0-latest  Up (healthy)

# 2. Проверьте доступность
curl -I https://files-sputnik.andrianoff.online
# Должен возвращать 200 OK

# 3. Проверьте логи
docker logs seafile --tail 20
```

---

## 🔧 **ВАЖНЫЕ ЗАМЕТКИ**

### 💡 **Переменные окружения**
- **КРИТИЧЕСКИ ВАЖНО:** Переменные окружения пропадают при перезапуске терминала
- **ВСЕГДА** загружайте их заново: `./scripts/restore-env.sh`
- Проверяйте статус Bitwarden: `bw status`

### 🐳 **Docker контейнеры**
- Seafile использует healthcheck с 120s start_period
- При ошибках всегда очищайте: `docker compose down --remove-orphans`
- Логи помогают диагностировать: `docker logs seafile`

### 🌐 **Сеть**
- Seafile подключается к сети MailCow: `mailcowdockerized_mailcow-network`
- Использует полные имена контейнеров: `mailcowdockerized-mysql-mailcow-1`
- Порты привязаны к localhost: `127.0.0.1:8000:80`

---

## 🚀 **ФИНАЛЬНАЯ КОМАНДА РАЗВЕРТЫВАНИЯ**

```bash
# Полная последовательность для гарантированного успеха:
cd ~/Development/MailCow
./scripts/restore-env.sh
ansible-playbook -v -i inventory.yml -e @config-existing-server.yml ansible/seafile.yml
```

**Результат:** Seafile доступен на `https://files-sputnik.andrianoff.online` 🎉
