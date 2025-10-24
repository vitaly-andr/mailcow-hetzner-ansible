# 🚀 SERVICE SEPARATION PLAN - НОВЫЙ ПОДХОД
## **Создание второго mail сервера с изначально разделенными сервисами**

---

## 💡 ИЗМЕНЕНИЕ СТРАТЕГИИ

### **❌ Старый подход (отклонен):**
- Миграция существующего сервера
- Риски для работающей системы
- Сложная процедура разделения

### **✅ Новый подход (принят):**
- **Создание нового сервера** для нового домена
- **Изначально правильная архитектура** с разделенными сервисами
- **Безопасность** - не трогаем работающий сервер
- **Возможность восстановления** из snapshot при необходимости
- **Отдельный Git репозиторий** `git@github.com:vitaly-andr/portal-main.git`

---

## 📊 РЕСУРСЫ СЕРВЕРА (50 пользователей)

### **🖥️ Рекомендуемые характеристики:**
```yaml
server_specs:
  ram: "16GB"           # Рекомендуемо (минимум 8GB)  
  cpu: "4 cores 2GHz+"  # Хорошая производительность
  disk: "100GB SSD"     # 20GB система + 80GB данные
  bandwidth: "Unlimited"
  os: "Debian 11-13 / Ubuntu 22.04+"

optimization_tips:
  skip_clamd: true      # Экономия 2-3GB RAM (отключить ClamAV)
  skip_fts: false       # Поиск полнотекстовый оставляем
```

---

## 🏗️ НОВАЯ АРХИТЕКТУРА - ИЗНАЧАЛЬНО РАЗДЕЛЕННАЯ

