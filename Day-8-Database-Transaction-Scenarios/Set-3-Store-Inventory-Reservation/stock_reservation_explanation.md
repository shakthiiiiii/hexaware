# Set 3 – Retail Inventory Reservation Explanation

## Using a correlated subquery

The inner query calculates the average stock for the category of the current outer product. It refers to `P.Category` from the outer query, so it is correlated. The outer query returns products whose stock is lower than that category average.

## Ranking with a CTE

A Common Table Expression (CTE) is a named query result introduced with `WITH`. `ProductSales` calculates total units sold per product. `RankedProducts` then assigns a row number within each category.

## ROW_NUMBER and PARTITION BY

`ROW_NUMBER()` gives each product a unique sequence number. `PARTITION BY Category` restarts numbering for every category. Sorting by total units sold in descending order puts the best-selling product first. Filtering to row numbers 1, 2 and 3 returns the top three products per category.

## LEAD and LAG

`LAG(QuantitySold)` reads the previous available month for the same product. `LEAD(QuantitySold)` reads the next available month. The difference expression subtracts the previous month's units from the current month's units. The first month has no previous value, so the result is NULL.

## MongoDB stock update

`$inc: { stock: -quantity }` decreases stock atomically within one product document. The filter `{ stock: { $gte: quantity } }` ensures the update happens only when enough stock exists. MongoDB applies the filter and update as one atomic document operation, so two orders cannot both decrement stock below zero when they use this pattern.

A single-document atomic update is enough when the product stock value is the only document that must change at reservation time. Use a multi-document transaction when the same operation must also insert an order, insert several order lines, update a payment document, or change other documents and all changes must succeed or fail together.

For a real order workflow, a transaction can reserve inventory and create order records together. Payment failure may require a separate compensating transaction to release previously reserved stock, depending on the business workflow.
