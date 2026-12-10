-- =============================================================================
-- Hybrid deterministic seed dataset for Data Launchpad
-- Combines hand-crafted edge cases with generate_series() volume.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Customers (6 hand-crafted edge cases + 194 generated = 200 total)
--    - IDs 1, 3 include mixed-case / padded emails to test staging cleanup
--    - IDs 4, 5, and 181..200 intentionally have zero orders
-- -----------------------------------------------------------------------------
INSERT INTO raw.customers (name, email, country, segment, created_at, updated_at) VALUES
('Alice Johnson',   '  Alice.Johnson@Example.COM  ', 'US', 'enterprise', '2025-06-10 08:30:00Z', '2025-11-01 10:00:00Z'),
('Bob Smith',       'bob@example.com',               'GB', 'smb',        '2025-06-12 11:15:00Z', '2025-06-12 11:15:00Z'),
('Charlie Brown',   'CHARLIE@EXAMPLE.COM',           'SE', 'consumer',   '2025-06-15 14:00:00Z', '2025-09-20 09:30:00Z'),
('Diana Prince',    'diana@example.com',             'US', 'consumer',   '2025-07-01 09:00:00Z', '2025-07-01 09:00:00Z'),
('Evan Wright',     'evan@example.com',              'DE', 'enterprise', '2025-07-05 16:45:00Z', '2025-07-05 16:45:00Z'),
('Fiona Gallagher', 'fiona@example.com',             'CA', 'smb',        '2025-07-10 12:20:00Z', '2026-01-05 15:00:00Z');

INSERT INTO raw.customers (name, email, country, segment, created_at, updated_at)
SELECT
    (ARRAY['Liam', 'Noah', 'Oliver', 'Emma', 'Olivia', 'Ava', 'Sophia', 'Lucas', 'Mia', 'Ethan'])[1 + (g % 10)]
        || ' '
        || (ARRAY['Andersson', 'Miller', 'Garcia', 'Schmidt', 'Patel', 'Kim', 'Lindqvist', 'Taylor', 'Wilson', 'Brown'])[1 + ((g * 3) % 10)],
    CASE
        WHEN g % 11 = 0 THEN '  User_' || g || '@Example.COM '
        WHEN g % 7 = 0  THEN 'USER_' || g || '@example.com'
        ELSE 'user_' || g || '@example.com'
    END,
    (ARRAY['US', 'SE', 'DE', 'GB', 'CA', 'NL'])[1 + (g % 6)],
    (ARRAY['consumer', 'consumer', 'consumer', 'smb', 'smb', 'enterprise'])[1 + (g % 6)],
    TIMESTAMP WITH TIME ZONE '2025-06-01 00:00:00Z' + ((g * 43) % 360) * INTERVAL '1 day' + (g % 24) * INTERVAL '1 hour',
    TIMESTAMP WITH TIME ZONE '2025-06-01 00:00:00Z' + (((g * 43) % 360) + (g % 15)) * INTERVAL '1 day'
FROM generate_series(7, 200) AS g;

-- -----------------------------------------------------------------------------
-- 2. Products (25 catalog items across 5 categories, 3 discontinued)
-- -----------------------------------------------------------------------------
INSERT INTO raw.products (sku, name, category, unit_price, is_active, created_at) VALUES
('EL-001', 'Noise-Cancelling Headphones',  'Electronics',   249.99, TRUE,  '2025-01-10 00:00:00Z'),
('EL-002', 'Mechanical Keyboard 75%',      'Electronics',   139.50, TRUE,  '2025-01-10 00:00:00Z'),
('EL-003', 'USB-C Docking Station',        'Electronics',   189.00, TRUE,  '2025-01-15 00:00:00Z'),
('EL-004', '4K Webcam Pro',                'Electronics',   119.00, TRUE,  '2025-02-01 00:00:00Z'),
('EL-005', 'Portable SSD 2TB',             'Electronics',   165.00, FALSE, '2025-01-05 00:00:00Z'),
('HO-001', 'Ergonomic Standing Desk Mat',  'Home & Office',  54.00, TRUE,  '2025-01-12 00:00:00Z'),
('HO-002', 'LED Monitor Light Bar',        'Home & Office',  69.99, TRUE,  '2025-01-20 00:00:00Z'),
('HO-003', 'Dual Monitor Arm',             'Home & Office', 129.00, TRUE,  '2025-02-05 00:00:00Z'),
('HO-004', 'Insulated Coffee Tumbler',     'Home & Office',  32.50, TRUE,  '2025-02-10 00:00:00Z'),
('HO-005', 'Under-Desk Cable Tray',        'Home & Office',  28.00, FALSE, '2025-01-08 00:00:00Z'),
('AP-001', 'Merino Wool Crewneck',         'Apparel',        95.00, TRUE,  '2025-03-01 00:00:00Z'),
('AP-002', 'Tech Fleece Hoodie',           'Apparel',        85.00, TRUE,  '2025-03-05 00:00:00Z'),
('AP-003', 'Lightweight Rain Shell',       'Apparel',       145.00, TRUE,  '2025-03-10 00:00:00Z'),
('AP-004', 'Everyday Canvas Cap',          'Apparel',        29.00, TRUE,  '2025-03-15 00:00:00Z'),
('AP-005', 'Thermal Running Socks (3pk)',  'Apparel',        24.00, TRUE,  '2025-03-20 00:00:00Z'),
('BK-001', 'Designing Data-Intensive Apps','Books',          48.00, TRUE,  '2025-01-02 00:00:00Z'),
('BK-002', 'Fundamentals of Data Eng.',    'Books',          44.00, TRUE,  '2025-01-02 00:00:00Z'),
('BK-003', 'The Data Warehouse Toolkit',   'Books',          52.00, TRUE,  '2025-01-02 00:00:00Z'),
('BK-004', 'SQL Performance Explained',    'Books',          36.00, TRUE,  '2025-02-14 00:00:00Z'),
('BK-005', 'Analytics Engineering Guide',  'Books',          41.00, FALSE, '2025-01-04 00:00:00Z'),
('AC-001', 'Braided USB-C Cable 2m',       'Accessories',    18.50, TRUE,  '2025-01-10 00:00:00Z'),
('AC-002', 'Laptop Sleeve 14-inch',        'Accessories',    39.00, TRUE,  '2025-01-18 00:00:00Z'),
('AC-003', 'Travel Tech Organizer',        'Accessories',    45.00, TRUE,  '2025-02-22 00:00:00Z'),
('AC-004', 'Desk Felt Pad XL',             'Accessories',    34.00, TRUE,  '2025-03-01 00:00:00Z'),
('AC-005', 'Webcam Privacy Cover (3pk)',   'Accessories',    12.00, TRUE,  '2025-03-12 00:00:00Z');

