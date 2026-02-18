-- ==================================================
-- POCKETGUARD: ÍNDICES DE RENDIMIENTO
-- ==================================================

-- 1. Búsquedas de usuario y login (Alta frecuencia)
CREATE INDEX IF NOT EXISTS idx_users_email_active ON users(email) WHERE is_active = TRUE;

-- 2. Optimización para el Dashboard (Filtro por usuario y orden por fecha)
-- Este índice acelera drásticamente la vista vw_active_subscriptions
CREATE INDEX IF NOT EXISTS idx_subs_user_date ON subscriptions(user_id, next_payment_date) 
WHERE is_active = TRUE AND deleted_at IS NULL;

-- 3. Motor de Notificaciones (Búsqueda de pagos próximos)
-- Ayuda al worker de Node.js a encontrar a quién alertar hoy
CREATE INDEX IF NOT EXISTS idx_subs_alert_scan ON subscriptions(next_payment_date) 
WHERE is_active = TRUE AND deleted_at IS NULL;

-- 4. Llaves Foráneas (Postgres no indexa FKs por defecto, esto acelera los JOINs)
CREATE INDEX IF NOT EXISTS idx_subs_category ON subscriptions(category_id);
CREATE INDEX IF NOT EXISTS idx_subs_card ON subscriptions(used_card_id);
CREATE INDEX IF NOT EXISTS idx_card_user ON used_card(user_id);

-- 5. Búsqueda por categorías (Para reportes por tipo de gasto)
CREATE INDEX IF NOT EXISTS idx_categories_user ON categories(user_id) WHERE deleted_at IS NULL;