-- Создаем функцию-триггер внутри нашей схемы crm
CREATE OR REPLACE FUNCTION crm.trigger_set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Вешаем триггер на таблицу bots
CREATE TRIGGER set_timestamp_bots
BEFORE UPDATE ON crm.bots 
FOR EACH ROW EXECUTE FUNCTION crm.trigger_set_timestamp();

-- Вешаем триггер на таблицу users
CREATE TRIGGER set_timestamp_users
BEFORE UPDATE ON crm.users 
FOR EACH ROW EXECUTE FUNCTION crm.trigger_set_timestamp();

-- Вешаем триггер на таблицу bot_users
CREATE TRIGGER set_timestamp_bot_users
BEFORE UPDATE ON crm.bot_users 
FOR EACH ROW EXECUTE FUNCTION crm.trigger_set_timestamp();

-- Вешаем триггер на таблицу campaigns
CREATE TRIGGER set_timestamp_campaigns
BEFORE UPDATE ON crm.campaigns 
FOR EACH ROW EXECUTE FUNCTION crm.trigger_set_timestamp();