-- -----------------------------------------------------------------------------
-- 3. Orders (8 hand-crafted edge cases + 792 generated = 800 total)
--    total_amount starts at 0.00 and is reconciled from raw.order_items below.
-- -----------------------------------------------------------------------------
INSERT INTO raw.orders (customer_id, status, total_amount, order_date, updated_at) VALUES
(1, 'completed', 0.00, '2026-01-11 09:00:00Z', '2026-01-11 09:05:00Z'), -- Order 1: single succeeded payment
(1, 'completed', 0.00, '2026-01-18 12:45:00Z', '2026-01-18 13:10:00Z'), -- Order 2: failed then succeeded (retry)
(2, 'pending',   0.00, '2026-01-19 16:20:00Z', '2026-01-19 16:20:00Z'), -- Order 3: pending, no payment
(3, 'cancelled', 0.00, '2026-01-20 10:10:00Z', '2026-01-20 11:00:00Z'), -- Order 4: cancelled with failed payment
(1, 'completed', 0.00, '2026-02-02 14:30:00Z', '2026-02-02 14:35:00Z'), -- Order 5: split payment (voucher + card)
(6, 'refunded',  0.00, '2026-02-10 08:15:00Z', '2026-02-14 10:00:00Z'), -- Order 6: succeeded then refunded
(2, 'completed', 0.00, '2026-02-15 17:40:00Z', '2026-02-15 17:45:00Z'), -- Order 7: includes discontinued product
(6, 'refunded',  0.00, '2026-03-01 11:00:00Z', '2026-03-03 09:00:00Z'); -- Order 8: multi-item refunded order

INSERT INTO raw.orders (customer_id, status, total_amount, order_date, updated_at)
SELECT
    -- Assign to customers 6..180 (leaving 4, 5, and 181..200 with zero orders)
    6 + ((g * 17) % 175),
    CASE
        WHEN g % 20 = 0 THEN 'refunded'
        WHEN g % 13 = 0 THEN 'cancelled'
        WHEN g % 11 = 0 THEN 'pending'
        ELSE 'completed'
    END,
    0.00,
    TIMESTAMP WITH TIME ZONE '2025-08-01 00:00:00Z'
        + ((g * 29) % 330) * INTERVAL '1 day'
        + ((g * 7) % 24) * INTERVAL '1 hour'
        + ((g * 13) % 60) * INTERVAL '1 minute',
    TIMESTAMP WITH TIME ZONE '2025-08-01 00:00:00Z'
        + (((g * 29) % 330) + (g % 4)) * INTERVAL '1 day'
        + ((g * 7) % 24) * INTERVAL '1 hour'
FROM generate_series(9, 800) AS g;

-- -----------------------------------------------------------------------------
-- 4. Order Items (hand-crafted for orders 1..8 + 1..4 items for orders 9..800)
-- -----------------------------------------------------------------------------
INSERT INTO raw.order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 16, 1,  48.00),
(1, 17, 2,  44.00),
(2,  2, 1, 139.50),
(2, 21, 2,  18.50),
(3, 23, 1,  45.00),
(4,  1, 1, 249.99),
(5,  3, 1, 189.00),
(5, 22, 1,  39.00),
(6, 11, 2,  95.00),
(7,  5, 1, 165.00), -- Discontinued product bought prior to deprecation
(7, 25, 3,  12.00),
(8,  7, 1,  69.99),
(8, 18, 1,  52.00);

