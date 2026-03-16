# 🤖 Bots CRM Infrastructure

![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/postgres-%23316192.svg?style=for-the-badge&logo=postgresql&logoColor=white)
![Redis](https://img.shields.io/badge/redis-%23DD0031.svg?style=for-the-badge&logo=redis&logoColor=white)
![Directus](https://img.shields.io/badge/directus-%23607D8B.svg?style=for-the-badge&logo=directus&logoColor=white)

Это инфраструктурная часть проекта **Bots CRM** — универсальной системы управления ботами, пользователями и рассылками. 

## 🎯 Суть проекта

Проект предоставляет готовую среду для:
- **Управления контентом** через Directus (Admin Panel).
- **Хранения данных** в структурированной базе PostgreSQL.
- **Миграций БД** через Flyway.
- **Кеширования и очередей** с помощью Redis.

Данная база данных является "сердцем" системы, где хранятся профили клиентов, настройки ботов и история событий.

## 🏗 Архитектура

Подробное описание схемы данных и взаимодействия компонентов находится в папке [docs](./docs/ARCHITECTURE.md).

### Ключевые компоненты:
1.  **PostgreSQL**: Основное хранилище (схема `crm` для данных бизнеса и `directus` для системных настроек).
2.  **Directus**: No-code интерфейс для менеджеров, предоставляющий REST/GraphQL API.
3.  **Flyway**: Автоматизированное управление версиями схемы БД.
4.  **Redis**: Быстрое хранилище для кеша и брокер сообщений для будущих воркеров рассылок.

---

## 🚀 Быстрый старт

### Приготовления
1. Установите [Docker Desktop](https://www.docker.com/products/docker-desktop/).
2. Создайте файл конфигурации:
   ```bash
   cp .env.example .env
   ```
3. (Опционально) Измените пароли в `.env`.

### Запуск системы
Запустите все сервисы одной командой:
```bash
docker compose up -d
```

После запуска сервисы будут доступны по адресам:
- **Directus**: [http://localhost:8055](http://localhost:8055)
- **Postgres**: `localhost:5432`

### Учетные данные (по умолчанию)
- **Email**: `admin@mycrm.com`
- **Password**: `secure_admin_pass`

---

## 📂 Структура проекта

- `migrations/` — SQL-скрипты миграций Flyway (V1.1, V1.2, V1.3 и т.д.).
- `docs/` — Техническая документация и ER-диаграммы.
- `docker-compose.yml` — Описание контейнеров и их связей.
- `.env.example` — Шаблон настроек окружения.

## 🛠 Обслуживание

- **Просмотр логов**: `docker compose logs -f`
- **Остановка**: `docker compose down`
- **Применение новых миграций**: Flyway запускается автоматически при старте контейнера.
