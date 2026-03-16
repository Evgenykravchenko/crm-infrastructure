Отличное решение. Для визуализации связей лучше использовать лаконичную схему, а всю техническую специфику вынести в аккуратные Markdown-таблицы.

### 1. Схема связей (ER-диаграмма)
Здесь оставлены только ключи, чтобы видеть архитектуру, не перегружая экран.

```mermaid
erDiagram
    bots ||--o{ bot_users : "Имеет подписчиков"
    users ||--o{ bot_users : "Подписан на ботов"
    bots ||--o{ campaigns : "Имеет рассылки"
    bots ||--o{ events_log : "Генерирует логи"
    users ||--o{ events_log : "Совершает действия"

    bots {
        UUID id PK
        VARCHAR platform "Тип (tg, vk, wa)"
        JSONB credentials "Токены, ключи, ID групп"
    }
    users {
        UUID id PK
        VARCHAR full_name "Имя в CRM"
    }
    bot_users {
        UUID id PK
        VARCHAR external_id "ID в мессенджере (chat_id, phone)"
        JSONB metadata "Язык, никнейм и др."
    }
    campaigns {
        UUID id PK
        UUID bot_id FK
    }
    events_log {
        UUID id PK
        UUID bot_id FK
        UUID user_id FK
    }

```

---

### 2. Детальное описание таблиц

#### Таблица: `bots` (Учетные записи ботов)
| Столбец | Тип | Ограничения | Каскад | Дефолт | Пример | Описание | Индекс |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **id** | UUID | PK, NOT NULL | - | `gen_random_uuid()` | `550e84...` | Уникальный ID бота в вашей системе | - |
| **platform** | VARCHAR(20) | NOT NULL | - | - | `telegram` | Тип: telegram, vk, whatsapp, insta | btree |
| **name** | VARCHAR(100) | NOT NULL | - | - | Магазин Кроссовок | Название внутри CRM | - |
| **credentials** | **JSONB** | **NOT NULL** | - | `'{}'` | `{"token": "123:ABC"}` | **Все секреты и ключи доступа** | gin |
| **is_active** | BOOLEAN | NOT NULL | - | `true` | `true` | Включен ли прием/отправка сообщений | - |
| **created_at** | TIMESTAMPTZ | NOT NULL | - | `NOW()` | 2024-03-15 | Дата подключения к системе | - |

#### Таблица: `users` (Профили клиентов в CRM)
| Столбец | Тип | Ограничения | Каскад | Дефолт | Пример | Описание | Индекс |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **id** | UUID | PK, NOT NULL | - | `gen_random_uuid()` | `123e45...` | Глобальный ID клиента для аналитики | - |
| **full_name** | VARCHAR(255) | NULL | - | - | Иван Иванов | Имя, присвоенное менеджер в CRM | - |
| **phone** | VARCHAR(20) | NULL | - | - | +79991234567 | Сквозной телефон (если известен) | btree |
| **created_at** | TIMESTAMPTZ | NOT NULL | - | `NOW()` | 2024-03-15 | Когда клиент впервые коснулся системы | - |

#### Таблица: `bot_users` (Привязка пользователя к платформе)
| Столбец | Тип | Ограничения | Каскад | Дефолт | Пример | Описание | Индекс |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **id** | UUID | PK, NOT NULL | - | `gen_random_uuid()` | `888e45...` | ID конкретной подписки/диалога | - |
| **bot_id** | UUID | FK, NOT NULL | ON DELETE CASCADE | - | `550e84...` | Ссылка на бота | - |
| **user_id** | UUID | FK, NOT NULL | ON DELETE CASCADE | - | `123e45...` | Ссылка на глобальный профиль | - |
| **external_id** | VARCHAR(255) | NOT NULL | - | - | `987654321` | ID юзера в мессенджере (token/phone) | btree |
| **metadata** | JSONB | NULL | - | `'{}'` | `{"lang": "ru"}` | Данные платформы (ник, язык) | gin |
| **is_active** | BOOLEAN | NOT NULL | - | `true` | `false` | Активна ли связь (не забанен ли бот) | - |