```
┌─────────────────────────────────────────────────────────────┐
│                    NEW SERVER                               │
│                                                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │   NGINX     │  │   REDIS     │  │      MySQL          │ │
│  │ (Standalone)│  │(Standalone) │  │   (Standalone)      │ │
│  │             │  │             │  │                     │ │
│  │Port: 80,443 │  │Port: 6379   │  │Port: 3306          │ │
│  │SSL: Auto    │  │Auth: Pass   │  │Multi-DB Support     │ │
│  └─────────────┘  └─────────────┘  └─────────────────────┘ │
│          │               │               │                  │
│          └───────────────┼───────────────┘                  │
│                          │                                  │
│    ┌─────────────────────────────────────────────────────┐  │
│    │              SHARED NETWORK                         │  │
│    │  ┌─────────────────┐  ┌─────────────────────────────┐ │  │
│    │  │    MailCow      │  │         Seafile            │ │  │
│    │  │   (New Domain)  │  │      (Optional)            │ │  │
│    │  │                 │  │                            │ │  │
│    │  │ ✅ Clean start │  │ ✅ Clean integration       │ │  │
│    │  └─────────────────┘  └─────────────────────────────┘ │  │
│    └─────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

---

## 📁 НОВАЯ СТРУКТУРА ПРОЕКТА

```
portal-main/                     # 🆕 Новый Git репозиторий
├── ansible/
│   ├── roles/
│   │   ├── initial-setup/       # 🆕 Роли начальной настройки сервера
│   │   │   ├── user/            # 🔄 Создание пользователя deploy (из MattermostDeploy)
│   │   │   ├── system/          # 🔄 Настройка системы (из MattermostDeploy)  
│   │   │   ├── security/        # 🔄 Настройки безопасности (из MattermostDeploy)
│   │   │   └── docker/          # 🔄 Установка Docker (из MattermostDeploy)
│   │   ├── infrastructure/      # 🆕 Общие сервисы инфраструктуры
│   │   │   ├── mysql/           # 🆕 Standalone MySQL
│   │   │   ├── redis/           # 🆕 Standalone Redis  
│   │   │   └── nginx/           # 🆕 Main reverse proxy
│   │   └── services/            # 🆕 Приложения
│   │       ├── mailcow/         # 🆕 MailCow без встроенных сервисов
│   │       └── seafile/         # 🆕 Seafile независимый (опционально)
│   ├── playbooks/
│   │   ├── 01-initial-setup.yml       # 🔄 Начальная настройка сервера
│   │   ├── 02-deploy-infrastructure.yml # 🆕 Развертывание инфраструктуры
│   │   ├── 03-deploy-services.yml      # 🆕 Развертывание сервисов
│   │   └── site.yml                   # 🆕 Главный плейбук
│   ├── group_vars/
│   │   └── all.yml              # 🆕 Общие переменные
│   ├── host_vars/              # 🆕 Переменные хостов
│   └── inventory.yml           # 🆕 Инвентарь серверов
├── vault/
│   └── .vault_pass             # 🆕 Пароль для ansible vault (в .gitignore)
├── configs/
│   └── production.yml          # 🆕 Production конфигурация
├── scripts/                    # 🆕 Utility скрипты
└── docs/                       # 🆕 Документация проекта
```

---

## 🔧 ПОЭТАПНАЯ РЕАЛИЗАЦИЯ

### **Phase 0: Подготовка проекта** 
1. **Repository Setup**
   - Клонирование `git@github.com:vitaly-andr/portal-main.git`
   - Исключение из основного MailCow репозитория
   - Создание структуры ansible

2. **Initial Setup Roles** (копирование из MattermostDeploy)
   - `initial-setup/user` - создание пользователя deploy
   - `initial-setup/system` - базовая настройка системы
   - `initial-setup/security` - настройки безопасности, fail2ban
   - `initial-setup/docker` - установка и настройка Docker

3. **Ansible Vault Setup**
   - Настройка vault password file
   - Создание зашифрованных переменных

### **Phase 1: Infrastructure Roles**
1. **MySQL Role** (`ansible/roles/infrastructure/mysql/`)
   - MariaDB 10.11 контейнер
   - Многобазовая поддержка
   - Инициализация пользователей
   - Backup интеграция

2. **Redis Role** (`ansible/roles/infrastructure/redis/`)
   - Redis 7 Alpine контейнер
   - Password authentication
   - Persistence настройки
   - Memory optimization

3. **Nginx Role** (`ansible/roles/infrastructure/nginx/`)  
   - Main reverse proxy
   - SSL termination (Let's Encrypt)
   - Multi-domain routing
   - Security headers

### **Phase 2: Service Roles**
1. **MailCow Service** (`ansible/roles/services/mailcow/`)
   - Адаптация существующей роли
   - Подключение к infrastructure сервисам
   - Удаление встроенных MySQL, Redis, Nginx
   - Сохранение всех MailCow функций

2. **Seafile Service** (`ansible/roles/services/seafile/`) 
   - Адаптация существующей роли  
   - Подключение к infrastructure MySQL/Redis
   - Настройка через infrastructure Nginx
   - Опционально (можно добавить позже)

### **Phase 3: Playbooks & Configuration**
1. **Playbooks**
   - `01-initial-setup.yml` - начальная настройка сервера
   - `02-deploy-infrastructure.yml` - развертывание инфраструктуры
   - `03-deploy-services.yml` - развертывание сервисов
   - `site.yml` - главный плейбук

2. **Configuration Templates**
   - `group_vars/all.yml` - общие переменные
   - `configs/production.yml` - production конфигурация
   - Ansible vault для секретов

### **Phase 4: Testing & Deployment**
1. **Локальное тестирование** ролей
2. **Deployment на новый сервер**
3. **Функциональное тестирование**
4. **Performance валидация**

---

## 🚀 БЫСТРЫЙ СТАРТ

### **1. Подготовка репозитория**
```bash
# Переходим в MailCow и клонируем новый проект
cd /Users/vitaly/Development/MailCow
git clone git@github.com:vitaly-andr/portal-main.git
echo "portal-main/" >> .gitignore

# Переходим в новый проект и создаем структуру
cd portal-main
mkdir -p ansible/{roles/{initial-setup,infrastructure,services},playbooks,group_vars,host_vars}
mkdir -p vault configs scripts docs

# Настраиваем ansible vault
touch vault/.vault_pass
echo "vault/.vault_pass" >> .gitignore
```

### **2. Копирование ролей начальной настройки**
```bash
# Копируем проверенные роли из MattermostDeploy
cp -r /Users/vitaly/Development/MattermostDeploy/ansible/roles/user ansible/roles/initial-setup/
cp -r /Users/vitaly/Development/MattermostDeploy/ansible/roles/system ansible/roles/initial-setup/
cp -r /Users/vitaly/Development/MattermostDeploy/ansible/roles/security ansible/roles/initial-setup/
cp -r /Users/vitaly/Development/MattermostDeploy/ansible/roles/docker ansible/roles/initial-setup/

# Копируем базовый плейбук
cp /Users/vitaly/Development/MattermostDeploy/ansible/playbook_initial_setup.yml ansible/playbooks/01-initial-setup.yml
```

### **3. Базовая конфигурация**
```yaml
# ansible/group_vars/all.yml
---
# Server settings
app_user: "deploy"
app_group: "deploy"
server_timezone: "Europe/Moscow"

