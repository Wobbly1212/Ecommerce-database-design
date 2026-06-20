-- =============================================================================
-- E-Commerce Platform — Sample Data
-- =============================================================================
-- Small, internally-consistent dataset for exercising the schema and queries.
-- Load order respects foreign-key dependencies. Run after schema.sql.
-- =============================================================================

-- customers (type: FALSE = individual, TRUE = company)
INSERT INTO customer (customer_id, type, name, email, phone_number) VALUES
    (1, FALSE, 'Diako Darabi',     'diako@example.com',    '+39 333 1112233'),
    (2, FALSE, 'Sara Bianchi',     'sara.b@example.com',   '+39 340 9988776'),
    (3, TRUE,  'Acme Retail Srl',  'orders@acme.example',  '+39 02 5550100'),
    (4, TRUE,  'NovaTech SpA',     'buy@novatech.example', '+39 06 5550200');

INSERT INTO individual (customer_id, date_of_birth, gender) VALUES
    (1, '1998-04-12', TRUE),
    (2, '1995-11-30', FALSE);

INSERT INTO company (customer_id, contact_person) VALUES
    (3, 'Giulia Rossi'),
    (4, 'Marco Verdi');

INSERT INTO framework_contract (contract_id, company_id, terms, starting_date, ending_date) VALUES
    (1, 3, 'Net 30, volume tier B', '2025-01-01', '2025-12-31'),
    (2, 4, 'Net 60, volume tier A', '2025-03-01', NULL);

INSERT INTO address (address_id, address, customer_id) VALUES
    (1, 'Via Roma 10, 80100 Napoli',      1),
    (2, 'Corso Italia 5, 20100 Milano',   2),
    (3, 'Viale Industria 22, 20100 Milano', 3);

-- catalogue
INSERT INTO category (category_id, name, description) VALUES
    (1, 'Electronics', 'Devices and accessories'),
    (2, 'Books',       'Physical and digital books'),
    (3, 'Services',    'Subscriptions and training');

-- items (type: FALSE = physical product, TRUE = service)
INSERT INTO item (item_id, type, name, description, price) VALUES
    (10, FALSE, 'Wireless Mouse',        'Bluetooth optical mouse',        24.90),
    (11, FALSE, 'Mechanical Keyboard',   'Hot-swappable, 75% layout',      89.00),
    (12, FALSE, 'SQL in 24 Hours',       'Paperback, 6th edition',         29.99),
    (13, TRUE,  'Cloud Backup Monthly',  'Subscription service',            7.99),
    (14, TRUE,  'Advanced SQL Workshop', 'Live training program',         199.00);

INSERT INTO inventory (inventory_id, item_id, quantity_available, last_restock_date, warehouse_location) VALUES
    (100, 10, 150, '2026-05-20', 'Milan-A'),
    (101, 11,  60, '2026-06-01', 'Milan-A'),
    (102, 12, 300, '2026-04-15', 'Rome-B');

INSERT INTO product (item_id, category_id, stock_quantity, inventory_id) VALUES
    (10, 1, 150, 100),
    (11, 1,  60, 101),
    (12, 2, 300, 102);

INSERT INTO subscription (item_id, duration, benefit) VALUES
    (13, 30, 'Unlimited encrypted cloud storage');

INSERT INTO training_program (item_id, tp_starting_date, tp_ending_date) VALUES
    (14, '2026-07-01', '2026-07-03');

-- fulfilment
INSERT INTO shipping_company (shipping_company_id, tracking_number, name) VALUES
    (1, 'TRK-0099123', 'BRT Express'),
    (2, 'TRK-0099124', 'GLS Italy');

INSERT INTO orders (order_id, customer_id, shipping_company_id, status, delivery_address) VALUES
    (1000, 1, 1, 'delivered', 'Via Roma 10, 80100 Napoli'),
    (1001, 2, 2, 'shipped',   'Corso Italia 5, 20100 Milano'),
    (1002, 3, 1, 'pending',   'Viale Industria 22, 20100 Milano');

INSERT INTO order_item (order_item_id, order_id, item_id, quantity, price) VALUES
    (1, 1000, 10, 1,  24.90),
    (2, 1000, 12, 2,  29.99),
    (3, 1001, 11, 1,  89.00),
    (4, 1001, 13, 1,   7.99),
    (5, 1002, 10, 20, 24.90),
    (6, 1002, 14, 1, 199.00);

INSERT INTO review (review_id, customer_id, order_item_id, rating, comment) VALUES
    (1, 1, 1, 5, 'Great mouse, very responsive'),
    (2, 1, 2, 4, 'Solid intro to SQL'),
    (3, 2, 3, 5, 'Love the keyboard feel');

-- supply side
INSERT INTO supplier (supplier_id, inventory_id, company_name, contact_info) VALUES
    (1, 100, 'PeripheralCo',   'sales@peripheralco.example'),
    (2, 102, 'BookWholesale',  'orders@bookwholesale.example');

INSERT INTO stock_record (supplier_id, product_id) VALUES
    (1, 10),
    (1, 11),
    (2, 12);

INSERT INTO supply_record (supplier_id, inventory_id) VALUES
    (1, 100),
    (1, 101),
    (2, 102);
