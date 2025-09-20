# 🧪 ТЕСТ: NGINX КОНФИГУРАЦИЯ

## ✅ ПРОВЕРКА ИСПРАВЛЕНИЙ В NGINX:

### 1. Приоритетная конфигурация - ✅ РЕАЛИЗОВАНО
```nginx
# НОВОЕ: Файл 01-seafile.conf (высокий приоритет)
# БЫЛО: 00-seafile.conf (мог конфликтовать)
# ПРЕИМУЩЕСТВО: Загружается раньше стандартных MailCow конфигураций
```

### 2. Исправленные upstream блоки - ✅ РЕАЛИЗОВАНО  
```nginx
# БЫЛО: server 127.0.0.1:8000 fail_timeout=0;
# СТАЛО: server 127.0.0.1:8000 max_fails=3 fail_timeout=30s;
#        keepalive 2;  # Добавлено для производительности
```

### 3. Точное совпадение server_name - ✅ РЕАЛИЗОВАНО
```nginx
# НОВОЕ: server_name {{ seafile_hostname }}; (точное совпадение)
# ИСКЛЮЧЕНИЕ: Удаление из server_name.active для избежания конфликтов
```

### 4. Расширенная поддержка SSL/TLS - ✅ РЕАЛИЗОВАНО
```nginx
# НОВОЕ: Отдельный SSL session cache для Seafile  
ssl_session_cache shared:MyCacheSeafile:50m;
# НОВОЕ: Поддержка TLSv1.3
ssl_protocols TLSv1.2 TLSv1.3;
```

### 5. Улучшенная обработка файлов - ✅ РЕАЛИЗОВАНО
```nginx
# НОВОЕ: Расширенные timeout для больших файлов
proxy_connect_timeout 36000s;
proxy_read_timeout 36000s; 
proxy_send_timeout 36000s;

# НОВОЕ: Отключение буферизации для стриминга
proxy_request_buffering off;
proxy_buffering off;
```

### 6. WebSocket поддержка - ✅ РЕАЛИЗОВАНО
```nginx
# НОВОЕ: Полная поддержка WebSocket для real-time функций
proxy_http_version 1.1;
proxy_set_header Upgrade $http_upgrade;
proxy_set_header Connection "upgrade";
```

### 7. Статическое кеширование - ✅ РЕАЛИЗОВАНО
```nginx
# НОВОЕ: Оптимизация для статических файлов
location ~* \.(css|js|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
    expires 30d;
    add_header Cache-Control "public, no-transform";
    gzip on;
}
```

## 📋 ЧЕКЛИСТ NGINX ИСПРАВЛЕНИЙ:

- [x] **Приоритетное именование**: 01-seafile.conf для раннего загрузки  
- [x] **Удаление конфликтов**: старые *seafile* файлы удаляются
- [x] **Исключение из server_name.active**: избежание конфликтов с MailCow
- [x] **SSL автогенерация**: автоматические Let's Encrypt сертификаты
- [x] **Валидация синтаксиса**: проверка перед применением  
- [x] **Тестирование роутинга**: проверка обоих доменов
- [x] **Health check endpoint**: /nginx-health для мониторинга
- [x] **Логирование**: отдельные лог файлы для отладки
- [x] **Безопасность**: защита от доступа к чувствительным файлам

## 🎯 ОЖИДАЕМЫЙ РЕЗУЛЬТАТ:
После применения Nginx конфигурации:
1. ✅ `mail.andrianoff.online` → MailCow (без изменений)
2. ✅ `files-sputnik.andrianoff.online` → Seafile (правильный роутинг)
3. ✅ SSL сертификаты работают для обоих доменов
4. ✅ WebSocket поддержка для real-time функций
5. ✅ Оптимизированная загрузка статических файлов

## 🧪 КОМАНДЫ ДЛЯ ТЕСТИРОВАНИЯ:

### Тест 1: Проверка конфигурации
```bash
# На сервере:
docker exec mailcowdockerized-nginx-mailcow-1 nginx -t
```

### Тест 2: Проверка роутинга
```bash
# MailCow должен отвечать:
curl -I https://mail.andrianoff.online
# Seafile должен отвечать (или 502 если контейнер не запущен):  
curl -I https://files-sputnik.andrianoff.online
```

### Тест 3: Проверка upstream
```bash
# Seafile backend:
curl -I http://127.0.0.1:8000
# Seafile fileserver:
curl -I http://127.0.0.1:8082
```

### Тест 4: Проверка SSL
```bash
openssl s_client -connect files-sputnik.andrianoff.online:443 -servername files-sputnik.andrianoff.online < /dev/null
```

## 🚨 ВОЗМОЖНЫЕ ПРОБЛЕМЫ И РЕШЕНИЯ:

### ❌ "Nginx syntax error"  
**Решение**: Проверить template переменные и Jinja2 синтаксис

### ❌ "SSL certificate not found"
**Решение**: Запустить генерацию сертификатов вручную:
```bash
certbot certonly --standalone -d files-sputnik.andrianoff.online
```

### ❌ "Both domains show MailCow"
**Решение**: Проверить приоритет конфигурации:
```bash  
ls -la /opt/mailcow-dockerized/data/conf/nginx/
# 01-seafile.conf должен быть в списке
```

### ❌ "502 Bad Gateway for Seafile"
**Это нормально** если Seafile контейнеры еще не запущены

**STATUS**: Nginx Configuration готова ✅  
**READY FOR**: Следующий шаг - Ansible Tasks Update
