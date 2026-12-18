# Olist E-Commerce Data Analysis

## Project Overview
Olist is a Brazilian e-commerce platform that connects businesses and sellers with customers through an online marketplace. Its operations generate substantial amounts of data across sales transactions, customer purchases, product offerings, payment methods, and order fulfillment.

This project explores the Olist Brazilian E-Commerce Public Dataset to transform raw transactional data into meaningful business insights. Using SQL for exploratory data analysis, and Tableau for data visualization, the objective is to evaluate business performance, identify operational trends, and uncover opportunities to improve the overall customer experience and marketplace performance.

The analysis focuses on the following key business areas:
- Sales Performance Analysis: Analysis of monthly product revenue trends to identify sales patterns and highlight changes in revenue over time.
- Product Performance Analysis: Identification of top-performing product categories and products based on sales volume and revenue.
- Customer Behavior Analysis: Examination of purchasing patterns, including one-time and repeat customers, to understand customer activity and retention trends.
- Delivery and Logistics Analysis: Evaluation of delivery times, on-time delivery rates, and differences in delivery performance across Brazilian states.


## Database Schema
The Olist dataset consists of nine interconnected tables covering customers, orders, products, sellers, payments, reviews, and geographic information. The schema below illustrates the relationships between these tables and the structure used to perform the SQL analysis. The table including the English translation of the product category names has been left off of the schema below.  
![Olist Database Schema](images/olist_data_schema.png)


## Project Summary
An analysis of the Olist Brazilian E-Commerce dataset revealed several insights into the marketplace's sales performance, customer purchasing behavior, and delivery operations.

The analysis covered 96,478 delivered orders, generating R$13.22 million in product revenue, with an Average Order Value (AOV) of R$137.04. While 91.89% of eligible delivered orders arrived on time, delivery performance varied considerably across Brazilian states. Customer purchasing behavior also revealed a high proportion of one-time buyers, accounting for approximately 96.9% of observed customers.

The findings highlight opportunities to better understand sales trends, improve delivery operations, and strengthen customer retention.


## Key Visualizations and Findings

### 1. Monthly Revenue Trend

![Monthly Revenue Trend](images/monthly_revenue_trend.png)

The monthly revenue analysis highlights the growth of Olist's marketplace over the available dataset period. Revenue increased throughout 2017, reaching its highest monthly level in November 2017 at R$987,765.37, followed by a decline in December. Revenue remained relatively strong throughout 2018.

### 2. Average Delivery Time by State

![Average Delivery Time by State](images/delivery_by_state.png)

The geographic analysis reveals considerable differences in delivery performance across Brazilian states. Amazonas recorded the longest average delivery time among states with at least 100 delivered orders, at 25.99 days, while São Paulo recorded the shortest at 8.30 days.

These differences highlight the importance of regional logistics performance when evaluating the customer delivery experience.

### 3. One-Time vs. Repeat Customers

![One-Time vs. Repeat Customers](images/customer_analysis.png)

Customer purchasing behavior was heavily concentrated among one-time buyers. Approximately 96.9% of observed customers placed only one order during the dataset period, while just 3.1% made repeat purchases.

This finding highlights a potential opportunity to improve customer retention and encourage repeat purchasing. These figures reflect purchasing activity observed within the available dataset period, rather than confirmed lifetime customer behavior.


## Business Recommendations
Based on the findings of the analysis, the following actions could help improve Olist's marketplace performance:

Monitor Sales Trends and Seasonal Demand: The revenue peak observed in November 2017 suggests the importance of monitoring monthly sales patterns. Olist could use historical trends to support inventory planning, marketing campaigns, and resource allocation during periods of increased demand.

Improve Regional Delivery Performance: The significant differences in average delivery times across Brazilian states suggest an opportunity to review logistics operations in regions with longer delivery times. Olist could investigate carrier performance, transportation constraints, and regional fulfillment processes to identify areas for improvement.

Strengthen Customer Retention: With approximately 96.9% of observed customers making only one purchase during the dataset period, Olist could explore targeted promotions, personalized product recommendations, and post-purchase engagement strategies to encourage repeat purchases.


## Tableau Dashboard
An interactive dashboard was developed using Tableau Public to bring together the key findings of the analysis and provide an overview of Olist's e-commerce performance.

The dashboard combines four key performance indicators (KPIs) with five visualizations covering sales trends, product performance, customer purchasing behavior, and delivery operations.

**Key Performance Indicators:**
- Total Product Revenue: R$13,221,498.11
- Delivered Orders: 96,478
- Average Order Value (AOV): R$137.04
- On-Time Delivery Rate: 91.89%

**Dashboard Visualizations:**
- Monthly Revenue Trend
- Top 10 Product Categories by Revenue
- One-Time vs. Repeat Customers
- Monthly On-Time Delivery Rate vs. Overall Average
- Average Delivery Time by Brazilian State

**[View Interactive Tableau Dashboard](https://public.tableau.com/app/profile/tanzim.abir/viz/OlistE-CommercePerformanceDashboard_17965209276560/OlistE-CommercePerformanceDashboard)**


## Data Source
**[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)**


## Notes
Data quality issues and limitations were considered during validation and analysis.
