# Olist — Analytics Engineering Project

![Python](https://img.shields.io/badge/Python-3.12-blue)
![SQL](https://img.shields.io/badge/SQL-Analytics-orange)
![DuckDB](https://img.shields.io/badge/DuckDB-Database-yellow)
![dbt](https://img.shields.io/badge/dbt-Transformation-FF694B)
![Jupyter](https://img.shields.io/badge/Jupyter-Notebook-orange)

## Project Overview

This project explores the end-to-end Analytics Engineering workflow using the Brazilian Olist e-commerce dataset.

The objective is to transform raw transactional data into a reliable, documented and business-oriented analytical data model.

This project is being developed as part of my Analytics Engineering coursework at HETIC, with additional individual exploration and documentation.

## Dataset

The project uses the Brazilian E-Commerce Public Dataset by Olist, containing approximately 100,000 orders placed between 2016 and 2018.

Nine source tables were explored, covering customers, orders, products, sellers, payments, reviews and geographical information.

## Business Questions

- Revenue by product category and month.
- Average delivery time by Brazilian state.
- Average customer review score by seller.

## TP1 — Data Exploration and Dimensional Modeling

Completed work:

- Exploration of nine raw tables.
- Identification and validation of candidate keys.
- Definition of table granularity.
- Detection of data quality issues.
- Analysis of join cardinalities and fan-out risks.
- SQL validation of business requirements.
- Design of a dimensional data model.
- Documentation and ER diagram using Mermaid.

### Key Findings

| Data quality issue | Finding | Modeling decision |
|---|---|---|
| Non-unique review identifiers | 789 repeated identifiers | Composite key |
| Items and payments fan-out | 4.54% overestimation | Preserve native granularity |
| Missing delivery dates | 8 delivered orders | Exclude from delivery time calculations |

## Dimensional Model

The proposed analytical model consists of three fact tables and four dimensions.

```mermaid
erDiagram
    DIM_PRODUCTS ||--o{ FCT_ORDER_ITEMS : product_id
    DIM_SELLERS ||--o{ FCT_ORDER_ITEMS : seller_id
    DIM_SELLERS ||--o{ FCT_REVIEWS_SELLERS : seller_id
    DIM_DATES ||--o{ FCT_ORDER_ITEMS : date_day
    DIM_DATES ||--o{ FCT_REVIEWS_SELLERS : date_day
    DIM_DATES ||--o{ FCT_ORDERS : date_day
    DIM_CUSTOMERS ||--o{ FCT_ORDERS : customer_id
```

Shared dimensions enable consistent analytical perspectives while preserving the granularity of each business process.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data exploration and automation |
| SQL | Data analysis and validation |
| DuckDB | Analytical database |
| dbt | Data transformation framework |
| Jupyter | Analysis and documentation |
| Mermaid | Dimensional modeling |
| Git / GitHub | Version control |

## Project Progress

- [x] Data source exploration
- [x] Data quality analysis
- [x] Business requirements analysis
- [x] Dimensional model design
- [ ] Implementation of staging models
- [ ] Intermediate transformations
- [ ] Analytical data marts
- [ ] Automated data quality testing
- [ ] Semantic layer and business metrics

## Documentation

[TP1 — Data Exploration and Dimensional Modeling](notebooks/TP1_Olist.ipynb)

The notebook documents the SQL queries, analytical reasoning, results and modeling decisions.

## Dataset and Academic Credits

- Dataset: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- Academic foundation: Analytics Engineering coursework at HETIC.
- Individual analysis, notebook documentation and modeling decisions: Roua Cherni.

## Author

**Roua Cherni**

Data & Artificial Intelligence Student — HETIC

[GitHub Profile](https://github.com/ROUA27)

---

Project in active development.