# 🖼️ CUSTOM THUMBNAIL SERVER ДЛЯ ARM - ЗАМЕНА SEAFILE THUMBNAIL-SERVER

## 📋 ОБЗОР ПРОБЛЕМЫ

**Проблема:** Seafile `thumbnail-server` не поддерживает ARM архитектуру
- ❌ `exec format error` - образ только для x86_64
- ❌ Эмуляция x86 не работает на сервере
- ❌ Нет официальных ARM образов

**Решение:** Создать собственный thumbnail сервис на Python + ImageMagick
- ✅ Нативная ARM производительность 
- ✅ Полная совместимость с Seafile API
- ✅ Умное кеширование превью
- ✅ Поддержка PDF, изображений, видео

---

## 🔍 АНАЛИЗ API SEAFILE

### **Запросы от веб-интерфейса:**
```http
GET /thumbnail/create?path=/документы/файл.pdf&size=200    ← Основной API
GET /thumbnail/images/resize/200/documents/file.pdf        ← Альтернативный  
GET /thumbnail/ping                                        ← Health check
```

### **Ожидаемый ответ:**
```http
HTTP/200 OK
Content-Type: image/jpeg
Content-Length: 15420

[JPEG image data - превью первой страницы PDF]
```

### **Nginx маршрутизация:**
```nginx
# В nginx-seafile.conf.j2
location /thumbnail/ {
    proxy_pass http://thumbnail_backend/;  # ← Все запросы сюда
    proxy_redirect off;
    # ... proxy headers
}
```

---

## ��️ СТРУКТУРА ФАЙЛОВ
```
