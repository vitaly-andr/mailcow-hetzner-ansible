# 🔍 SEAFILE ТЕХНИЧЕСКАЯ ДИАГНОСТИКА

## ВЫЯВЛЕННЫЕ КРИТИЧЕСКИЕ ПРОБЛЕМЫ:

### ❌ **ПРОБЛЕМА 1: Docker Compose Structure**
```yaml
# ТЕКУЩАЯ НЕПРАВИЛЬНАЯ СТРУКТУРА:
# ansible/roles/seafile/tasks/main.yml создает:
- seafile-server.yml  # ❌ Отдельный файл
- seadoc.yml         # ❌ Отдельный файл  
- .env               # ❌ Переменные не используются правильно

# НА СЕРВЕРЕ СОЗДАЕТСЯ:
/opt/seafile/docker-compose.yml  # ❌ Конфликт структур
```

### ❌ **ПРОБЛЕМА 2: Port Mapping**
```yaml
# ANSIBLE TEMPLATE (строка 54):
ports:
  - "8000:80"    # ❌ Контейнер слушает внутренний порт 80

# NGINX CONFIG (строка 316):  
upstream seafile_backend {
    server 127.0.0.1:8000 fail_timeout=0;  # ❌ Пытается подключиться к 8000
}

# РЕАЛЬНОСТЬ НА СЕРВЕРЕ:
Container seafile: 80/tcp -> 0.0.0.0:8000  # Реально мапится правильно
```

### ❌ **ПРОБЛЕМА 3: Redis Authentication**
```bash
# MAILCOW REDIS (из логов):
REDISPASS=75GOZw5hKnwxsEcIdWIUA5pLWd3
REDIS_PORT=127.0.0.1:7654

# SEAFILE CONFIG (.env):
REDIS_PASSWORD=                    # ❌ ПУСТОЙ!
REDIS_HOST=redis-mailcow           # ❌ Неправильный хост
REDIS_PORT=6379                    # ❌ Неправильный порт
```

### ❌ **ПРОБЛЕМА 4: Network Configuration**
```yaml
# SEAFILE COMPOSE:
networks:
  seafile-net:
    external: true
    name: mailcowdockerized_mailcow-network  # ✅ Правильно

# НО В ANSIBLE:
- name: Connect containers to MailCow network for proper communication
  shell: |
    docker network connect mailcowdockerized_mailcow-network seafile 2>/dev/null || true
```
**Проблема**: Двойное подключение к сети + неправильные хосты для Redis/MySQL

### ❌ **ПРОБЛЕМА 5: Nginx Configuration Priority**
```bash
# ИЗ ЛОГОВ:
MailCow Response (first 200 chars): <!DOCTYPE html><html lang="en-gb">
Seafile Response (first 200 chars): <!DOCTYPE html><html lang="en-gb">
# ↑ ИДЕНТИЧНЫЕ ОТВЕТЫ = Nginx показывает MailCow на обоих доменах
```

### ❌ **ПРОБЛЕМА 6: Container Startup Sequence**
```bash
# ИЗ ЛОГОВ:
Error happened during creating seafile admin.
Seahub is started
Page unavailable - Sorry, but the requested page is unavailable due to a server hiccup.
```

---

## ✅ **ТЕХНИЧЕСКОЕ РЕШЕНИЕ:**

### 🎯 **РЕШЕНИЕ 1: Unified Docker Compose**
```yaml
# Создать один правильный docker-compose.yml:
version: '3.8'
services:
  seafile:
    image: seafileltd/seafile-mc:13.0-latest
    container_name: seafile
    restart: unless-stopped
    ports:
      - "127.0.0.1:8000:80"        # ✅ Только localhost
      - "127.0.0.1:8082:8082"      # ✅ Fileserver port  
    networks:
      - mailcow-network             # ✅ Прямое подключение
```

### 🎯 **РЕШЕНИЕ 2: Redis Integration**
```bash
# Получить реальные данные MailCow Redis:
REDIS_HOST=mailcowdockerized-redis-mailcow-1  # ✅ Container name в сети
REDIS_PORT=6379                               # ✅ Внутренний порт
REDIS_PASSWORD=75GOZw5hKnwxsEcIdWIUA5pLWd3    # ✅ Реальный пароль
```

### 🎯 **РЕШЕНИЕ 3: MySQL Integration**  
```bash
# Использовать имя контейнера в сети:
SEAFILE_MYSQL_DB_HOST=mailcowdockerized-mysql-mailcow-1  # ✅ Container name
```

### 🎯 **РЕШЕНИЕ 4: Nginx Server Block Priority**
```nginx
# Файл: /opt/mailcow-dockerized/data/conf/nginx/01-seafile.conf
server {
    listen 443 ssl http2;
    server_name files-sputnik.andrianoff.online;  # ✅ Точное совпадение
    
    # ✅ Прямое подключение к localhost
    location / {
        proxy_pass http://127.0.0.1:8000;
    }
}
```

### 🎯 **РЕШЕНИЕ 5: Startup Sequence**
```yaml
1. Stop all existing containers
2. Create databases + user
3. Start MySQL/Redis (ensure running)  
4. Deploy correct docker-compose.yml
5. Wait for Seafile initialization
6. Deploy Nginx config
7. Test both domains separately
```

---

## 📋 **ДЕТАЛЬНЫЙ ПЛАН ИСПРАВЛЕНИЯ:**

### 🔧 **STEP 1: Clean Current State**
- [ ] Stop all Seafile containers
- [ ] Remove broken docker-compose files
- [ ] Clean Nginx config

### 🔧 **STEP 2: Database Preparation** 
- [ ] Verify MailCow databases accessible
- [ ] Create Seafile databases with correct encoding
- [ ] Test database connections

### 🔧 **STEP 3: Network & Redis Setup**
- [ ] Get real MailCow Redis credentials
- [ ] Test network connectivity between containers
- [ ] Configure Redis connection

### 🔧 **STEP 4: Docker Compose Rebuild**
- [ ] Create single correct docker-compose.yml
- [ ] Set proper port mapping (127.0.0.1 only)
- [ ] Configure environment variables

### 🔧 **STEP 5: Nginx Configuration**
- [ ] Create priority Nginx config (01-seafile.conf)
- [ ] Remove conflicting server_name entries
- [ ] Test syntax and reload

### 🔧 **STEP 6: Integration Testing**
- [ ] Test mail.andrianoff.online → MailCow
- [ ] Test files-sputnik.andrianoff.online → Seafile  
- [ ] Verify admin login works
- [ ] Test file operations

---

## 🚨 **КРИТИЧЕСКИЕ МОМЕНТЫ:**

1. **НЕ ЛОМАТЬ MAILCOW** - тестировать каждое изменение Nginx
2. **ПОРЯДОК ЗАПУСКА** - сначала база данных, потом контейнеры
3. **NETWORK ISOLATION** - использовать только internal docker network
4. **SSL CERTIFICATES** - убедиться что файлы доступны в контейнере
5. **PORT CONFLICTS** - только localhost mapping, не 0.0.0.0

---

**STATUS**: Анализ завершен ✅
**NEXT**: Начать исправление с очистки текущего состояния