#### Таблица: `campaigns` (Универсальные рассылки)
| Столбец | Тип | Ограничения | Каскад | Дефолт | Пример | Описание | Индекс |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **id** | UUID | PK, NOT NULL | - | `gen_random_uuid()` | `777e45...` | ID рассылки | - |
| **bot_id** | UUID | FK, NOT NULL | ON DELETE CASCADE | - | `550e84...` | С какой платформы/бота слать | - |
| **message_text** | TEXT | NOT NULL | - | - | Скидка! | Контент сообщения | - |
| **media_id** | UUID | NULL | - | - | `123e45...` | ID медиа-файла (если есть) | - |
| **media_type** | VARCHAR(20) | NOT NULL | - | `'text'` | `image` | text, image, video, document | btree |
| **reply_markup** | JSONB | NULL | - | `'[]'` | `[...]` | Кнопки и инлайн-меню | - |
| **target_tags** | JSONB | NULL | - | - | `["vip"]` | Фильтр аудитории для этой рассылки | - |
| **status** | VARCHAR(20) | NOT NULL | - | `'draft'` | `done` | draft / scheduled / sending / done | - |
| **success_count** | INT | NOT NULL | - | 0 | 500 | Успешно доставлено | - |
| **error_count** | INT | NOT NULL | - | 0 | 5 | Ошибки отправки | - |
| **scheduled_at** | TIMESTAMPTZ | NULL | - | - | 2024-03-20 | Запланированное время | - |
| **created_at** | TIMESTAMPTZ | NOT NULL | - | `NOW()` | 2024-03-15 | Дата создания | - |
| **updated_at** | TIMESTAMPTZ | NOT NULL | - | `NOW()` | 2024-03-15 | Дата обновления | - |

#### Таблица: `events_log` (История событий)
| Столбец | Тип | Ограничения | Каскад | Дефолт | Пример | Описание | Индекс |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **id** | UUID | PK, NOT NULL | - | `gen_random_uuid()` | `999e45...` | ID события | - |
| **bot_id** | UUID | FK | ON DELETE CASCADE | - | `550e84...` | В каком боте произошло | - |
| **user_id** | UUID | FK, NULL | ON DELETE CASCADE | - | `123e45...` | Какой клиент инициировал | - |
| **event_type** | VARCHAR(50) | NOT NULL | - | - | `click` | message / click / error / join | - |
| **payload** | JSONB | NULL | - | - | `{"btn": "buy"}` | Детали события (текст, кнопки, ошибки) | - |
| **created_at** | TIMESTAMPTZ | NOT NULL | - | `NOW()` | 2024-03-15 | Точное время для графиков | btree |

---

### 3. Полная Схема БД (ER-диаграмма)
Полная схема БД со всеми полями

```mermaid
erDiagram
    bots {
        UUID id PK "Уникальный ID бота в системе"
        VARCHAR(20) platform "tg / vk / wa / insta"
        JSONB credentials "Токены, ключи, ID групп (NOT NULL)"
        VARCHAR(100) name "Название в CRM"
        BOOLEAN is_active "Статус бота (Default: true)"
        TIMESTAMPTZ created_at "Default: NOW()"
        TIMESTAMPTZ updated_at "Default: NOW()"
    }

    users {
        UUID id PK "Глобальный ID клиента (CRM)"
        VARCHAR(255) full_name "Имя, присвоенное в CRM"
        VARCHAR(20) phone "Сквозной телефон (Index: btree)"
        TIMESTAMPTZ created_at "Default: NOW()"
        TIMESTAMPTZ updated_at "Default: NOW()"
    }

    bot_users {
        UUID id PK "ID конкретного канала связи"
        UUID bot_id FK "ON DELETE CASCADE"
        UUID user_id FK "ON DELETE CASCADE"
        VARCHAR(255) external_id "ID в мессенджере (Index: btree)"
        JSONB metadata "Язык, никнейм и др. (Index: gin)"
        BOOLEAN is_banned "Бан админом (Default: false)"
        BOOLEAN is_active "Бот не заблочен юзером (Default: true)"
        TIMESTAMPTZ created_at "Default: NOW()"
        TIMESTAMPTZ updated_at "Default: NOW()"
    }

    campaigns {
        UUID id PK "Уникальный ID рассылки"
        UUID bot_id FK "ON DELETE CASCADE"
        TEXT message_text "NOT NULL"
        UUID media_id "Медиа UUID (NULL)"
        VARCHAR(20) media_type "text / image / video"
        JSONB reply_markup "Кнопки (Default: [])"
        JSONB target_tags "Фильтр аудитории (NULL)"
        VARCHAR(20) status "draft / sending / done"
        INT success_count "Успешно доставлено"
        INT error_count "Ошибки отправки"
        TIMESTAMPTZ scheduled_at "Время старта (NULL)"
        TIMESTAMPTZ created_at "Default: NOW()"
        TIMESTAMPTZ updated_at "Default: NOW()"
    }

    events_log {
        UUID id PK "ID события (строка лога)"
        UUID bot_id FK "ON DELETE CASCADE"
        UUID user_id FK "NULL ALLOWED (ON DELETE CASCADE)"
        VARCHAR(50) event_type "message / click / error"
        JSONB payload "Детали (текст, кнопки, ошибки)"
        TIMESTAMPTZ created_at "Index: btree (Для графиков)"
    }

    bots ||--o{ bot_users : "Имеет подписчиков"
    users ||--o{ bot_users : "Подписан на ботов"
    bots ||--o{ campaigns : "Имеет рассылки"
    bots ||--o{ events_log : "Пишет логи"
    users ||--o{ events_log : "Генерирует события"

```

