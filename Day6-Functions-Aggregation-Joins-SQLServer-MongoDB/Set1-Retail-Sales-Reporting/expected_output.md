# Expected Results & NULL Behaviour – Set 1 (Retail Sales Reporting)

## 1. Expected Result Sets (SQL Server `reports.sql`)

### Q1: Top-5 Products by Revenue
| product_id | product_name | total_revenue |
|---|---|---|
| 102 | Mechanical Keyb | 10300.00 |
| 101 | USB-C Hub | 2900.00 |
| 106 | Wireless Mouse | 2550.00 |
| 103 | Desk Lamp | 2400.00 |
| 105 | Notebook Pack | 1000.00 |

### Q2: Month-Wise Sales
| sales_month | total_orders | monthly_sales |
|---|---|---|
| 2026-08 | 2 | 6600.00 |
| 2026-09 | 4 | 12950.00 |

### Q3: Customers With More Than 3 Orders (`HAVING`)
| customer_id | customer_name | order_count |
|---|---|---|
| 1 | ARJUN NAIR | 4 |

### Q4: Average Basket Value per City
| city | avg_basket_value |
|---|---|
| Bengaluru | 7000.00 |
| Chennai | 2887.50 |
| Hyderabad | 1000.00 |

### Q5: Orders Without Payment (`LEFT JOIN` + String/Date Functions)
| order_id | customer_label | formatted_order_date | days_pending |
|---|---|---|---|
| 1006 | VIKRAM SINGH (Hyderabad) | 25-Sep-2026 | 6 |

### Q6: Customers With No Orders
| customer_id | full_name | city |
|---|---|---|
| 4 | Ananya Rao | Chennai |

### Q7: Product-Category Revenue Share
| category | category_revenue | revenue_share_pct |
|---|---|---|
| Electronics | 15750.00 | 80.56 |
| Home | 2800.00 | 14.32 |
| Stationery | 1000.00 | 5.12 |

### Q8: Day With the Highest Sales
| order_date | daily_sales |
|---|---|
| 2026-09-18 | 9550.00 |

---

## 2. NULL Behaviour in `COUNT(*)`, `COUNT(column)`, and `AVG`
In `order_items` (7 rows total, 3 rows have non-NULL `discount`: `100.00`, `200.00`, `150.00`; 4 rows are `NULL`):
- `COUNT(*)` counts **all rows** including `NULL`s → **`7`**.
- `COUNT(discount)` counts only **non-NULL** values → **`3`**.
- `AVG(discount)` ignores `NULL`s and divides by `3`: `(100 + 200 + 150) / 3` = **`150.00`**, whereas `AVG(ISNULL(discount, 0))` divides by all `7` rows = **`64.29`**.

---

## 3. Expected MongoDB Pipeline Outputs (`reports.js`)
- **Pipeline 1 (Month-wise PAID sales):** `2026-08` → `6600`, `2026-09` → `11950` (excludes unpaid `1006`).
- **Pipeline 2 (Top products):** `Mechanical Keyb` (`10300`), `USB-C Hub` (`2900`), `Wireless Mouse` (`2550`), `Desk Lamp` (`2400`), `Notebook Pack` (`1000`).
- **Pipeline 3 (Avg basket per city, PAID):** `Bengaluru` → `7000`, `Chennai` → `2887.5`.