# Infrastructure settings  
infrastructure_mysql_root_password: "{{ vault_mysql_root_password }}"
infrastructure_redis_password: "{{ vault_redis_password }}"

# Service settings
mailcow_hostname: "mail2.yourdomain.com"
seafile_hostname: "seafile2.yourdomain.com"  # Optional
```

### **4. Ansible Vault секреты**
```bash
# Создаем зашифрованный файл с секретами
ansible-vault create ansible/group_vars/vault.yml --vault-password-file vault/.vault_pass

# В файле vault.yml:
# vault_mysql_root_password: "your_secure_mysql_password"
# vault_redis_password: "your_redis_password"
# vault_mailcow_admin_password: "your_mailcow_admin_password"
```

### **5. Первое развертывание**
```yaml
# ansible/inventory.yml
---
all:
  children:
    infrastructure:
      hosts:
        portal-server:
          ansible_host: "your.new.server.ip"
          ansible_user: "root"  # Для первого запуска
```

```bash
# Запуск начальной настройки сервера
ansible-playbook -i ansible/inventory.yml ansible/playbooks/01-initial-setup.yml --vault-password-file vault/.vault_pass
```

---

## 📋 ДЕТАЛЬНАЯ РЕАЛИЗАЦИЯ INFRASTRUCTURE ROLES

### **1. Infrastructure/MySQL Role**
```yaml
# ansible/roles/infrastructure/mysql/tasks/main.yml
---
- name: Create MySQL infrastructure directories
  file:
    path: "{{ item }}"
    state: directory
    mode: '0755'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"
  loop:
    - "/home/{{ app_user }}/infrastructure/mysql/data"
    - "/home/{{ app_user }}/infrastructure/mysql/init"
    - "/home/{{ app_user }}/infrastructure/mysql/conf.d"

- name: Generate database initialization script
  template:
    src: init-databases.sql.j2
    dest: "/home/{{ app_user }}/infrastructure/mysql/init/01-init-databases.sql"
    mode: '0644'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"

- name: Create MySQL configuration
  template:
    src: mysql.cnf.j2
    dest: "/home/{{ app_user }}/infrastructure/mysql/conf.d/custom.cnf"
    mode: '0644'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"

- name: Create MySQL infrastructure container
  community.docker.docker_container:
    name: mysql-infrastructure
    image: mariadb:10.11
    restart_policy: unless-stopped
    user: "999:999"  # MySQL user inside container
    env:
      MYSQL_ROOT_PASSWORD: "{{ infrastructure_mysql_root_password }}"
      MYSQL_CHARACTER_SET_SERVER: "utf8mb4"
      MYSQL_COLLATION_SERVER: "utf8mb4_unicode_ci"
    volumes:
      - "/home/{{ app_user }}/infrastructure/mysql/data:/var/lib/mysql"
      - "/home/{{ app_user }}/infrastructure/mysql/init:/docker-entrypoint-initdb.d:ro"
      - "/home/{{ app_user }}/infrastructure/mysql/conf.d:/etc/mysql/conf.d:ro"
    ports:
      - "127.0.0.1:3306:3306"  # Только локальный доступ
    networks:
      - name: infrastructure-network
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "--silent"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
```

### **2. Infrastructure/Redis Role**  
```yaml
# ansible/roles/infrastructure/redis/tasks/main.yml
---
- name: Create Redis infrastructure directories
  file:
    path: "{{ item }}"
    state: directory
    mode: '0755'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"
  loop:
    - "/home/{{ app_user }}/infrastructure/redis/data"
    - "/home/{{ app_user }}/infrastructure/redis/conf"

- name: Create Redis configuration
  template:
    src: redis.conf.j2
    dest: "/home/{{ app_user }}/infrastructure/redis/conf/redis.conf"
    mode: '0644'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"

- name: Create Redis infrastructure container
  community.docker.docker_container:
    name: redis-infrastructure
    image: redis:7-alpine
    restart_policy: unless-stopped
    user: "999:999"  # Redis user inside container
    command: "redis-server /etc/redis/redis.conf"
    volumes:
      - "/home/{{ app_user }}/infrastructure/redis/data:/data"
      - "/home/{{ app_user }}/infrastructure/redis/conf/redis.conf:/etc/redis/redis.conf:ro"
    ports:
      - "127.0.0.1:6379:6379"  # Только локальный доступ
    networks:
      - name: infrastructure-network
    healthcheck:
      test: ["CMD", "redis-cli", "-a", "{{ infrastructure_redis_password }}", "ping"]
      interval: 30s
      timeout: 5s
      retries: 3
