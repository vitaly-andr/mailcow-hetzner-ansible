# 📸 Thumbnail Server Setup Plan

## 📋 **Цель**
Добавить Thumbnail Server для поддержки превью PDF, изображений и видео в Seafile согласно [официальной документации](https://manual.seafile.com/13.0/extension/thumbnail-server/).

## 🔍 **Проблема**
- PDF файлы показывают "Неизвестная кодировка файла"
- Запросы `/thumbnail/.../create/?...pdf` возвращают 400 ошибку
- Отсутствует компонент thumbnail-server

## 📖 **Официальная документация**
- Базовый файл: `https://manual.seafile.com/13.0/repo/docker/thumbnail-server.yml`
- Поддерживает: **images, videos, PDFs and other file types**
- Единственная настройка в `seahub_settings.py`: `ENABLE_VIDEO_THUMBNAIL = True`

## 🔧 **План реализации**

### 1. **Интеграция в docker-compose.yml**
```yaml
# Добавить в ansible/roles/seafile/templates/docker-compose.yml.j2
thumbnail-server:
  image: seafileltd/thumbnail-server:{{ seafile_version }}
  container_name: thumbnail-server
  restart: unless-stopped  # Как у нас везде
  
  volumes:
    - {{ seafile_install_path }}/seafile-data:/shared
    
  environment:
    - TIME_ZONE=Europe/Moscow
    - SEAFILE_MYSQL_DB_HOST=mailcowdockerized-mysql-mailcow-1
    - SEAFILE_MYSQL_DB_PORT=3306
    - SEAFILE_MYSQL_DB_USER={{ seafile_db_user }}
    - SEAFILE_MYSQL_DB_PASSWORD={{ seafile_db_password }}
    - SEAFILE_MYSQL_DB_CCNET_DB_NAME={{ seafile_db_ccnet_name }}
    - SEAFILE_MYSQL_DB_SEAFILE_DB_NAME={{ seafile_db_name }}
    - JWT_PRIVATE_KEY={{ seadoc_jwt_secret }}
    - SITE_ROOT=/
    - INNER_SEAHUB_SERVICE_URL=http://seafile
    - SEAF_SERVER_STORAGE_TYPE=s3
    - S3_COMMIT_BUCKET={{ seafile_s3_bucket }}
    - S3_FS_BUCKET={{ seafile_s3_bucket }}
    - S3_BLOCK_BUCKET={{ seafile_s3_bucket }}
    - S3_KEY_ID={{ seafile_s3_access_key }}
    - S3_SECRET_KEY={{ seafile_s3_secret_key }}
    - S3_USE_V4_SIGNATURE=true
    - S3_AWS_REGION={{ seafile_s3_region }}
    - S3_HOST={{ seafile_s3_endpoint | regex_replace('https?://') }}
    - S3_USE_HTTPS=true
    - S3_PATH_STYLE_REQUEST=true
    - S3_SSE_C_KEY=
    
  networks:
    - mailcow-network
    
  depends_on:
    seafile:
      condition: service_healthy
```

### 2. **Nginx конфигурация**
```nginx
# Добавить upstream в nginx-seafile.conf.j2
upstream thumbnail_backend {
    server thumbnail-server:80 max_fails=3 fail_timeout=30s;
    keepalive 2;
}

# Добавить location
location /thumbnail/ {
    proxy_pass http://thumbnail_backend/;
    proxy_redirect off;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Host $server_name;
    proxy_set_header X-Forwarded-Proto $scheme;
    
    client_max_body_size 100m;
}
```

### 3. **Seahub настройки**
```python
# Добавить в seahub_settings.py (единственная официальная настройка)
ENABLE_VIDEO_THUMBNAIL = True
```

### 4. **Переменные для проверки**
Убедиться, что у нас есть все переменные:
- `{{ seafile_db_ccnet_name }}` - нужно добавить в defaults
- `{{ seafile_db_seafile_name }}` - нужно добавить в defaults

### 5. **Healthcheck**
```yaml
healthcheck:
  test: ["CMD-SHELL", "curl -f http://localhost/ping || exit 1"]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 60s
```

## ✅ **Ожидаемый результат**
- PDF файлы будут показывать превью вместо "Неизвестная кодировка"
- Поддержка превью для всех изображений и видео
- Запросы `/thumbnail/` будут возвращать 200 OK

## 🧪 **Тестирование**
1. Проверить логи: `docker logs thumbnail-server`
2. Проверить healthcheck: `curl http://localhost/thumbnail/ping`
3. Попробовать открыть PDF файл в Seafile
4. Проверить логи Nginx: `grep thumbnail /var/log/nginx/seafile-access.log`

## 📝 **Файлы для изменения**
- `ansible/roles/seafile/templates/docker-compose.yml.j2`
- `ansible/roles/seafile/templates/nginx-seafile.conf.j2`
- `ansible/roles/seafile/defaults/main.yml` (добавить переменные БД)
- Добавить настройку в seahub_settings.py

## ✅ **Проверка переменных - ВСЕ ЕСТЬ!**

### **Переменные, которые у нас УЖЕ есть:**
- ✅ `{{ seafile_version }}` = `"13.0-latest"`
- ✅ `{{ seafile_db_user }}` = переменная есть
- ✅ `{{ seafile_db_password }}` = переменная есть  
- ✅ `{{ seafile_db_ccnet_name }}` = переменная есть
- ✅ `{{ seafile_db_name }}` = переменная есть (это seafile_db)
- ✅ `{{ seadoc_jwt_secret }}` = переменная есть
- ✅ S3 переменные: `{{ seafile_s3_access_key }}`, `{{ seafile_s3_secret_key }}`, etc.

### **Исправления в плане:**
1. **Версия:** Можем оставить `unless-stopped` как у нас везде
2. **Переменные S3:** Использовать наши `seafile_s3_*` вместо `s3_*`
3. **DB переменная:** `{{ seafile_db_name }}` вместо `{{ seafile_db_seafile_name }}`

## 🚀 **Готовая конфигурация:**

```yaml
thumbnail-server:
  image: seafileltd/thumbnail-server:{{ seafile_version }}
  container_name: thumbnail-server
  restart: unless-stopped  # Как у нас везде
  
  volumes:
    - {{ seafile_install_path }}/seafile-data:/shared
    
  environment:
    - TIME_ZONE=Europe/Moscow
    - SEAFILE_MYSQL_DB_HOST=mailcowdockerized-mysql-mailcow-1
    - SEAFILE_MYSQL_DB_PORT=3306
    - SEAFILE_MYSQL_DB_USER={{ seafile_db_user }}
    - SEAFILE_MYSQL_DB_PASSWORD={{ seafile_db_password }}
    - SEAFILE_MYSQL_DB_CCNET_DB_NAME={{ seafile_db_ccnet_name }}
    - SEAFILE_MYSQL_DB_SEAFILE_DB_NAME={{ seafile_db_name }}
    - JWT_PRIVATE_KEY={{ seadoc_jwt_secret }}
    - SITE_ROOT=/
    - INNER_SEAHUB_SERVICE_URL=http://seafile
    - SEAF_SERVER_STORAGE_TYPE=s3
    - S3_COMMIT_BUCKET={{ seafile_s3_bucket }}
    - S3_FS_BUCKET={{ seafile_s3_bucket }}
    - S3_BLOCK_BUCKET={{ seafile_s3_bucket }}
    - S3_KEY_ID={{ seafile_s3_access_key }}
    - S3_SECRET_KEY={{ seafile_s3_secret_key }}
    - S3_USE_V4_SIGNATURE=true
    - S3_AWS_REGION={{ seafile_s3_region }}
    - S3_HOST={{ seafile_s3_endpoint | regex_replace('https?://') }}
    - S3_USE_HTTPS=true
    - S3_PATH_STYLE_REQUEST=true
    - S3_SSE_C_KEY=
    
  networks:
    - mailcow-network
    
  depends_on:
    seafile:
      condition: service_healthy
```

**Все переменные проверены - можем приступать!** 🎯
