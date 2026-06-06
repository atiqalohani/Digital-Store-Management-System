-- ============================================================
-- DIGITAL STORE MANAGEMENT SYSTEM
-- SQL Server Database Project
-- ============================================================

CREATE DATABASE digital_store_management_system;
GO
USE digital_store_management_system;
GO

-- =====================================================
-- CRITERIA: 3NF NORMALIZATION ARCHITECTURE
-- =====================================================
CREATE TABLE Locations (
postal_code VARCHAR(20) NOT NULL,
city        VARCHAR(50)  NOT NULL,
country     VARCHAR(50)  NOT NULL,
CONSTRAINT pk_locations PRIMARY KEY (postal_code)
);
GO

-- =====================================================
-- CRITERIA: DDL COMMANDS & DATA TYPES (12 TABLES)
-- =====================================================

-- TABLE 1: Categories
CREATE TABLE Categories (
category_id   INT          NOT NULL,
category_name VARCHAR(100) NOT NULL,
CONSTRAINT pk_categories PRIMARY KEY (category_id),
CONSTRAINT uq_category_name UNIQUE (category_name)
);

-- TABLE 2: Customers
CREATE TABLE Customers (
customer_id INT          NOT NULL,
full_name   VARCHAR(100) NOT NULL,
email       VARCHAR(100) NOT NULL,
phone       VARCHAR(20),
postal_code VARCHAR(20),
address     VARCHAR(200),
CONSTRAINT pk_customers PRIMARY KEY (customer_id),
CONSTRAINT uq_customers_email UNIQUE (email),
CONSTRAINT fk_customers_location FOREIGN KEY (postal_code) REFERENCES Locations(postal_code)
);

-- TABLE 3: Products
CREATE TABLE Products (
product_id   INT            NOT NULL,
category_id  INT            NOT NULL,
product_name VARCHAR(200)   NOT NULL,
price        DECIMAL(10, 2) NOT NULL,
stock        INT            DEFAULT 0,
is_active    SMALLINT       DEFAULT 1,
CONSTRAINT pk_products PRIMARY KEY (product_id),
CONSTRAINT chk_product_price CHECK (price > 0),
CONSTRAINT fk_products_category 
FOREIGN KEY (category_id) REFERENCES Categories (category_id) 
ON DELETE NO ACTION ON UPDATE CASCADE
);

-- TABLE 4: Discounts
CREATE TABLE Discounts (
discount_id  INT            NOT NULL,
code         VARCHAR(50)    NOT NULL,
percentage   DECIMAL(5, 2)  NOT NULL,
valid_until  DATE           NOT NULL,
CONSTRAINT pk_discounts PRIMARY KEY (discount_id),
CONSTRAINT uq_discount_code UNIQUE (code),
CONSTRAINT chk_discount_pct CHECK (percentage BETWEEN 1 AND 100)
);

-- TABLE 5: Orders
CREATE TABLE Orders (
order_id    INT            NOT NULL,
customer_id INT            NOT NULL,
discount_id INT            DEFAULT NULL,
total       DECIMAL(10, 2) NOT NULL,
status      VARCHAR(20)    DEFAULT 'PENDING',
order_date  DATE           DEFAULT GETDATE(),
CONSTRAINT pk_orders PRIMARY KEY (order_id),
CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES Customers (customer_id) 
ON DELETE NO ACTION ON UPDATE CASCADE,
CONSTRAINT fk_orders_discount FOREIGN KEY (discount_id) REFERENCES Discounts (discount_id) 
ON DELETE SET NULL ON UPDATE CASCADE
);

-- TABLE 6: Order_Items
CREATE TABLE Order_Items (
item_id    INT            NOT NULL,
order_id   INT            NOT NULL,
product_id INT            NOT NULL,
quantity   INT            NOT NULL,
unit_price DECIMAL(10, 2) NOT NULL,
CONSTRAINT pk_order_items PRIMARY KEY (item_id),
CONSTRAINT chk_oi_quantity CHECK (quantity > 0),
CONSTRAINT fk_oi_order FOREIGN KEY (order_id) REFERENCES Orders (order_id) 
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES Products (product_id) 
ON DELETE NO ACTION ON UPDATE CASCADE
);

-- TABLE 7: Reviews
CREATE TABLE Reviews (
review_id   INT          NOT NULL,
product_id  INT          NOT NULL,
customer_id INT          NOT NULL,
rating      INT          NOT NULL,
comment     VARCHAR(MAX),
CONSTRAINT pk_reviews PRIMARY KEY (review_id),
CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5),
CONSTRAINT fk_reviews_product FOREIGN KEY (product_id) REFERENCES Products (product_id)
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_reviews_customer FOREIGN KEY (customer_id) REFERENCES Customers (customer_id) 
ON DELETE CASCADE ON UPDATE CASCADE
);

