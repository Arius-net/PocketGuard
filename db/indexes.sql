-- ==================================================
-- 2. CREACIÓN DE ÍNDICES (OPTIMIZACIÓN)
-- ==================================================

-- 2.1. Optimización de Login y Búsqueda de Usuarios
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active);

-- 2.2. Optimización Crítica para el Cron Job (Alertas Diarias)
-- Este índice permite encontrar RAPIDÍSIMO a quién hay que cobrarle hoy.
CREATE INDEX IF NOT EXISTS idx_subs_next_payment_active 
ON subscriptions(next_payment_date, is_active);

-- 2.3. Optimización de Relaciones (Foreign Keys)
-- Vital para cuando pides "Dame todas las suscripciones del Usuario X"
CREATE INDEX IF NOT EXISTS idx_subs_user_id ON subscriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_payment_methods_user ON payment_methods(user_id);
CREATE INDEX IF NOT EXISTS idx_budgets_user_period ON budgets(user_id, period_month, period_year);

-- 2.4. Optimización de Categorías
-- Para agrupar gastos rápidamente en el Dashboard.
CREATE INDEX IF NOT EXISTS idx_categories_user ON categories(user_id);