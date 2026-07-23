-- Schema and seed data for running on Supabase (PostgreSQL)
-- Drops existing tables so the script can be re-run during development.

DROP TABLE IF EXISTS saving_goal CASCADE;
DROP TABLE IF EXISTS budget CASCADE;
DROP TABLE IF EXISTS expense CASCADE;
DROP TABLE IF EXISTS income CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    current_balance NUMERIC(19, 2) NOT NULL DEFAULT 0
);

CREATE TABLE income (
    id BIGSERIAL PRIMARY KEY,
    date DATE NOT NULL,
    category VARCHAR(100) NOT NULL,
    amount NUMERIC(19, 2) NOT NULL,
    icon VARCHAR(100),
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX idx_income_user_date ON income(user_id, date);

CREATE TABLE expense (
    id BIGSERIAL PRIMARY KEY,
    date DATE NOT NULL,
    category VARCHAR(100) NOT NULL,
    amount NUMERIC(19, 2) NOT NULL,
    icon VARCHAR(100),
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE
);
CREATE INDEX idx_expense_user_date ON expense(user_id, date);

CREATE TABLE budget (
    id BIGSERIAL PRIMARY KEY,
    date DATE NOT NULL,
    category VARCHAR(100) NOT NULL,
    budget_limit NUMERIC(19, 2) NOT NULL,
    spent NUMERIC(19, 2) NOT NULL DEFAULT 0,
    icon VARCHAR(100),
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_budget_user_category UNIQUE (user_id, category)
);

CREATE TABLE saving_goal (
    id BIGSERIAL PRIMARY KEY,
    saving_name VARCHAR(150) NOT NULL,
    target_amount NUMERIC(19, 2) NOT NULL,
    saved_amount NUMERIC(19, 2) NOT NULL DEFAULT 0,
    deadline DATE NOT NULL,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_saving_goal_user_name UNIQUE (user_id, saving_name)
);

-- Demo data -----------------------------------------------------------------
-- Password below corresponds to the plaintext value "password".
INSERT INTO users (id, email, password, name, current_balance)
VALUES
    (
        1,
        'demo@budgetbee.app',
        '$2a$10$Dow1F3IR3I7fK8I9vrFica8FWHZcizxgxYkWwaRM42CikLze8ihJe',
        'Demo User',
        1250.00
    );

INSERT INTO income (date, category, amount, icon, user_id) VALUES
    (CURRENT_DATE - INTERVAL '2 day', 'Salary', 2500.00, 'fa-solid fa-wallet', 1),
    (CURRENT_DATE - INTERVAL '10 day', 'Freelance', 750.00, 'fa-solid fa-chart-line', 1),
    (CURRENT_DATE - INTERVAL '20 day', 'Bonus', 500.00, 'fa-solid fa-coins', 1);

INSERT INTO expense (date, category, amount, icon, user_id) VALUES
    (CURRENT_DATE - INTERVAL '1 day', 'Food', 45.60, 'fa-solid fa-utensils', 1),
    (CURRENT_DATE - INTERVAL '3 day', 'Transportation', 15.25, 'fa-solid fa-car', 1),
    (CURRENT_DATE - INTERVAL '7 day', 'Shopping', 120.00, 'fa-solid fa-cart-shopping', 1),
    (CURRENT_DATE - INTERVAL '14 day', 'Entertainment', 60.00, 'fa-solid fa-film', 1);

INSERT INTO budget (date, category, budget_limit, spent, icon, user_id) VALUES
    (date_trunc('month', CURRENT_DATE), 'Food', 400.00, 120.85, 'fa-solid fa-bowl-food', 1),
    (date_trunc('month', CURRENT_DATE), 'Transportation', 150.00, 45.25, 'fa-solid fa-bus', 1),
    (date_trunc('month', CURRENT_DATE), 'Shopping', 300.00, 180.00, 'fa-solid fa-cart-shopping', 1);

INSERT INTO saving_goal (saving_name, target_amount, saved_amount, deadline, user_id) VALUES
    ('Emergency Fund', 5000.00, 1500.00, CURRENT_DATE + INTERVAL '6 month', 1),
    ('Vacation', 2500.00, 600.00, CURRENT_DATE + INTERVAL '9 month', 1);

-- Align sequences with inserted identifiers.


SELECT setval(pg_get_serial_sequence('users', 'id'), COALESCE(MAX(id), 1)) FROM users;
SELECT setval(pg_get_serial_sequence('income', 'id'), COALESCE(MAX(id), 1)) FROM income;
SELECT setval(pg_get_serial_sequence('expense', 'id'), COALESCE(MAX(id), 1)) FROM expense;
SELECT setval(pg_get_serial_sequence('budget', 'id'), COALESCE(MAX(id), 1)) FROM budget;
SELECT setval(pg_get_serial_sequence('saving_goal', 'id'), COALESCE(MAX(id), 1)) FROM saving_goal;
