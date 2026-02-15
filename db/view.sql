-- ==================================================
-- 3. VISTAS DEL SISTEMA (LÓGICA ENCAPSULADA)
-- ==================================================

-- 3.1. Vista: Resumen Financiero del Usuario
-- Calcula automáticamente cuánto gasta al mes en suscripciones fijas.
-- Uso: SELECT * FROM v_user_financial_summary WHERE user_id = '...';
CREATE OR REPLACE VIEW v_user_financial_summary AS
SELECT 
    u.id AS user_id,
    u.full_name,
    u.monthly_income,
    -- Suma de todas las suscripciones activas (normalizadas a costo mensual aproximado)
    COALESCE(SUM(
        CASE 
            WHEN s.billing_cycle = 'Mensual' THEN s.amount
            WHEN s.billing_cycle = 'Anual' THEN s.amount / 12
            WHEN s.billing_cycle = 'Semanal' THEN s.amount * 4
            ELSE s.amount
        END
    ), 0) AS total_monthly_subscriptions,
    -- Cálculo de disponible teórico
    (u.monthly_income - COALESCE(SUM(
        CASE 
            WHEN s.billing_cycle = 'Mensual' THEN s.amount
            WHEN s.billing_cycle = 'Anual' THEN s.amount / 12
            WHEN s.billing_cycle = 'Semanal' THEN s.amount * 4
            ELSE s.amount
        END
    ), 0)) AS theoretical_disposable_income
FROM users u
LEFT JOIN subscriptions s ON u.id = s.user_id AND s.is_active = TRUE
GROUP BY u.id, u.full_name, u.monthly_income;


-- 3.2. Vista: Alertas Próximas (Para el Dashboard)
-- Muestra solo lo que vence en los próximos 7 días con detalles bonitos.
-- Uso: SELECT * FROM v_upcoming_payments WHERE user_id = '...';
CREATE OR REPLACE VIEW v_upcoming_payments AS
SELECT 
    s.id AS subscription_id,
    s.user_id,
    s.service_name,
    s.amount,
    s.next_payment_date,
    c.name AS category_name,
    c.color_hex AS category_color,
    pm.alias AS payment_method,
    -- Días faltantes
    (s.next_payment_date - CURRENT_DATE) AS days_remaining
FROM subscriptions s
LEFT JOIN categories c ON s.category_id = c.id
LEFT JOIN payment_methods pm ON s.payment_method_id = pm.id
WHERE s.is_active = TRUE 
  AND s.next_payment_date BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '30 days')
ORDER BY s.next_payment_date ASC;


-- 3.3. Vista: Reporte de Gastos por Categoría
-- Ideal para generar la gráfica de pastel del Dashboard.
CREATE OR REPLACE VIEW v_category_spending_report AS
SELECT 
    s.user_id,
    c.name AS category_name,
    c.color_hex,
    COUNT(s.id) AS total_subscriptions,
    SUM(s.amount) AS total_amount
FROM subscriptions s
JOIN categories c ON s.category_id = c.id
WHERE s.is_active = TRUE
GROUP BY s.user_id, c.name, c.color_hex;