-- =============================================================================
-- E-Commerce Platform — Example Analytical Queries
-- =============================================================================
-- Demonstrates joins across the model. Run after schema.sql + seed.sql.
-- Written for PostgreSQL; all of these also run on SQLite 3.
-- =============================================================================

-- 1. Order total per order (sum of line items), with the customer's name.
SELECT  o.order_id,
        c.name                              AS customer,
        o.status,
        SUM(oi.quantity * oi.price)         AS order_total
FROM    orders o
JOIN    customer c   ON c.customer_id = o.customer_id
JOIN    order_item oi ON oi.order_id   = o.order_id
GROUP BY o.order_id, c.name, o.status
ORDER BY order_total DESC;

-- 2. Top-selling items by units sold.
SELECT  i.item_id,
        i.name,
        SUM(oi.quantity)                    AS units_sold,
        SUM(oi.quantity * oi.price)         AS revenue
FROM    order_item oi
JOIN    item i ON i.item_id = oi.item_id
GROUP BY i.item_id, i.name
ORDER BY units_sold DESC;

-- 3. Average rating per item (only items that have at least one review).
SELECT  i.name,
        ROUND(AVG(r.rating), 2)             AS avg_rating,
        COUNT(*)                            AS num_reviews
FROM    review r
JOIN    order_item oi ON oi.order_item_id = r.order_item_id
JOIN    item i        ON i.item_id        = oi.item_id
GROUP BY i.name
ORDER BY avg_rating DESC;

-- 4. Lifetime spend per customer, individuals and companies side by side.
SELECT  c.customer_id,
        c.name,
        CASE WHEN c.type THEN 'company' ELSE 'individual' END AS customer_kind,
        COALESCE(SUM(oi.quantity * oi.price), 0)              AS lifetime_spend
FROM    customer c
LEFT JOIN orders o     ON o.customer_id   = c.customer_id
LEFT JOIN order_item oi ON oi.order_id    = o.order_id
GROUP BY c.customer_id, c.name, c.type
ORDER BY lifetime_spend DESC;

-- 5. Inventory health: products whose available stock has dropped below 100.
SELECT  i.name        AS product,
        cat.name      AS category,
        inv.quantity_available,
        inv.warehouse_location,
        inv.last_restock_date
FROM    product p
JOIN    item i        ON i.item_id        = p.item_id
JOIN    inventory inv ON inv.inventory_id = p.inventory_id
LEFT JOIN category cat ON cat.category_id = p.category_id
WHERE   inv.quantity_available < 100
ORDER BY inv.quantity_available ASC;

-- 6. Which suppliers can replenish each product (many-to-many via stock_record).
SELECT  i.name                  AS product,
        s.company_name          AS supplier,
        s.contact_info
FROM    stock_record sr
JOIN    product p   ON p.item_id     = sr.product_id
JOIN    item i      ON i.item_id     = p.item_id
JOIN    supplier s  ON s.supplier_id = sr.supplier_id
ORDER BY product, supplier;

-- 7. Service catalogue: subscriptions and training programs in one view
--    (exercises the item -> {subscription, training_program} hierarchy).
SELECT  i.name,
        'subscription'          AS service_type,
        i.price,
        sub.duration || ' days' AS detail
FROM    subscription sub
JOIN    item i ON i.item_id = sub.item_id
UNION ALL
SELECT  i.name,
        'training_program'      AS service_type,
        i.price,
        tp.tp_starting_date || ' → ' || tp.tp_ending_date AS detail
FROM    training_program tp
JOIN    item i ON i.item_id = tp.item_id
ORDER BY service_type, name;

-- 8. Companies with an active framework contract (no end date, or end date in future).
SELECT  c.name                  AS company,
        co.contact_person,
        fc.terms,
        fc.starting_date,
        fc.ending_date
FROM    framework_contract fc
JOIN    company co ON co.customer_id = fc.company_id
JOIN    customer c ON c.customer_id  = co.customer_id
WHERE   fc.ending_date IS NULL OR fc.ending_date >= CURRENT_DATE
ORDER BY company;
