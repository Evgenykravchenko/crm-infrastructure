-- Отзываем права на public для безопасности
REVOKE CREATE ON SCHEMA public FROM PUBLIC;

-- Создаем наши изолированные схемы
CREATE SCHEMA IF NOT EXISTS crm;
CREATE SCHEMA IF NOT EXISTS directus;

-- Даем нашему юзеру права на эти схемы
GRANT ALL ON SCHEMA crm TO current_user;
GRANT ALL ON SCHEMA directus TO current_user;