-- Watch Store schema | PostgreSQL 14+
-- Run once on a new database.

BEGIN;

CREATE SCHEMA app;

CREATE TABLE app.categories (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL CONSTRAINT categories_name_key UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE TABLE app.users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL CONSTRAINT users_email_key UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    role VARCHAR(20) DEFAULT 'CUSTOMER' NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_user_role CHECK (role IN ('CUSTOMER', 'ADMIN'))
);

CREATE TABLE app.watches (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id INTEGER NOT NULL,
    name VARCHAR(150) NOT NULL,
    brand VARCHAR(100) NOT NULL,
    model_number VARCHAR(100) NOT NULL CONSTRAINT watches_model_number_key UNIQUE,
    price NUMERIC(12,0) NOT NULL,
    stock_quantity INTEGER DEFAULT 0 NOT NULL,
    watch_type VARCHAR(20) NOT NULL,
    movement_type VARCHAR(100),
    battery_life_hours INTEGER,
    description TEXT,
    image_url TEXT,
    available BOOLEAN DEFAULT TRUE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_watch_category FOREIGN KEY (category_id) REFERENCES app.categories(id),
    CONSTRAINT chk_watch_price CHECK (price >= 0),
    CONSTRAINT chk_watch_stock CHECK (stock_quantity >= 0),
    CONSTRAINT chk_watch_type CHECK (watch_type IN ('AUTOMATIC', 'SMART')),
    CONSTRAINT chk_watch_subtype CHECK (
        (watch_type = 'AUTOMATIC' AND movement_type IS NOT NULL AND battery_life_hours IS NULL)
        OR
        (watch_type = 'SMART' AND movement_type IS NULL AND battery_life_hours IS NOT NULL AND battery_life_hours > 0)
    )
);

CREATE TABLE app.carts (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL CONSTRAINT carts_user_id_key UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_cart_user FOREIGN KEY (user_id) REFERENCES app.users(id)
);

CREATE TABLE app.cart_items (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cart_id INTEGER NOT NULL,
    watch_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT uq_cart_watch UNIQUE (cart_id, watch_id),
    CONSTRAINT chk_cart_item_quantity CHECK (quantity > 0),
    CONSTRAINT fk_cart_item_cart FOREIGN KEY (cart_id) REFERENCES app.carts(id) ON DELETE CASCADE,
    CONSTRAINT fk_cart_item_watch FOREIGN KEY (watch_id) REFERENCES app.watches(id)
);

CREATE TABLE app.orders (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    recipient_name VARCHAR(100) NOT NULL,
    recipient_phone VARCHAR(20) NOT NULL,
    shipping_address TEXT NOT NULL,
    total_amount NUMERIC(12,0) NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING' NOT NULL,
    payment_method VARCHAR(20) DEFAULT 'COD' NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_order_user FOREIGN KEY (user_id) REFERENCES app.users(id),
    CONSTRAINT chk_order_total CHECK (total_amount >= 0),
    CONSTRAINT chk_order_status CHECK (status IN ('PENDING', 'CONFIRMED', 'SHIPPING', 'DELIVERED', 'CANCELLED')),
    CONSTRAINT chk_order_payment_method CHECK (payment_method = 'COD')
);

CREATE TABLE app.order_items (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    watch_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price NUMERIC(12,0) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT uq_order_watch UNIQUE (order_id, watch_id),
    CONSTRAINT chk_order_item_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_item_price CHECK (unit_price >= 0),
    CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES app.orders(id),
    CONSTRAINT fk_order_item_watch FOREIGN KEY (watch_id) REFERENCES app.watches(id)
);

CREATE TABLE app.payments (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL CONSTRAINT payments_order_id_key UNIQUE,
    amount NUMERIC(12,0) NOT NULL,
    method VARCHAR(20) DEFAULT 'COD' NOT NULL,
    status VARCHAR(20) DEFAULT 'UNPAID' NOT NULL,
    paid_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_payment_order FOREIGN KEY (order_id) REFERENCES app.orders(id),
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    CONSTRAINT chk_payment_method CHECK (method = 'COD'),
    CONSTRAINT chk_payment_status CHECK (status IN ('UNPAID', 'PAID')),
    CONSTRAINT chk_paid_at CHECK (
        (status = 'UNPAID' AND paid_at IS NULL)
        OR
        (status = 'PAID' AND paid_at IS NOT NULL)
    )
);

COMMIT;