```

### **3. Infrastructure/Nginx Role**
```yaml
# ansible/roles/infrastructure/nginx/tasks/main.yml  
---
- name: Create Nginx infrastructure directories
  file:
    path: "{{ item }}"
    state: directory
    mode: '0755'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"
  loop:
    - "/home/{{ app_user }}/infrastructure/nginx/conf.d"
    - "/home/{{ app_user }}/infrastructure/nginx/ssl"
    - "/home/{{ app_user }}/infrastructure/nginx/logs"
    - "/home/{{ app_user }}/infrastructure/nginx/html"

- name: Create infrastructure network
  community.docker.docker_network:
    name: infrastructure-network
    state: present

- name: Generate main Nginx configuration
  template:
    src: nginx.conf.j2
    dest: "/home/{{ app_user }}/infrastructure/nginx/nginx.conf"
    mode: '0644'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"
  notify: reload nginx

- name: Generate domain configurations  
  template:
    src: domain.conf.j2
    dest: "/home/{{ app_user }}/infrastructure/nginx/conf.d/{{ item }}.conf"
    mode: '0644'
    owner: "{{ app_user }}"
    group: "{{ app_group }}"
  loop: "{{ infrastructure_nginx_domains | default([]) }}"
  notify: reload nginx

- name: Create Nginx infrastructure container
  community.docker.docker_container:
    name: nginx-infrastructure
    image: nginx:alpine
    restart_policy: unless-stopped
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - "/home/{{ app_user }}/infrastructure/nginx/nginx.conf:/etc/nginx/nginx.conf:ro"
      - "/home/{{ app_user }}/infrastructure/nginx/conf.d:/etc/nginx/conf.d:ro"
      - "/home/{{ app_user }}/infrastructure/nginx/ssl:/etc/ssl/certs:ro"
      - "/home/{{ app_user }}/infrastructure/nginx/logs:/var/log/nginx"
      - "/home/{{ app_user }}/infrastructure/nginx/html:/usr/share/nginx/html"
    networks:
      - name: infrastructure-network
    healthcheck:
      test: ["CMD", "nginx", "-t"]
      interval: 30s
      timeout: 10s
      retries: 3
```

---

## ✅ ПРЕИМУЩЕСТВА НОВОГО ПОДХОДА

### **🔄 Для разработки:**
- Отдельный Git репозиторий для новой архитектуры
- Чистое разделение ответственности с самого начала
- Проверенные роли начальной настройки из MattermostDeploy
- Модульная архитектура готовая к расширению
- Ansible Vault для безопасного хранения секретов

### **🏭 Для production:**
- Изначально правильная архитектура
- Независимые сервисы готовые к масштабированию
- Профессиональные настройки безопасности
- Автоматическое управление SSL сертификатами
- Централизованный мониторинг и логирование

### **🛠️ Для обслуживания:**
- Четкое разделение ролей и ответственности
- Возможность независимых обновлений
- Простая диагностика и отладка
- Гибкая конфигурация под разные окружения
- Документированные процедуры развертывания

---

## 🎯 IMPLEMENTATION PLAN

### **Immediate Next Steps:**
1. ✅ **Setup new repository** - клонирование и базовая структура
2. ✅ **Copy initial setup roles** - проверенные роли из MattermostDeploy  
3. ✅ **Configure ansible vault** - безопасное хранение секретов
4. ✅ **Create infrastructure/mysql role** - первый инфраструктурный сервис
5. ✅ **Create infrastructure/redis role** - кеширование и сессии
6. ✅ **Create infrastructure/nginx role** - reverse proxy и SSL
7. ✅ **Create mailcow service role** - основной сервис
8. ✅ **Create main playbooks** - оркестрация развертывания
9. ✅ **Test deployment** - проверка на новом сервере

### **Future Enhancements:**
- Добавление Seafile service role при необходимости
- Интеграция мониторинга (Prometheus/Grafana)
- Автоматизация backup процедур
- CI/CD пайплайны для автоматических обновлений
- Multi-environment поддержка (staging/production)

---

## 🚀 READY TO START?

**Готов начать с настройки нового репозитория и копирования проверенных ролей?**

**Первые команды:**
```bash
cd /Users/vitaly/Development/MailCow
git clone git@github.com:vitaly-andr/portal-main.git
echo "portal-main/" >> .gitignore
```

**Продолжаем?** 🎯
