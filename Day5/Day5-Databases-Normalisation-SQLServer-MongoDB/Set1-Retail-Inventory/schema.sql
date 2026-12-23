-- Day5 | Shakthi | Adapted practice assignment
-- Day 5 - Set 1: Retail Inventory Database Schema (SQL Server 2025)

CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

CREATE TABLE Categories (
    category_id   INT IDENTITY(1,1) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Suppliers (
    supplier_id    INT IDENTITY(1,1) PRIMARY KEY,
    supplier_name  VARCHAR(150) NOT NULL,
    supplier_phone VARCHAR(20)  NOT NULL UNIQUE
);

CREATE TABLE Warehouses (
    warehouse_id   INT IDENTITY(1,1) PRIMARY KEY,
    warehouse_code VARCHAR(20)  NOT NULL UNIQUE,
    city           VARCHAR(100) NOT NULL
);

CREATE TABLE Products (
    sku             VARCHAR(30)  PRIMARY KEY,
    product_name    VARCHAR(150) NOT NULL,
    category_id     INT          NOT NULL,
    supplier_id     INT          NOT NULL,
    is_discontinued BIT          NOT NULL CONSTRAINT DF_Products_Discontinued DEFAULT (0),
    CONSTRAINT FK_Products_Category FOREIGN KEY (category_id)
        REFERENCES Categories(category_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Products_Supplier FOREIGN KEY (supplier_id)
        REFERENCES Suppliers(supplier_id) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Inventory (
    inventory_id  INT IDENTITY(1,1) PRIMARY KEY,
    sku           VARCHAR(30) NOT NULL,
    warehouse_id  INT         NOT NULL,
    quantity      INT         NOT NULL CONSTRAINT DF_Inventory_Qty DEFAULT (0),
    reorder_level INT         NOT NULL CONSTRAINT DF_Inventory_Reorder DEFAULT (10),
    last_updated  DATETIME2   NOT NULL CONSTRAINT DF_Inventory_Updated DEFAULT (SYSDATETIME()),
    CONSTRAINT UQ_Inventory_Sku_Warehouse UNIQUE (sku, warehouse_id),
    CONSTRAINT CHK_Inventory_Quantity CHECK (quantity >= 0),
    CONSTRAINT CHK_Inventory_Reorder  CHECK (reorder_level >= 0),
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (sku)
        REFERENCES Products(sku) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Inventory_Warehouse FOREIGN KEY (warehouse_id)
        REFERENCES Warehouses(warehouse_id) ON UPDATE CASCADE ON DELETE NO ACTION
);
GO