INSERT INTO raw.order_items (order_id, product_id, quantity, unit_price)
SELECT
    o.id AS order_id,
    p.id AS product_id,
    1 + ((o.id + item_idx) % 3) AS quantity,
    -- Simulate historical 10% lower price on orders placed in 2025
    CASE
        WHEN o.order_date < TIMESTAMP WITH TIME ZONE '2026-01-01 00:00:00Z'
            THEN ROUND(p.unit_price * 0.90, 2)
        ELSE p.unit_price
    END AS unit_price
FROM raw.orders o
CROSS JOIN LATERAL generate_series(1, 1 + (o.id % 4)) AS item_idx
JOIN raw.products p
    ON p.id = 1 + ((o.id * 3 + item_idx * 7) % 25)
WHERE o.id >= 9;

-- Reconcile raw.orders.total_amount with line-item sums
UPDATE raw.orders o
SET total_amount = items.calc_total
FROM (
    SELECT
        order_id,
        SUM(quantity * unit_price) AS calc_total
    FROM raw.order_items
    GROUP BY order_id
) AS items
WHERE o.id = items.order_id;

-- -----------------------------------------------------------------------------
-- 5. Payments (edge cases for orders 1..8 + generated for orders 9..800)
--    Includes retried (failed -> succeeded), split (voucher + card), and refunds.
-- -----------------------------------------------------------------------------
-- Order 1: single succeeded card payment
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'card', 'succeeded', total_amount, order_date + INTERVAL '2 minutes'
FROM raw.orders WHERE id = 1;

-- Order 2: failed attempt followed by succeeded retry
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'card', 'failed', total_amount, order_date + INTERVAL '1 minute'
FROM raw.orders WHERE id = 2;

INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'card', 'succeeded', total_amount, order_date + INTERVAL '15 minutes'
FROM raw.orders WHERE id = 2;

-- Order 3: pending (intentionally no payment row)

-- Order 4: cancelled with failed card attempt
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'card', 'failed', total_amount, order_date + INTERVAL '5 minutes'
FROM raw.orders WHERE id = 4;

-- Order 5: split payment (voucher + card)
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'voucher', 'succeeded', 50.00, order_date + INTERVAL '1 minute'
FROM raw.orders WHERE id = 5;

INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'card', 'succeeded', total_amount - 50.00, order_date + INTERVAL '2 minutes'
FROM raw.orders WHERE id = 5;

-- Orders 6 & 8: refunded (original succeeded payment + refund transaction)
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'card', 'succeeded', total_amount, order_date + INTERVAL '3 minutes'
FROM raw.orders WHERE id IN (6, 8);

INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'card', 'refunded', total_amount, updated_at
FROM raw.orders WHERE id IN (6, 8);

-- Order 7: bank transfer
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT id, 'bank_transfer', 'succeeded', total_amount, order_date + INTERVAL '10 minutes'
FROM raw.orders WHERE id = 7;

-- Generated payments for orders 9..800:
-- (a) Standard single succeeded payment for completed orders (non-split)
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT
    id,
    CASE WHEN id % 4 = 0 THEN 'bank_transfer' ELSE 'card' END,
    'succeeded',
    total_amount,
    order_date + INTERVAL '5 minutes'
FROM raw.orders
WHERE id >= 9
  AND status = 'completed'
  AND id % 10 <> 0;

-- (b) Split payments (20% voucher + 80% card) for every 10th completed order
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT
    id,
    'voucher',
    'succeeded',
    ROUND(total_amount * 0.20, 2),
    order_date + INTERVAL '2 minutes'
FROM raw.orders
WHERE id >= 9
  AND status = 'completed'
  AND id % 10 = 0;

INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT
    id,
    'card',
    'succeeded',
    total_amount - ROUND(total_amount * 0.20, 2),
    order_date + INTERVAL '3 minutes'
FROM raw.orders
WHERE id >= 9
  AND status = 'completed'
  AND id % 10 = 0;

-- (c) Earlier failed retry attempt on every 5th completed order
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT
    id,
    'card',
    'failed',
    total_amount,
    order_date + INTERVAL '1 minute'
FROM raw.orders
WHERE id >= 9
  AND status = 'completed'
  AND id % 5 = 0;

-- (d) Refunded orders: original succeeded + subsequent refund record
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT
    id,
    'card',
    'succeeded',
    total_amount,
    order_date + INTERVAL '4 minutes'
FROM raw.orders
WHERE id >= 9
  AND status = 'refunded';

INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT
    id,
    'card',
    'refunded',
    total_amount,
    updated_at
FROM raw.orders
WHERE id >= 9
  AND status = 'refunded';

-- (e) Cancelled orders (half have a failed payment attempt)
INSERT INTO raw.payments (order_id, payment_method, status, amount, paid_at)
SELECT
    id,
    'card',
    'failed',
    total_amount,
    order_date + INTERVAL '2 minutes'
FROM raw.orders
WHERE id >= 9
  AND status = 'cancelled'
  AND id % 2 = 0;
