-- Добавляем колонки для медиа и кнопок в таблицу рассылок
ALTER TABLE crm.campaigns
ADD COLUMN media_id UUID NULL,
ADD COLUMN media_type VARCHAR(20) NOT NULL DEFAULT 'text',
ADD COLUMN reply_markup JSONB NULL DEFAULT '[]'::jsonb;

-- Создаем индекс по типу медиа, чтобы воркеру было проще фильтровать (опционально, но полезно)
CREATE INDEX idx_campaigns_media_type ON crm.campaigns USING btree (media_type);