-- TABLE 8: Audit_Log
CREATE TABLE Audit_Log (
log_id     INT IDENTITY(1,1) NOT NULL,
table_name VARCHAR(50)  NOT NULL,
action     VARCHAR(20)  NOT NULL,
record_id  INT          NOT NULL,
done_at    DATETIME2    DEFAULT GETDATE(),
details    VARCHAR(MAX) NULL,
CONSTRAINT pk_audit_log PRIMARY KEY (log_id)
);

-- TABLE 9: Suppliers
CREATE TABLE Suppliers (
supplier_id   INT          NOT NULL,
supplier_name VARCHAR(150) NOT NULL,
email         VARCHAR(100) NOT NULL,
phone         VARCHAR(20),
postal_code   VARCHAR(20),
address       VARCHAR(200),
CONSTRAINT pk_suppliers PRIMARY KEY (supplier_id),
CONSTRAINT uq_suppliers_email UNIQUE (email),
CONSTRAINT fk_suppliers_location FOREIGN KEY (postal_code) REFERENCES Locations(postal_code)
);

-- TABLE 10: Inventory
CREATE TABLE Inventory (
inventory_id  INT IDENTITY(1,1) NOT NULL,
product_id    INT       NOT NULL,
supplier_id   INT       NOT NULL,
quantity      INT       NOT NULL,
reorder_level INT       DEFAULT 10,
last_updated  DATETIME2 DEFAULT GETDATE(),
CONSTRAINT pk_inventory PRIMARY KEY (inventory_id),
CONSTRAINT chk_inv_quantity CHECK (quantity >= 0),
CONSTRAINT fk_inv_product FOREIGN KEY (product_id) REFERENCES Products (product_id) 
ON DELETE CASCADE ON UPDATE CASCADE,
CONSTRAINT fk_inv_supplier FOREIGN KEY (supplier_id) REFERENCES Suppliers (supplier_id) 
ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- TABLE 11: Employees
CREATE TABLE Employees (
employee_id INT            NOT NULL,
full_name   VARCHAR(100)   NOT NULL,
email       VARCHAR(100)   NOT NULL,
phone       VARCHAR(20),
role        VARCHAR(50)    DEFAULT 'Staff',
salary      DECIMAL(10, 2) NOT NULL,
hire_date   DATE           NOT NULL,
address     VARCHAR(200),
CONSTRAINT pk_employees PRIMARY KEY (employee_id),
CONSTRAINT chk_emp_salary CHECK (salary > 0),
CONSTRAINT uq_employees_email UNIQUE (email)
);

-- TABLE 12: Payments
CREATE TABLE Payments (
payment_id     INT            NOT NULL,
order_id       INT            NOT NULL,
amount         DECIMAL(10, 2) NOT NULL,
payment_method VARCHAR(50)    NOT NULL,
payment_date   DATETIME2      DEFAULT GETDATE(),
CONSTRAINT pk_payments PRIMARY KEY (payment_id),
CONSTRAINT chk_payment_amount CHECK (amount >= 0),
CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES Orders (order_id) ON DELETE CASCADE ON UPDATE NO ACTION
);
GO

-- =====================================================
-- CRITERIA: DDL LIFE CYCLE LIFESPAN (ALTER / DROP)
-- =====================================================
ALTER TABLE Customers ADD baseline_test_column INT;
ALTER TABLE Customers DROP COLUMN baseline_test_column;
GO

-- =====================================================
-- PERFORMANCE INFRASTRUCTURE: INDEXES
-- =====================================================
CREATE INDEX idx_products_category  ON Products    (category_id);
CREATE INDEX idx_orders_customer    ON Orders      (customer_id);
CREATE INDEX idx_orderitems_order   ON Order_Items (order_id);
CREATE INDEX idx_reviews_product    ON Reviews     (product_id);
CREATE INDEX idx_inventory_product  ON Inventory   (product_id);
CREATE INDEX idx_inventory_supplier ON Inventory   (supplier_id);
CREATE INDEX idx_payments_order     ON Payments    (order_id);
GO

-- =====================================================
-- CRITERIA: DML DATA POPULATION (15 RECORDS PER TABLE)
-- =====================================================

-- 1. Locations (15 Records)
INSERT INTO Locations VALUES
('75500', 'Karachi', 'Pakistan'), ('54000', 'Lahore', 'Pakistan'), ('44000', 'Islamabad', 'Pakistan'),
('25000', 'Peshawar', 'Pakistan'), ('87300', 'Quetta', 'Pakistan'), ('60000', 'Multan', 'Pakistan'),
('38000', 'Faisalabad', 'Pakistan'), ('51310', 'Sialkot', 'Pakistan'), ('52250', 'Gujranwala', 'Pakistan'),
('71000', 'Hyderabad', 'Pakistan'), ('65200', 'Sukkur', 'Pakistan'), ('63100', 'Bahawalpur', 'Pakistan'),
('22060', 'Abbottabad', 'Pakistan'), ('23200', 'Swat', 'Pakistan'), ('47000', 'Taxila', 'Pakistan');

-- 2. Categories (15 Records)
INSERT INTO Categories VALUES
(1, 'Laptops & Computers'), (2, 'Smartphones & Tablets'), (3, 'Audio & Headphones'),
(4, 'Wearable Technology'), (5, 'Cameras & Drones'), (6, 'Gaming Consoles & Accessories'),
(7, 'Smart Home Devices'), (8, 'Storage & Memory'), (9, 'Computer Components'), (10, 'Network & Connectivity'),
(11, 'Printers & Scanners'), (12, 'Office Electronics'), (13, 'Software & Licenses'), (14, 'Projectors & Displays'), (15, 'Accessories & Cables');

-- 3. Customers (15 Records)
INSERT INTO Customers VALUES
(1, 'Ahmed Raza', 'ahmed.raza@email.com', '0300-1234567', '75500', 'DHA Phase 8'),
(2, 'Fatima Zahra', 'fatima.zahra@email.com', '0301-2345678', '54000', 'Gulberg III'),
(3, 'Muhammad Ali', 'm.ali@email.com', '0302-3456789', '44000', 'F-10 Markaz'),
(4, 'Ayesha Siddiqui', 'ayesha.s@email.com', '0303-4567890', '47000', 'Saddar'),
(5, 'Usman Khan', 'usman.khan@email.com', '0304-5678901', '25000', 'University Town'),
(6, 'Sana Mirza', 'sana.mirza@email.com', '0305-6789012', '87300', 'Jinnah Town'),
(7, 'Hamza Chaudhry', 'hamza.c@email.com', '0306-7890123', '60000', 'Cantt'),
(8, 'Zainab Tariq', 'zainab.t@email.com', '0307-8901234', '38000', 'Madina Town'),
(9, 'Bilal Ahmed', 'bilal.ahmed@email.com', '0308-9012345', '51310', 'Gondal Road'),
(10, 'Hira Aslam', 'hira.aslam@email.com', '0309-0123456', '52250', 'Satellite Town'),
(11, 'Omar Farooq', 'omar.farooq@email.com', '0310-1234567', '71000', 'Latifabad'),
(12, 'Alisha Naeem', 'alisha.naeem@email.com', '0311-2345678', '65200', 'Ghauspur'),
(13, 'Saad Rafiq', 'saad.rafiq@email.com', '0312-3456789', '63100', 'Model Town'),
(14, 'Maryam Noor', 'maryam.noor@email.com', '0313-4567890', '22060', 'Nathia Gali Road'),
(15, 'Shahid Afridi', 'shahid.a@email.com', '0314-5678901', '75500', 'Gulshan-e-Iqbal');

-- 4. Discounts (15 Records)
INSERT INTO Discounts VALUES
(1, 'SAVE10', 10.00, '2027-12-31'), (2, 'SUPER20', 20.00, '2027-06-30'), (3, 'MEGA30', 30.00, '2026-12-31'),
(4, 'FLASH50', 50.00, '2026-07-15'), (5, 'WELCOME5', 5.00, '2028-01-01'), (6, 'EID2026', 15.00, '2026-08-30'),
(7, 'PROP12', 12.00, '2027-01-01'), (8, 'TECH25', 25.00, '2026-11-11'), (9, 'AUDIO5', 5.00, '2027-03-01'),
(10, 'GAMER40', 40.00, '2026-09-30'), (11, 'OFFICE10', 10.00, '2027-05-01'), (12, 'DISC18', 18.00, '2026-12-25'),
(13, 'DEAL8', 8.00, '2027-08-08'), (14, 'CLEAR60', 60.00, '2026-06-30'), (15, 'FINAL5', 5.00, '2028-12-31');

-- 5. Products (15 Records)
INSERT INTO Products VALUES
(1, 1, 'ProBook 15X', 999.99, 50, 1), (2, 1, 'Zenith Gaming PC', 1499.99, 25, 1), (3, 2, 'Phablet Neo 6', 699.99, 80, 1),
(4, 3, 'Acoustic Over-Ear ANC', 299.99, 110, 1), (5, 4, 'FitTrack Watch v4', 199.99, 130, 1), (6, 5, 'Mirrorless 4K Creator', 1199.99, 28, 1),
(7, 6, 'Nexus Console 8K', 499.99, 75, 1), (8, 7, 'Hub Voice Assistant', 89.99, 140, 1), (9, 8, 'NVMe SSD 1TB Fast', 109.99, 190, 1),
(10, 9, 'GPU Vulcan RTX 12GB', 799.99, 22, 1), (11, 10, 'Gigabit Switch 8-Port', 34.99, 120, 1), (12, 11, 'LaserJet Pro M404n', 249.99, 15, 1),
(13, 12, 'Digital Voice Recorder', 79.99, 45, 1), (14, 13, 'OS Professional License', 149.99, 200, 1), (15, 14, '4K Home Theater Projector', 899.99, 12, 1);

-- 6. Suppliers (15 Records)
INSERT INTO Suppliers VALUES
(1, 'Global Tech Logistics', 'contact@globaltech.com', '555-9001', '75500', 'Karachi Port Facility'),
(2, 'Apex Component Solutions', 'sales@apexcomp.com', '555-9002', '54000', 'Lahore Industrial Estate'),
(3, 'Silicon Valley Distrib.', 'order@svdist.com', '555-9003', '44000', 'Islamabad I-9 Markaz'),
(4, 'EuroConnector GmbH', 'info@euroconnect.de', '555-9004', '25000', 'Peshawar Cantt Line'),
(5, 'Pacific Rim Logistics', 'pacific@rimlog.com', '555-9005', '87300', 'Quetta Joint Road'),
(6, 'Northern Tech Warehousing', 'north@techwarehouse.ca', '555-9006', '60000', 'Multan Bypass'),
(7, 'Southern Electronics', 'south@elec.com', '555-9007', '38000', 'Faisalabad Textile Zone'),
(8, 'Eastern Digital Hub', 'hub@easterndigital.sg', '555-9008', '51310', 'Sialkot Export Wing'),
(9, 'Astra Drone Manufacturer', 'support@astradrones.com', '555-9009', '52250', 'Gujranwala Estate'),
(10, 'SoundCraft Audio Factory', 'build@soundcraftfac.com', '555-9010', '71000', 'Hyderabad Autobhan'),
(11, 'Siddique Printers Ltd', 'siddique@print.com', '555-9011', '65200', 'Sukkur Main'),
(12, 'Indus License House', 'indus@licenses.com', '555-9012', '63100', 'Bahawalpur Center'),
(13, 'Karakoram Optics', 'karakoram@optics.com', '555-9013', '22060', 'Abbottabad Town'),
(14, 'DisplayTech Solutions', 'display@tech.com', '555-9014', '23200', 'Swat City Market'),
(15, 'Taxila Component Matrix', 'matrix@taxila.com', '555-9015', '47000', 'Taxila Heavy Industry');

-- 7. Employees (15 Records)
INSERT INTO Employees VALUES
(1, 'Ali Raza Ansari', 'ali.ansari@digitalstore.com', '0300-1111111', 'Store Manager', 85000.00, '2021-03-15', 'Karachi, DHA'),
(2, 'Sara Ahmed', 'sara.ahmed@digitalstore.com', '0301-2222222', 'Assistant Manager', 65000.00, '2022-06-01', 'Lahore, Gulberg'),
(3, 'Hassan Tariq', 'hassan.t@digitalstore.com', '0302-3333333', 'Inventory Specialist', 50000.00, '2023-01-15', 'Islamabad, F-8'),
(4, 'Amina Bilal', 'amina.b@digitalstore.com', '0303-4444444', 'Customer Support', 45000.00, '2023-08-12', 'Rawalpindi, Saddar'),
(5, 'Bilal Qureshi', 'bilal.q@digitalstore.com', '0304-5555555', 'Sales Associate', 40000.00, '2024-02-10', 'Peshawar, University Town'),
(6, 'Farah Khan', 'farah.k@digitalstore.com', '0305-6666666', 'Sales Associate', 40000.00, '2024-05-19', 'Multan, Cantt'),
(7, 'Omar Farooq', 'omar.f@digitalstore.com', '0306-7777777', 'IT Support', 60000.00, '2022-11-01', 'Faisalabad, Peoples Colony'),
(8, 'Zara Sheikh', 'zara.s@digitalstore.com', '0307-8888888', 'Cashier', 35000.00, '2025-01-05', 'Sialkot, Paris Road'),
(9, 'Noman Akhtar', 'noman.a@digitalstore.com', '0308-9999999', 'Data Analyst', 70000.00, '2023-04-20', 'Hyderabad, Latifabad'),
(10, 'Mahnoor Ali', 'mahnoor.a@digitalstore.com', '0309-0000000', 'Marketing Specialist', 60000.00, '2024-09-01', 'Quetta, Jinnah Town'),
(11, 'Kashif Mehmood', 'kashif.m@digitalstore.com', '0310-2222333', 'Cashier', 35000.00, '2025-02-10', 'Sukkur, Barrage Road'),
(12, 'Zainab Bibi', 'zainab.b@digitalstore.com', '0311-3334444', 'Customer Support', 45000.00, '2024-01-15', 'Bahawalpur, Cantt'),
(13, 'Sohail Tanveer', 'sohail.t@digitalstore.com', '0312-4445555', 'Sales Associate', 40000.00, '2024-07-20', 'Abbottabad, Mandian'),
(14, 'Asma Jahangir', 'asma.j@digitalstore.com', '0313-5556666', 'IT Support', 60000.00, '2023-11-05', 'Swat, Mingora'),
(15, 'Waqar Younis', 'waqar.y@digitalstore.com', '0314-6667777', 'Security Officer', 38000.00, '2022-05-14', 'Taxila, Heavy Complex');

-- 8. Orders (15 Records)
INSERT INTO Orders VALUES
(1, 1, 1, 1200.00, 'DELIVERED', '2025-01-10'), (2, 2, NULL, 450.00, 'DELIVERED', '2025-01-12'), (3, 3, 2, 800.00, 'DELIVERED', '2025-01-15'),
(4, 4, NULL, 150.00, 'DELIVERED', '2025-01-20'), (5, 5, 3, 600.00, 'DELIVERED', '2025-01-22'), (6, 6, NULL, 900.00, 'DELIVERED', '2025-01-25'),
(7, 7, NULL, 110.00, 'DELIVERED', '2025-02-02'), (8, 8, 1, 350.00, 'DELIVERED', '2025-02-05'), (9, 9, NULL, 1250.00, 'DELIVERED', '2025-02-10'),
(10, 10, 2, 70.00, 'DELIVERED', '2025-02-14'), (11, 11, NULL, 1600.00, 'DELIVERED', '2025-02-18'), (12, 12, NULL, 220.00, 'DELIVERED', '2025-02-22'),
(13, 13, 3, 90.00, 'DELIVERED', '2025-02-25'), (14, 14, NULL, 410.00, 'DELIVERED', '2025-03-01'), (15, 15, 1, 530.00, 'PENDING', '2026-05-29');

-- 9. Order_Items (15 Records)
INSERT INTO Order_Items VALUES
(1, 1, 1, 1, 999.99), (2, 2, 3, 1, 699.99), (3, 3, 4, 2, 299.99), (4, 4, 5, 1, 199.99), (5, 5, 6, 1, 1199.99),
(6, 6, 7, 1, 499.99), (7, 7, 8, 1, 89.99), (8, 8, 9, 2, 109.99), (9, 9, 10, 1, 799.99), (10, 10, 11, 2, 34.99),
(11, 11, 2, 1, 1499.99), (12, 12, 12, 1, 249.99), (13, 13, 13, 1, 79.99), (14, 14, 14, 2, 149.99), (15, 15, 15, 1, 899.99);

-- 10. Reviews (15 Records)
INSERT INTO Reviews VALUES
(1, 1, 1, 5, 'Excellent laptop, very fast delivery in Karachi.'), (2, 2, 2, 4, 'Great gaming build, handles everything well.'),
(3, 3, 3, 5, 'Phablet screen resolution is brilliant.'), (4, 4, 4, 3, 'Decent sound quality but ANC could be stronger.'),
(5, 5, 5, 4, 'Tracking steps precisely, good interface.'), (6, 6, 6, 5, 'Amazing 4K camera quality, crisp stabilization.'),
(7, 7, 7, 4, 'Powerful gaming unit, compact build.'), (8, 8, 8, 2, 'Disconnects from smart network interface too often.'),
(9, 9, 9, 5, 'Blazing fast load times on this NVMe drive.'), (10, 10, 10, 5, 'Runs all games at extreme ultra graphics configuration.'),
(11, 11, 11, 4, 'Good enterprise level routing hardware.'), (12, 12, 12, 4, 'Crisp clean mono documents, efficient output.'),
(13, 13, 13, 3, 'Battery drains somewhat quickly but audio is clear.'), (14, 14, 14, 5, 'Genuine activated activation key code.'),
(15, 15, 15, 5, 'Pure true native resolution projection system.');

-- 11. Inventory (15 Records)
INSERT INTO Inventory (product_id, supplier_id, quantity, reorder_level, last_updated) VALUES
(1, 1, 50, 15, GETDATE()), (2, 2, 25, 15, GETDATE()), (3, 3, 80, 15, GETDATE()), (4, 4, 110, 15, GETDATE()), (5, 5, 130, 15, GETDATE()),
(6, 6, 28, 15, GETDATE()), (7, 7, 75, 15, GETDATE()), (8, 8, 140, 15, GETDATE()), (9, 9, 190, 15, GETDATE()), (10, 10, 22, 15, GETDATE()),
(11, 11, 120, 15, GETDATE()), (12, 12, 15, 15, GETDATE()), (13, 13, 45, 15, GETDATE()), (14, 14, 200, 15, GETDATE()), (15, 15, 12, 15, GETDATE());

-- 12. Payments (15 Records)
INSERT INTO Payments VALUES
(1, 1, 1200.00, 'Credit Card', '2025-01-10'), (2, 2, 450.00, 'JazzCash', '2025-01-12'), (3, 3, 800.00, 'EasyPaisa', '2025-01-15'),
(4, 4, 150.00, 'Credit Card', '2025-01-20'), (5, 5, 600.00, 'JazzCash', '2025-01-22'), (6, 6, 900.00, 'Bank Transfer', '2025-01-25'),
(7, 7, 110.00, 'Credit Card', '2025-02-02'), (8, 8, 350.00, 'EasyPaisa', '2025-02-05'), (9, 9, 1250.00, 'JazzCash', '2025-02-10'),
(10, 10, 70.00, 'Credit Card', '2025-02-14'), (11, 11, 1600.00, 'Bank Transfer', '2025-02-18'), (12, 12, 220.00, 'JazzCash', '2025-02-22'),
(13, 13, 90.00, 'EasyPaisa', '2025-02-25'), (14, 14, 410.00, 'Credit Card', '2025-03-01'), (15, 15, 530.00, 'JazzCash', '2025-03-05');
GO

-- ============================================================
-- CRITERIA: JOINS DEMONSTRATION 
-- ============================================================

-- 1. INNER JOIN
SELECT o.order_id, c.full_name, o.total, o.status
FROM Orders o
INNER JOIN Customers c ON o.customer_id = c.customer_id;

-- 2. LEFT OUTER JOIN
SELECT c.full_name, o.order_id
FROM Customers c
LEFT OUTER JOIN Orders o ON c.customer_id = o.customer_id;

-- 3. RIGHT OUTER JOIN
SELECT p.product_name, oi.item_id
FROM Order_Items oi
RIGHT OUTER JOIN Products p ON oi.product_id = p.product_id;

-- 4. FULL OUTER JOIN
SELECT c.full_name, s.supplier_name
FROM Customers c
FULL OUTER JOIN Suppliers s ON c.postal_code = s.postal_code;
GO

-- ============================================================
-- CRITERIA: AGGREGATE FUNCTIONS 
-- ============================================================

-- 1. Comprehensive Aggregate Metrics Layout
SELECT cat.category_name, 
       COUNT(DISTINCT o.order_id)       AS total_orders, 
       SUM(oi.quantity * oi.unit_price) AS total_revenue, 
       AVG(oi.unit_price)               AS avg_unit_price, 
       MAX(oi.unit_price)               AS max_price, 
       MIN(oi.unit_price)               AS min_price 
FROM Order_Items oi 
JOIN Products    p   ON oi.product_id = p.product_id 
JOIN Categories cat ON p.category_id = cat.category_id 
JOIN Orders     o   ON oi.order_id   = o.order_id 
GROUP BY cat.category_name 
HAVING SUM(oi.quantity * oi.unit_price) > 500 
ORDER BY total_revenue DESC; 

-- 2. Nested Subquery validation
SELECT product_name, price 
FROM Products 
WHERE price > (SELECT AVG(price) FROM Products WHERE is_active = 1);

-- 3. Set Operations (UNION)
SELECT full_name AS contact_name, 'Customer' AS contact_type FROM Customers
UNION
SELECT supplier_name AS contact_name, 'Supplier' AS contact_type FROM Suppliers;
GO

-- ============================================================
-- SUBQUERIES, CTES & WINDOW FUNCTIONS
-- ============================================================

-- 1. Products priced above the overall average (Scalar Subquery)
SELECT product_name, price 
FROM   Products 
WHERE  price > (SELECT AVG(price) FROM Products) 
ORDER  BY price DESC 
OFFSET 0 ROWS FETCH FIRST 10 ROWS ONLY; 

-- 2. Running total of monthly sales using CTE and Window Functions (YEAR & MONTH)
WITH monthly_sales AS ( 
    SELECT YEAR(order_date)  AS yr, 
           MONTH(order_date) AS mo, 
           SUM(total)        AS revenue 
    FROM   Orders 
    WHERE  status = 'DELIVERED' 
    GROUP  BY YEAR(order_date), MONTH(order_date) 
) 
SELECT yr, mo, revenue, 
       SUM(revenue) OVER (ORDER BY yr, mo) AS running_total, 
       LAG(revenue) OVER (ORDER BY yr, mo) AS prev_month 
FROM monthly_sales 
ORDER BY yr, mo; 

-- 3. Product ranking by revenue using RANK() window function
SELECT p.product_name, 
       SUM(oi.quantity * oi.unit_price) AS total_revenue, 
       RANK() OVER (ORDER BY SUM(oi.quantity * oi.unit_price) DESC) AS rnk 
FROM Order_Items oi 
JOIN Products p ON oi.product_id = p.product_id 
GROUP BY p.product_name 
ORDER BY total_revenue DESC
OFFSET 0 ROWS FETCH FIRST 10 ROWS ONLY; 
GO

-- ============================================================
-- STORED PROCEDURES & TRANSACTIONS (ACID COMPLIANT)
-- ============================================================

-- 1. Simple Data Retrieval Stored Procedure
CREATE PROCEDURE GetActiveProducts
AS
BEGIN
    SELECT product_id, product_name, price, stock
    FROM Products
    WHERE is_active = 1;
END;
GO

-- 2. Parametric Stored Procedure for CRUD Operations (Insert Order Row)
CREATE PROCEDURE InsertOrderEntry
    @p_order_id    INT,
    @p_customer_id INT,
    @p_total       DECIMAL(10,2),
    @p_status      VARCHAR(20)
AS
BEGIN
    INSERT INTO Orders (order_id, customer_id, total, status, order_date)
    VALUES (@p_order_id, @p_customer_id, @p_total, @p_status, GETDATE());
END;
GO

-- 3. Parametric Stored Procedure for CRUD Operations (Update Inventory Log)
CREATE PROCEDURE UpdateInventoryQuantity
    @p_product_id INT,
    @p_quantity   INT
AS
BEGIN
    UPDATE Inventory
    SET quantity = @p_quantity,
        last_updated = GETDATE()
    WHERE product_id = @p_product_id;
END;
GO

-- 4. Parametric Stored Procedure for CRUD Operations (Delete Customer Profile)
CREATE PROCEDURE DeleteCustomerById
    @p_customer_id INT
AS
BEGIN
    DELETE FROM Customers 
    WHERE customer_id = @p_customer_id;
END;
GO

-- 5. Complex Transactional Stored Procedure: SafePlaceOrderWithPayment
-- Demonstrates full ACID properties (Atomicity, Consistency, Isolation, Durability)
CREATE PROCEDURE SafePlaceOrderWithPayment
    @p_customer_id   INT,
    @p_product_id    INT,
    @p_quantity      INT,
    @p_simulate_fail SMALLINT -- 1 = Force Rollback (Demo failure), 0 = Complete Commit
AS
BEGIN
    -- Local Variable Declarations
    DECLARE @v_current_stock INT;
    DECLARE @v_price         DECIMAL(10,2);
    DECLARE @v_next_order_id INT;
    DECLARE @v_next_item_id  INT;

    -- Error handling block for transaction management
    BEGIN TRY
        -- Start Transaction block ensuring All-or-Nothing execution (Atomicity)
        BEGIN TRANSACTION;

        -- Extract current pricing and stock parameters
        SELECT @v_current_stock = stock, @v_price = price 
        FROM Products 
        WHERE product_id = @p_product_id;

        -- Consistency Check: Prevent negative stock states
        IF @v_current_stock < @p_quantity
        BEGIN
            RAISERROR('Insufficient stock available to complete the request.', 16, 1);
        END

        -- Dynamic identification of the next relational keys
        SELECT @v_next_order_id = COALESCE(MAX(order_id), 0) + 1 FROM Orders;
        SELECT @v_next_item_id  = COALESCE(MAX(item_id), 0) + 1 FROM Order_Items;

        -- Step A: Insert master row into Parent table
        INSERT INTO Orders (order_id, customer_id, total, status, order_date)
        VALUES (@v_next_order_id, @p_customer_id, (@v_price * @p_quantity), 'PENDING', GETDATE());

        -- Step B: Insert row details into Child table
        INSERT INTO Order_Items (item_id, order_id, product_id, quantity, unit_price)
        VALUES (@v_next_item_id, @v_next_order_id, @p_product_id, @p_quantity, @v_price);

        -- Step C: Update target item records to reflect balance shifts
        UPDATE Products 
        SET stock = stock - @p_quantity 
        WHERE product_id = @p_product_id;

        -- Step D: Evaluate simulation state parameters
        IF @p_simulate_fail = 1
        BEGIN
            -- Rollback safely reverses all modifications back to original baseline
            RAISERROR('ACID Test: Simulating internal error rollback routine.', 16, 1);
        END
        ELSE
        BEGIN
            -- Commit permanently saves transaction state changes onto hard disk (Durability)
            COMMIT TRANSACTION;
            PRINT 'Transaction finalized successfully.';
        END

    END TRY
    BEGIN CATCH
        -- Check if an uncommitted transaction chain exists, then roll back
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
            PRINT 'Transaction aborted safely. State rolled back, structural integrity intact.';
        END
        
        -- Forward transaction error specifics back to user environment
        DECLARE @ErrorText NVARCHAR(4000) = ERROR_MESSAGE();
        RAISERROR(@ErrorText, 16, 1);
    END CATCH
END;
GO

-- ============================================================
-- CRITERIA: VIEWS
-- (Simple, Complex, and Parametric Views)
-- ============================================================

-- VIEW 1: Simple View (Product Catalog with Category Names)
-- Concept: Basic table abstraction using an INNER JOIN [cite: 784, 924]
CREATE VIEW vw_ProductCatalog AS
SELECT p.product_id, p.product_name, cat.category_name, p.price, p.stock
FROM Products p
JOIN Categories cat ON p.category_id = cat.category_id;
GO

-- VIEW 2: Complex Summary View (Customer Orders with Payment Details)
-- Concept: Combining three tables using LEFT JOIN to retain all customer profiles [cite: 812, 816]
CREATE VIEW vw_CustomerOrders AS
SELECT c.customer_id, c.full_name, o.order_id, o.order_date, p.payment_id, p.amount AS payment_amount
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
LEFT JOIN Payments p ON o.order_id = p.order_id;
GO

-- VIEW 3: Aggregate View (Monthly Revenue Tracking)
-- Concept: Utilizing scalar date functions and the SUM() aggregate with GROUP BY [cite: 965, 969]
CREATE VIEW vw_MonthlySales AS
SELECT YEAR(order_date) AS sale_year, 
       MONTH(order_date) AS sale_month, 
       SUM(total) AS monthly_revenue
FROM Orders
WHERE status = 'DELIVERED'
GROUP BY YEAR(order_date), MONTH(order_date);
GO

-- VIEW 4: Conditional Alert View (Low Inventory Alert System)
-- Concept: Data filtering using a WHERE conditional comparison statement [cite: 181, 182]
CREATE VIEW vw_InventoryStatus AS
SELECT product_id, product_name, stock
FROM Products
WHERE stock < 15 AND is_active = 1;
GO

-- VIEW 5: Parametric View (Orders Filtered Dynamically by Customer City)
-- Concept: Inline Table-Valued Function acting as a parameterized relational view 
CREATE FUNCTION fn_GetOrdersByCustomerCity (@TargetCity VARCHAR(50))
RETURNS TABLE
AS
RETURN (
    SELECT o.order_id, c.full_name, o.total, o.status, o.order_date
    FROM Orders o
    JOIN Customers c ON o.customer_id = c.customer_id
    JOIN Locations l ON c.postal_code = l.postal_code
    WHERE l.city = @TargetCity
);
GO

-- Calling Simple and Complex Views:
SELECT * FROM vw_ProductCatalog;
SELECT * FROM vw_CustomerOrders;
SELECT * FROM vw_MonthlySales;
SELECT * FROM vw_InventoryStatus;

-- Calling the Parametric View:
SELECT * FROM fn_GetOrdersByCustomerCity('Karachi');
SELECT * FROM fn_GetOrdersByCustomerCity('Lahore');

-- ============================================================
-- CRITERIA: TRIGGERS Lifecycle Processing
-- ============================================================

-- 1. After INSERT Trigger on Orders Table
CREATE TRIGGER trg_AfterInsertOrders
ON Orders
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    -- Automatically records audit metrics on record creation
    INSERT INTO Audit_Log (table_name, action, record_id, done_at, details)
    SELECT 'Orders', 'INSERT', order_id, GETDATE(), 'New checkout layout logged.'
    FROM inserted;
END;
GO

-- 2. After UPDATE Trigger on Products Table
CREATE TRIGGER trg_AfterUpdateProducts
ON Products
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    -- Conditionally tracks variations between the baseline data and the incoming update data
    IF UPDATE(stock)
    BEGIN
        INSERT INTO Audit_Log (table_name, action, record_id, done_at, details)
        SELECT 
            'Products', 
            'UPDATE', 
            i.product_id, 
            GETDATE(),
            'Old stock: ' + CAST(d.stock AS VARCHAR(20)) + ', New stock: ' + CAST(i.stock AS VARCHAR(20))
        FROM inserted i
        JOIN deleted d ON i.product_id = d.product_id
        WHERE d.stock <> i.stock;
    END
END;
GO

-- 3. Before DELETE Trigger on Customers Table 
CREATE TRIGGER trg_BeforeDeleteCustomers
ON Customers
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;
    -- Restricts deletion by matching existing records against constraint parameters
    IF EXISTS (
        SELECT 1 
        FROM Orders o
        JOIN deleted d ON o.customer_id = d.customer_id
        WHERE o.status = 'PENDING'
    )
    BEGIN
        RAISERROR('Aborted: Target client profile cannot be deleted due to active pending checkouts.', 16, 1);
    END
    ELSE
    BEGIN
        -- Safe execution of transaction when boundaries are clean
        DELETE FROM Customers 
        WHERE customer_id IN (SELECT customer_id FROM deleted);
    END
END;
GO

-- 4. After INSERT Trigger on Payments Table
CREATE TRIGGER trg_AfterInsertPayments
ON Payments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    -- Cascades status modification directly to parent relation metrics on receipt
    UPDATE Orders
    SET status = 'PAID'
    FROM Orders o
    JOIN inserted i ON o.order_id = i.order_id;
END;
GO

-- =====================================================
-- END OF SCRIPT
-- =====================================================