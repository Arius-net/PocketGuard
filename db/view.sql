-- ==================================================
-- POCKETGUARD: VISTAS DEL SISTEMA
-- ==================================================

-- 1. Perfil Consolidado: Datos de usuario + Preferencias + Alertas
CREATE OR REPLACE VIEW vw_user_profiles AS
SELECT 
    u.id AS user_id,
    u.full_name,
    u.email,
    r.name AS role_name,
    p.preferred_currency_code AS currency,
    p.theme_name,
    p.language_code,
    n.email_enabled,
    n.push_enabled,
    n.days_before_notice,
    u.created_at
FROM users u
JOIN roles r ON u.role_id = r.id
LEFT JOIN user_preferences p ON u.id = p.user_id
LEFT JOIN notification_settings n ON u.id = n.user_id
WHERE u.deleted_at IS NULL;

-- 2. Dashboard de Suscripciones: Incluye legibilidad de categorías, ciclos y tarjetas
CREATE OR REPLACE VIEW vw_active_subscriptions AS
SELECT 
    s.id AS subscription_id,
    s.user_id,
    s.service_name,
    s.amount,
    s.next_payment_date,
    c.name AS category_name,
    c.icon_url AS category_icon,
    c.color_hex AS category_color,
    bc.name AS billing_cycle,
    card.alias AS card_alias,
    card.last_4_digits AS card_last_digits,
    (s.next_payment_date - CURRENT_DATE) AS days_until_payment
FROM subscriptions s
JOIN categories c ON s.category_id = c.id
JOIN billing_cycles bc ON s.billing_cycle_id = bc.id
LEFT JOIN used_card card ON s.used_card_id = card.id
WHERE s.is_active = TRUE 
  AND s.deleted_at IS NULL;

-- 3. Métricas y Costos Anualizados (Proyección Financiera)
CREATE OR REPLACE VIEW vw_subscription_metrics AS
SELECT 
    user_id,
    service_name,
    amount,
    billing_cycle,
    CASE 
        WHEN billing_cycle = 'Daily'   THEN amount * 365
        WHEN billing_cycle = 'Weekly'  THEN amount * 52
        WHEN billing_cycle = 'Monthly' THEN amount * 12
        WHEN billing_cycle = 'Yearly'  THEN amount
        ELSE amount 
    END AS annualized_cost
FROM vw_active_subscriptions;