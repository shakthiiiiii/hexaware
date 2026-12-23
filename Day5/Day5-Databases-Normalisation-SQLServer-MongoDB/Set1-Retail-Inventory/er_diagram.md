# 3NF Normalisation, Anomalies & ER Diagram – Set 1 (Retail Inventory)

## 1. Anomalies in the Original Spreadsheet
Original flat table: `(sku, product_name, category, supplier_name, supplier_phone, warehouse, quantity, reorder_level)`

- **Insert Anomaly:** Cannot add a new supplier or a new warehouse unless a product SKU is already stocked there.
- **Update Anomaly:** A supplier's phone number is repeated across every SKU they supply; updating it in one row but not others causes inconsistent data.
- **Delete Anomaly:** Deleting the last SKU in a warehouse also deletes the warehouse and supplier contact information.

## 2. 3NF Decomposition
- **Categories**(`category_id`, `category_name`)
- **Suppliers**(`supplier_id`, `supplier_name`, `supplier_phone`)
- **Warehouses**(`warehouse_id`, `warehouse_code`, `city`)
- **Products**(`sku`, `product_name`, `category_id`, `supplier_id`, `is_discontinued`)
- **Inventory**(`inventory_id`, `sku`, `warehouse_id`, `quantity`, `reorder_level`, `last_updated`)

Every non-key attribute depends only on the primary key (no partial or transitive dependencies).

## 3. ER Diagram

```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : classifies
    SUPPLIERS  ||--o{ PRODUCTS : supplies
    PRODUCTS   ||--o{ INVENTORY : stocked_in
    WAREHOUSES ||--o{ INVENTORY : holds

    CATEGORIES {
        int category_id PK
        varchar category_name UK
    }
    SUPPLIERS {
        int supplier_id PK
        varchar supplier_name
        varchar supplier_phone UK
    }
    WAREHOUSES {
        int warehouse_id PK
        varchar warehouse_code UK
        varchar city
    }
    PRODUCTS {
        varchar sku PK
        varchar product_name
        int category_id FK
        int supplier_id FK
        bit is_discontinued
    }
    INVENTORY {
        int inventory_id PK
        varchar sku FK
        int warehouse_id FK
        int quantity
        int reorder_level
        datetime2 last_updated
    }
```