---

### 4. Схема взаимодействия в проекте (ER-диаграмма)
Схема взаимодействия компонентов в проекте
```mermaid
flowchart LR
 subgraph users_zone["Users & Management"]
        Admin(("Менеджер / Админ<br>(Браузер)"))
        TG_User(("Пользователь<br>(Telegram App)"))
  end
 subgraph ext_platform["External Services"]
        TelegramAPI{{"<b>Telegram API</b><br>(Cloud Platform)"}}
  end
 subgraph receivers["Bot Receivers (Вход)"]
    direction TB
        Bot_n8n["<b>n8n Bot</b><br><i>(Сценарии &amp; Логика)</i>"]
        Bot_Py["<b>Python Bot</b><br><i>(aiogram / telebot)</i>"]
  end
 subgraph core["Core CRM (Ядро)"]
        Directus["<b>Directus CMS</b><br>(CRM, API Gateway &amp; Flows)"]
        PostgresDB[("<b>PostgreSQL DB</b><br>(Users, Bots, Campaigns)")]
  end
 subgraph workers["Async Processing (Рассылки)"]
        Redis[("<b>Redis</b><br>(Message Broker / Queue)")]
        CeleryWorker["<b>Celery Worker (Python)</b><br><i>(Ограничитель &amp; Отправщик)</i>"]
  end
    TG_User -- "1. Пишет (/start)" --> TelegramAPI
    TelegramAPI -- "2. Webhook / Polling" --> Bot_n8n & Bot_Py
    Bot_n8n -- "3. POST /items/users" --> Directus
    Bot_Py -- "3. POST /items/users" --> Directus
    Admin -- HTTPS (Управление & Аналитика) --> Directus
    Directus --- PostgresDB
    Admin -- "4. Создает рассылку (Клик 'Отправить')" --> Directus
    Directus -. "5. Webhook / Flow: Задачи на отправку" .-> Redis
    Redis -. "6. Берет задачи (Соблюдая лимиты)" .-> CeleryWorker
    CeleryWorker -- "7. POST /sendMessage (с токеном)" --> TelegramAPI
    TelegramAPI -- "8. Доставляет сообщение" --> TG_User

     Admin:::user
     TG_User:::user
     TelegramAPI:::infra
     Bot_n8n:::worker
     Bot_Py:::worker
     Directus:::engine
     PostgresDB:::db
     Redis:::db
     CeleryWorker:::logic
    classDef user fill:#f9f,stroke:#333,stroke-width:2px
    classDef infra fill:#ff9,stroke:#333,stroke-width:2px
    classDef logic fill:#9f9,stroke:#333,stroke-width:4px
    classDef engine fill:#ffcc99,stroke:#333,stroke-width:2px
    classDef worker fill:#bbf,stroke:#333,stroke-width:2px
    classDef db fill:#eee,stroke:#333,stroke-width:2px
```