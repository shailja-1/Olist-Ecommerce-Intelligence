# Olist E-Commerce Revenue & Customer Intelligence

## Project Overview

An end-to-end data analytics project using the Brazilian Olist E-Commerce Dataset to analyze sales performance, customer behavior, product categories, regional revenue, and delivery efficiency.

The objective is to transform raw e-commerce data into meaningful business insights using SQL and interactive dashboards.

## Tools & Technologies

- **PostgreSQL 18:** Data cleaning, validation, joins, CTEs, window functions, aggregations, and SQL views.
- **pgAdmin 4:** Database management and SQL execution.
- **Looker Studio:** Interactive dashboard development and visualization.
- **CSV:** Data export and integration.

## Dataset

**Source:** Brazilian E-Commerce Public Dataset by Olist

The dataset contains approximately 100,000 orders across nine related tables, including customers, orders, order items, payments, reviews, products, sellers, geolocation, and product category translations.

## Data Analysis Process

1. Imported nine CSV datasets into PostgreSQL.
2. Performed data quality checks for missing values, duplicates, and referential integrity.
3. Analyzed revenue trends, customer behavior, product categories, and seller performance.
4. Created SQL views for reusable business metrics.
5. Exported analytical datasets to CSV.
6. Developed three interactive dashboards using Looker Studio.

## Dashboard Pages

### 1. Sales & Revenue Overview

- Total product revenue
- Total delivered orders
- Average order value
- Monthly sales trends

### 2. Customer & Product Intelligence

- One-time vs. repeat customers
- Top 10 product categories by revenue
- Revenue by Brazilian state

### 3. Delivery Performance

- Average delivery time
- Total late deliveries
- Monthly delivered order trends

## Key Business Findings

- **Product Revenue:** Approximately R$13.22 million.
- **Delivered Orders:** 96,478.
- **Late Deliveries:** 6,534.
- **Average Delivery Time:** 14.32 days, based on the dashboard's monthly-average metric.
- **Customer Retention:** One-time customers represent the majority of the customer base.

## Business Recommendations

1. Develop customer retention campaigns to encourage repeat purchases.
2. Investigate delivery delays and improve logistics performance.
3. Focus marketing efforts on high-performing product categories.
4. Identify opportunities in high-revenue geographical regions.

## Project Limitations

- Revenue represents product sales value, not net profit.
- Original transactions are recorded in Brazilian Real (BRL).
- INR dashboard values are converted estimates and depend on the selected exchange rate.
- Historical customer spending does not represent predictive customer lifetime value.
- Delivery metrics may differ depending on the calculation method and filtering conditions.

- INR values are calculated using a fixed illustrative exchange rate of 1 BRL = 16.72 INR. This rate is used for presentation purposes and does not represent historical exchange rates.

## Dashboard Link

Looker Studio dashboard URL here - https://datastudio.google.com/reporting/5c4fbc06-f569-4823-a72f-f4e69f8e06ae.

## Project Author

Data Analyst Portfolio Project | 2026