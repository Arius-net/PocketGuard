-- ==================================================
-- 1. CREACIÓN DE TABLAS (ESTRUCTURA BASE)
-- ==================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1.1. Tabla: Roles (Para escalar a Admin/Premium)
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(20) UNIQUE NOT NULL,
    description TEXT
);

-- Insertar roles básicos
INSERT INTO roles (name, description) VALUES 
('user', 'Usuario estándar'), ('admin', 'Administrador'), ('premium', 'Usuario VIP')
ON CONFLICT DO NOTHING;

-- 1.2. Tabla: Users (Entidad Central)
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    role_id INT REFERENCES roles(id) DEFAULT 1,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    profile_picture_url TEXT,
    monthly_income DECIMAL(10, 2) DEFAULT 0.00,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

-- 1.3. Tabla: User Settings (Configuración separada)
CREATE TABLE IF NOT EXISTS user_settings (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    notify_email BOOLEAN DEFAULT TRUE,
    notify_push BOOLEAN DEFAULT TRUE,
    alert_subscriptions BOOLEAN DEFAULT TRUE,
    alert_budget BOOLEAN DEFAULT TRUE,
    alert_days_notice INT DEFAULT 3 CHECK (alert_days_notice BETWEEN 1 AND 7),
    preferred_currency CHAR(3) DEFAULT 'MXN',
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 1.4. Tabla: Payment Methods (Métodos de Pago)
CREATE TABLE IF NOT EXISTS payment_methods (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    alias VARCHAR(50) NOT NULL,
    last_4_digits CHAR(4),
    bank_name VARCHAR(50),
    is_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 1.5. Tabla: Categories (Categorías de Gasto)
CREATE TABLE IF NOT EXISTS categories (
    id SERIAL PRIMARY KEY,
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    icon_key VARCHAR(50) NOT NULL,
    color_hex VARCHAR(7) DEFAULT '#000000',
    is_system_default BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 1.6. Tabla: Subscriptions (Suscripciones Recurrentes)
CREATE TABLE IF NOT EXISTS subscriptions (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id INT REFERENCES categories(id),
    payment_method_id INT REFERENCES payment_methods(id),
    
    service_name VARCHAR(100) NOT NULL,
    amount DECIMAL(10, 2) NOT NULL,
    billing_cycle VARCHAR(20) NOT NULL CHECK (billing_cycle IN ('Diario', 'Semanal', 'Mensual', 'Anual')),
    
    start_date DATE NOT NULL DEFAULT CURRENT_DATE,
    next_payment_date DATE NOT NULL,
    
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 1.7. Tabla: Budgets (Presupuestos Mensuales)
CREATE TABLE IF NOT EXISTS budgets (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id INT REFERENCES categories(id),
    amount_limit DECIMAL(10, 2) NOT NULL,
    period_month INT NOT NULL,
    period_year INT NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 1.8. Tabla: Savings Goals (Metas de Ahorro)
CREATE TABLE IF NOT EXISTS savings_goals (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    target_amount DECIMAL(10, 2) NOT NULL,
    current_amount DECIMAL(10, 2) DEFAULT 0.00,
    deadline_date DATE,
    status VARCHAR(20) DEFAULT 'IN_PROGRESS',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);