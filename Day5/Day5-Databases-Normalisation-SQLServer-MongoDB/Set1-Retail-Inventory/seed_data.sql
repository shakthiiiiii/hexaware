-- Day5 | Shakthi | Adapted practice assignment
-- Day 5 - Set 1: Seed Data, Failing Inserts, UPDATE & DELETE (SQL Server 2025)

USE RetailInventoryDB;
GO

-- 1. Insert 10 rows per table
INSERT INTO Categories (category_name) VALUES
('Electronics'), ('Grocery'), ('Beverages'), ('Snacks'), ('Dairy'),
('Bakery'), ('Personal Care'), ('Household'), ('Stationery'), ('Pet Care');

INSERT INTO Suppliers (supplier_name, supplier_phone) VALUES
('Apex Distributors',   '9876543210'),
('FreshFarm Co',        '9876543211'),
('Metro Beverages',     '9876543212'),
('CrispFoods Ltd',      '9876543213'),
('DairyPure Farms',     '9876543214'),
('GoldenCrust Bakery',  '9876543215'),
('CareWell Supplies',   '9876543216'),
('HomeNeeds Corp',      '9876543217'),
('PaperCraft India',    '9876543218'),
('HappyPaws Wholesale', '9876543219');

INSERT INTO Warehouses (warehouse_code, city) VALUES
('WH-MAA-01', 'Chennai'),   ('WH-BLR-01', 'Bengaluru'),
('WH-HYD-01', 'Hyderabad'), ('WH-BOM-01', 'Mumbai'),
('WH-DEL-01', 'Delhi'),     ('WH-PNQ-01', 'Pune'),
('WH-CCU-01', 'Kolkata'),   ('WH-COK-01', 'Kochi'),
('WH-AMD-01', 'Ahmedabad'), ('WH-JAI-01', 'Jaipur');

INSERT INTO Products (sku, product_name, category_id, supplier_id, is_discontinued) VALUES
('SKU-101', 'USB-C Fast Charger',   1, 1, 0),
('SKU-102', 'Organic Basmati Rice', 2, 2, 0),
('SKU-103', 'Sparkling Water 1L',   3, 3, 0),
('SKU-104', 'Salted Almonds 200g',  4, 4, 0),
('SKU-105', 'A2 Cow Milk 1L',       5, 5, 0),
('SKU-106', 'Whole Wheat Bread',    6, 6, 0),
('SKU-107', 'Herbal Hand Wash',     7, 7, 0),
('SKU-108', 'Floor Cleaner 1L',     8, 8, 0),
('SKU-109', 'A4 Notebook 200pg',    9, 9, 0),
('SKU-110', 'Dog Biscuits 500g',   10,10, 1);  -- discontinued SKU

INSERT INTO Inventory (sku, warehouse_id, quantity, reorder_level) VALUES
('SKU-101', 1, 120, 20), ('SKU-102', 2, 250, 40),
('SKU-103', 3, 300, 50), ('SKU-104', 4, 180, 25),
('SKU-105', 5,  90, 30), ('SKU-106', 6,  60, 15),
('SKU-107', 7, 140, 20), ('SKU-108', 8, 110, 20),
('SKU-109', 9, 400, 50), ('SKU-110', 10,  5, 10);
GO

-- 2. Four deliberately failing inserts (wrapped in TRY/CATCH to demonstrate each error)
BEGIN TRY
    -- (a) Duplicate primary key
    INSERT INTO Products (sku, product_name, category_id, supplier_id)
    VALUES ('SKU-101', 'Duplicate Charger', 1, 1);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 1 (Duplicate Key): ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    -- (b) Missing parent foreign key
    INSERT INTO Inventory (sku, warehouse_id, quantity, reorder_level)
    VALUES ('SKU-999', 1, 10, 5);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 2 (Missing Parent FK): ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    -- (c) Negative quantity violating CHECK constraint
    INSERT INTO Inventory (sku, warehouse_id, quantity, reorder_level)
    VALUES ('SKU-101', 2, -5, 10);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 3 (Negative Quantity CHECK): ' + ERROR_MESSAGE();
END CATCH;

BEGIN TRY
    -- (d) NULL in mandatory NOT NULL column
    INSERT INTO Products (sku, product_name, category_id, supplier_id)
    VALUES ('SKU-111', NULL, 1, 1);
END TRY
BEGIN CATCH
    PRINT 'Expected Failure 4 (NULL in NOT NULL column): ' + ERROR_MESSAGE();
END CATCH;
GO

-- 3. UPDATE and DELETE with WHERE (showing SELECT before and after)
SELECT supplier_id, supplier_name, supplier_phone
FROM Suppliers
WHERE supplier_id = 1;

UPDATE Suppliers
SET supplier_phone = '9900112233'
WHERE supplier_id = 1;

SELECT supplier_id, supplier_name, supplier_phone
FROM Suppliers
WHERE supplier_id = 1;

-- Before deleting discontinued SKUs
SELECT sku, product_name, is_discontinued
FROM Products;

DELETE FROM Products
WHERE is_discontinued = 1;

-- After deleting discontinued SKUs (ON DELETE CASCADE removes child Inventory row)
SELECT sku, product_name, is_discontinued
FROM Products;
GO
