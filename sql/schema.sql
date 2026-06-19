-- =============================================================================
-- E-Commerce Platform — Logical Schema (DDL)
-- =============================================================================
-- Implements the relational model in docs/Relational_Model.png, normalized to
-- 3NF. Target dialect: PostgreSQL. It also loads on SQLite 3.23+ (used for the
-- CI sanity check); for strict FK enforcement on SQLite run `PRAGMA foreign_keys = ON;`.
--
-- Faithful to the diagram, with a few deliberate type corrections where the
-- diagram used INT for non-numeric data (flagged inline with NOTE):
--   * phone numbers / tracking numbers  -> VARCHAR  (leading zeros, '+', spaces)
--   * last-restock / contract dates      -> DATE
--   * monetary values                    -> NUMERIC(10,2)
--   * ratings                            -> INT with a 1..5 CHECK
--
-- Generalization hierarchies from the EER model are mapped with the
-- "one table per subclass sharing the superclass PK" pattern:
--   customer -> { individual, company }
--   item     -> { product, subscription, training_program }
-- =============================================================================

-- ---- core party / customer hierarchy ---------------------------------------

CREATE TABLE customer (
    customer_id   INTEGER       PRIMARY KEY,
    type          BOOLEAN       NOT NULL,            -- FALSE = individual, TRUE = company
    name          VARCHAR(120)  NOT NULL,
    email         VARCHAR(160)  NOT NULL UNIQUE,
    phone_number  VARCHAR(20)                        -- NOTE: VARCHAR, not INT
);

CREATE TABLE address (
    address_id    INTEGER       PRIMARY KEY,
    address       VARCHAR(255)  NOT NULL,
    customer_id   INTEGER       NOT NULL REFERENCES customer(customer_id)
);

CREATE TABLE individual (
    customer_id   INTEGER       PRIMARY KEY REFERENCES customer(customer_id),
    date_of_birth DATE,
    gender        BOOLEAN
);

CREATE TABLE company (
    customer_id    INTEGER      PRIMARY KEY REFERENCES customer(customer_id),
    contact_person VARCHAR(120)
);

CREATE TABLE framework_contract (
    contract_id   INTEGER       PRIMARY KEY,
    company_id    INTEGER       NOT NULL REFERENCES company(customer_id),
    terms         VARCHAR(255),
    starting_date DATE          NOT NULL,
    ending_date   DATE,
    CHECK (ending_date IS NULL OR ending_date >= starting_date)
);

-- ---- catalogue / item hierarchy --------------------------------------------

CREATE TABLE item (
    item_id       INTEGER       PRIMARY KEY,
    type          BOOLEAN       NOT NULL,            -- distinguishes physical vs. service items
    name          VARCHAR(160)  NOT NULL,
    description   VARCHAR(500),
    price         NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE category (
    category_id   INTEGER       PRIMARY KEY,
    name          VARCHAR(120)  NOT NULL,
    description   VARCHAR(500)
);

CREATE TABLE inventory (
    inventory_id        INTEGER  PRIMARY KEY,
    item_id             INTEGER  NOT NULL REFERENCES item(item_id),
    quantity_available  INTEGER  NOT NULL DEFAULT 0 CHECK (quantity_available >= 0),
    last_restock_date   DATE,                        -- NOTE: DATE, not INT
    warehouse_location  VARCHAR(120)
);

CREATE TABLE product (
    item_id        INTEGER      PRIMARY KEY REFERENCES item(item_id),
    category_id    INTEGER      REFERENCES category(category_id),
    stock_quantity INTEGER      NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    inventory_id   INTEGER      REFERENCES inventory(inventory_id)
);

CREATE TABLE subscription (
    item_id       INTEGER       PRIMARY KEY REFERENCES item(item_id),
    duration      INTEGER       CHECK (duration > 0),   -- duration in days
    benefit       VARCHAR(255)
);

CREATE TABLE training_program (
    item_id          INTEGER    PRIMARY KEY REFERENCES item(item_id),
    tp_starting_date DATE,
    tp_ending_date   DATE,
    CHECK (tp_ending_date IS NULL OR tp_ending_date >= tp_starting_date)
);

-- ---- ordering / fulfilment -------------------------------------------------

CREATE TABLE shipping_company (
    shipping_company_id INTEGER  PRIMARY KEY,
    tracking_number     VARCHAR(40),                 -- NOTE: VARCHAR, not INT
    name                VARCHAR(120) NOT NULL         -- NOTE: VARCHAR, not INT
);

CREATE TABLE orders (                                -- "Order" is a reserved word -> orders
    order_id            INTEGER  PRIMARY KEY,
    customer_id         INTEGER  NOT NULL REFERENCES customer(customer_id),
    shipping_company_id INTEGER  REFERENCES shipping_company(shipping_company_id),
    status              VARCHAR(40) NOT NULL DEFAULT 'pending',
    delivery_address    VARCHAR(255)
);

CREATE TABLE order_item (
    order_item_id INTEGER       PRIMARY KEY,
    order_id      INTEGER       NOT NULL REFERENCES orders(order_id),
    item_id       INTEGER       NOT NULL REFERENCES item(item_id),
    quantity      INTEGER       NOT NULL CHECK (quantity > 0),
    price         NUMERIC(10,2) NOT NULL CHECK (price >= 0),  -- unit price captured at order time
    UNIQUE (order_id, item_id)
);

CREATE TABLE review (
    review_id     INTEGER       PRIMARY KEY,
    customer_id   INTEGER       NOT NULL REFERENCES customer(customer_id),
    order_item_id INTEGER       NOT NULL REFERENCES order_item(order_item_id),
    rating        INTEGER       NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment       VARCHAR(1000)
);

-- ---- supply side -----------------------------------------------------------

CREATE TABLE supplier (
    supplier_id  INTEGER        PRIMARY KEY,
    inventory_id INTEGER        REFERENCES inventory(inventory_id),
    company_name VARCHAR(160)   NOT NULL,
    contact_info VARCHAR(255)
);

-- many-to-many: which suppliers can supply which products
CREATE TABLE stock_record (
    supplier_id INTEGER NOT NULL REFERENCES supplier(supplier_id),
    product_id  INTEGER NOT NULL REFERENCES product(item_id),
    PRIMARY KEY (supplier_id, product_id)
);

-- many-to-many: which suppliers replenish which inventory locations
CREATE TABLE supply_record (
    supplier_id  INTEGER NOT NULL REFERENCES supplier(supplier_id),
    inventory_id INTEGER NOT NULL REFERENCES inventory(inventory_id),
    PRIMARY KEY (supplier_id, inventory_id)
);

-- ---- helpful indexes on foreign keys ---------------------------------------
CREATE INDEX idx_address_customer      ON address(customer_id);
CREATE INDEX idx_orders_customer       ON orders(customer_id);
CREATE INDEX idx_orders_shipping       ON orders(shipping_company_id);
CREATE INDEX idx_order_item_order      ON order_item(order_id);
CREATE INDEX idx_order_item_item       ON order_item(item_id);
CREATE INDEX idx_review_customer       ON review(customer_id);
CREATE INDEX idx_review_order_item     ON review(order_item_id);
CREATE INDEX idx_product_category      ON product(category_id);
CREATE INDEX idx_inventory_item        ON inventory(item_id);
