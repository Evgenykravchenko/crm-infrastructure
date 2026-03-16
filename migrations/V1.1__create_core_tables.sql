-- 1. Таблица Ботов
CREATE TABLE crm.bots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    platform VARCHAR(20) NOT NULL,
    credentials JSONB NOT NULL DEFAULT '{}'::jsonb,
    name VARCHAR(100) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Таблица Пользователей
CREATE TABLE crm.users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name VARCHAR(255),
    phone VARCHAR(20),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_users_phone ON crm.users USING btree (phone);

-- 3. Таблица Связи (Подписки)
CREATE TABLE crm.bot_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bot_id UUID NOT NULL REFERENCES crm.bots(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES crm.users(id) ON DELETE CASCADE,
    external_id VARCHAR(255) NOT NULL,
    metadata JSONB DEFAULT '{}'::jsonb,
    is_banned BOOLEAN NOT NULL DEFAULT false,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(bot_id, user_id)
);
CREATE INDEX idx_bot_users_external_id ON crm.bot_users USING btree (external_id);
CREATE INDEX idx_bot_users_metadata ON crm.bot_users USING gin (metadata);

-- 4. Таблица Рассылок
CREATE TABLE crm.campaigns (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bot_id UUID NOT NULL REFERENCES crm.bots(id) ON DELETE CASCADE,
    message_text TEXT NOT NULL,
    target_tags JSONB,
    status VARCHAR(20) NOT NULL DEFAULT 'draft',
    success_count INT NOT NULL DEFAULT 0,
    error_count INT NOT NULL DEFAULT 0,
    scheduled_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 5. Таблица Логов (События)
CREATE TABLE crm.events_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bot_id UUID NOT NULL REFERENCES crm.bots(id) ON DELETE CASCADE,
    user_id UUID REFERENCES crm.users(id) ON DELETE CASCADE,
    event_type VARCHAR(50) NOT NULL,
    payload JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_events_log_created_at ON crm.events_log USING btree (created_at);