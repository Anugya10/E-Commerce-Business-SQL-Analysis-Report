# 🛒 E-Commerce Sales Analysis in SQL (MySQL)

> **10 business questions answered with SQL on a year of orders from an Indian electronics store. The headline: sales are strong, but new-customer growth fell from 18 a month to 1.**

**Tools:** MySQL 8 · **Skills:** joins, CTEs, window functions (`LAG`, `DENSE_RANK`), date bucketing, data quality checks

---

## 📌 Key results at a glance

| Metric | Result |
|---|---|
| Revenue (Mar 2023 – Feb 2024) | **₹1.98 Cr** from **200 orders** (average order **₹98,915**) |
| Biggest markets | **Delhi, Chennai, Jaipur** hold **42%** of customers |
| Repeat buyers | **69%** of buyers ordered more than once |
| Never ordered | **16 of 100** registered customers have no orders |
| Top product | **Laptop 15" Pro** brings in **38%** of revenue |
| Best month | **Sep 2023**, ₹29.3 L |
| ⚠️ Biggest risk | New customers fell from **18 in Apr 2023** to **1–4 a month** from Oct 2023 |

---

## 🎯 Business problem

An online electronics retailer wants to know:
1. **Who** its customers are and where they are.
2. **How often** they come back.
3. **Which products and categories** drive revenue and reach.
4. **When** sales peak, and whether growth is steady.

The goal is to turn raw order data into decisions on marketing spend, stock planning and retention.

---

## 🗂 Dataset

Four related tables, 12 months of orders (6 Mar 2023 – 24 Feb 2024).

| Table | Rows | Key columns | Grain |
|---|---|---|---|
| `Customers` | 100 | `customer_id`, `name`, `location` | one row per customer (10 cities) |
| `Products` | 8 | `product_id`, `name`, `category`, `price` | one row per product (3 categories) |
| `Orders` | 200 | `order_id`, `customer_id`, `order_date`, `total_amount` | one row per order |
| `OrderDetails` | 519 | `order_id`, `product_id`, `quantity`, `price_per_unit` | one row per line in an order |

```
Customers 1 ──< Orders 1 ──< OrderDetails >── 1 Products
```

### Data quality checks (before any analysis)

| Check | Result |
|---|---|
| Orders without lines, lines without orders | 0 and 0 |
| `total_amount` = sum of its lines | ✅ all 200 orders match |
| `price_per_unit` = product list price | ✅ all 519 lines match |
| Orders pointing to a missing customer | 0 |
| Same product on two lines of one order | 60 orders, so product counts use distinct orders, not lines |
| Partial months | Mar 2023 starts on the 6th, Feb 2024 ends on the 24th, so Feb's −75% is partly a short month |

---

## 📈 Business questions and findings

| # | Question | SQL pattern | Finding |
|---|---|---|---|
| 1 | Top 3 cities by customers | `GROUP BY` + `ORDER BY` + `LIMIT` | Delhi 16, Chennai 15, Jaipur 11 (42% of customers) |
| 2 | Customers by number of orders | CTE → aggregate of an aggregate | 26 ordered once, 26 twice, 18 three times; 32 (38%) ordered 3+ times |
| 3 | Products averaging exactly 2 units per order | `HAVING AVG()` filter | Smartphone (₹16.2 L) and Wireless Earbuds (₹3.9 L) |
| 4 | Unique customers per category | 3-table join + `COUNT(DISTINCT)` | Electronics 79, Wearable Tech 61, Photography 45 (of 84 buyers) |
| 5 | Month-on-month % change in sales | CTE + `LAG()` | Very uneven: +147% in Jul, +141% in Dec, −49% in Oct |
| 6 | Month-on-month change in average order value | CTE + `LAG()` | Biggest jump in Dec 2023: +₹36,179 to ₹1.32 L |
| 7 | Fastest-selling products | `COUNT(DISTINCT order_id)` + `LIMIT 5` | Digital SLR Camera is in the most orders (63), then Headphones (61) |
| 8 | Products bought by < 40% of customers | two CTEs + `LEFT JOIN` + `CROSS JOIN` | Smartphone (36%) and Wireless Earbuds (38%) |
| 9 | New customers per month | `MIN(order_date)` first purchase + `LAG()` | 59 of 84 buyers were won in the first 5 months; only 11 since Oct |
| 10 | Top 3 sales months | date bucketing + `ORDER BY` + `LIMIT` | Sep ₹29.3 L, Dec ₹27.7 L, Jul ₹25.7 L |

All queries are in [`Business_Questions.sql`](Business_Questions.sql).

### Example: new customers per month (Q9)

```sql
WITH FirstPurchase AS (
    SELECT customer_id, MIN(order_date) AS first_purchase
    FROM Orders
    GROUP BY customer_id
)
SELECT DATE_FORMAT(first_purchase, '%Y-%m') AS FirstPurchaseMonth,
       COUNT(*)                             AS TotalNewCustomers
FROM FirstPurchase
GROUP BY FirstPurchaseMonth
ORDER BY FirstPurchaseMonth;
```
*Why:* a customer is "new" only in the month of their **first** order, so I find that date per customer first, then count by month.

---

## 💡 Recommendations

1. **Fix customer acquisition first.** New customers dropped from 18 in April to 1–4 a month after September. Revenue holds up only because existing customers keep buying, and that won't last. Find out what changed (ad spend, channel, pricing) after the summer.
2. **Activate the 16 sign-ups who never ordered.** A first-order offer is cheaper than winning a new visitor.
3. **Protect the laptop line.** One product brings in 38% of revenue, so keep it in stock and watch its price closely.
4. **Plan stock and staff for Jul, Sep and Dec.** These three months bring in 42% of the year's sales.
5. **Look at why Smartphones and Earbuds reach fewer customers.** Earbuds are the lowest-revenue product (₹3.9 L), so they may suit bundling with phones better than solo promotion.

---

## ▶️ How to run

1. Create a database in MySQL 8: `CREATE DATABASE ecommerce;`
2. Import the four sheets as tables (MySQL Workbench → *Table Data Import Wizard*), named `Customers`, `Products`, `Orders`, `OrderDetails`.
3. Run `Business_Questions.sql`.

---

## 📁 Repository

```
├── data/
│   └── e-commerce-company.xlsx   (4 sheets: customers, products, orders, orderdetails)
├── Business_Questions.sql
└── README.md
```
