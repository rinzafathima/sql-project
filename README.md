# sql-project
# boAt Sales Analysis (SQL)

A MySQL project that analyses boAt sales data to study order trends, products, profitability, sales channels, regions and customers.

## Objectives

- Build a relational database for sales data.
- Check and clean the data.
- Answer 10 business questions using SQL.
- Turn the results into recommendations.

## Database schema

Database name: `boAt`. `Sales_Data` is the fact table and links to four dimension tables.

| Table | Key | Contents |
|---|---|---|
| `Sales_Data` | `SalesID` | Orders, pricing, discounts, profit, payment, status, delivery and festival details |
| `Customer_Details` | `CustomerID` | Signup date, gender, age band, segment, location, preferred channel |
| `Product_Details` | `ProductID` | Brand, category, product name, MRP, cost price, launch year |
| `Sales_Channel` | `ChannelID` | Channel name, type, scope, base share |
| `Delivery_Partner_Data` | `DeliveryPartnerID` | Partner name, city, region, vehicle, rating, experience |

```mermaid
erDiagram
    Customer_Details ||--o{ Sales_Data : places
    Product_Details ||--o{ Sales_Data : "sold in"
    Sales_Channel ||--o{ Sales_Data : "sold through"
    Delivery_Partner_Data ||--o{ Sales_Data : delivers
```

## How to run

1. Install MySQL Server and MySQL Workbench.
2. Run the `CREATE DATABASE` and `CREATE TABLE` statements in `project_sql.sql`.
3. Import your data into the four dimension tables first, then into `Sales_Data` (required by the foreign keys).
4. Run the data cleaning queries, then the business questions.

Notes:

- The script does not include the data itself.
- If MySQL Workbench blocks the `UPDATE` statements (error 1175), turn off safe update mode for the session with `SET SQL_SAFE_UPDATES = 0;`.
- Table names are written in mixed case in the queries. On Linux, where MySQL table names are case-sensitive by default, make them match the `CREATE TABLE` names.

## Data cleaning

- Checked column data types.
- Checked all five tables for duplicate IDs.
- Counted missing cancellation reasons, return reasons and festival names.
- Checked for invalid quantities, prices, discounts and costs.
- Trimmed extra spaces from text columns.

## Findings and recommendations

Amounts are in Indian rupees (1 crore = 10 million). Sales means net sales. Questions 4, 5, 6, 8 and 10 cover delivered orders only.

### 1. Monthly orders

| Year | Highest month | Lowest month |
|---|---|---|
| 2023 | November (53,818) | June (31,973) |
| 2024 | October (53,142) | June (32,232) |

Orders rise towards year-end and fall in mid-year.
**Recommendation:** Run campaigns in slow months and keep enough stock for busy months.

### 2. Most ordered products

Airdopes 141 is the most ordered product, and the top two products are true wireless earbuds.
**Recommendation:** Keep wireless earbuds well supplied and improve other products.

### 3. Order status

| Status | Orders |
|---|---|
| Delivered | 913,820 |
| Returned | 45,395 |
| Cancelled | 15,785 |

About 6% of orders are returned or cancelled.
**Recommendation:** Investigate the causes, since reducing them protects revenue.

### 4. Category profitability

Earbuds earn the most profit (₹23.99 crore). Soundbars (-₹36.71 lakh) and Projectors (-₹22.62 lakh) make losses.
**Recommendation:** Review prices and discounts for Soundbars and Projectors.

### 5. Sales channels

| Channel | Sales | Profit | Margin |
|---|---|---|---|
| Croma | ₹42.37 crore | ₹11.26 crore | 26.6% |
| Amazon | ₹116.22 crore | ₹4.81 crore | 4.1% |

Croma earns the most profit, while Amazon has the highest sales.
**Recommendation:** Promote high-profit channels and negotiate better terms with Amazon and Flipkart.

### 6. Regional sales

North leads (₹112.92 crore), followed by West (₹104.11 crore) and South (₹98.17 crore). East is lowest (₹38.23 crore).
**Recommendation:** Increase advertising and partner stores in East and Central India.

### 7. Cancellation reasons

The top reasons are address issues (3,913), COD not confirmed (2,928) and customer unreachable (2,382).
**Recommendation:** Check addresses at checkout and confirm COD orders by message.

### 8. Festival and normal periods

| Period | Sales | Profit |
|---|---|---|
| Festival | ₹146.69 crore | -₹3.39 crore |
| Normal | ₹254.15 crore | ₹57.75 crore |

Festival periods make a loss overall.
**Recommendation:** Reduce festival discounts.

### 9. Payment methods

UPI leads with 434,063 orders (45%), followed by cards (217,041) and COD (148,008).
**Recommendation:** Offer UPI cashback and keep UPI checkout reliable.

### 10. Sales by age group

Ages 25-34 lead (₹148.89 crore), followed by 18-24 (₹126.64 crore). Together they make up about 69% of sales. Ages 45+ bring ₹51.04 crore.
**Recommendation:** Focus marketing on young adults and consider simple products for the 45+ group.

## Tools used

- MySQL
- SQL: joins, aggregate functions, `GROUP BY`, filtering and data cleaning
