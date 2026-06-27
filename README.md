<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0061FF,100:60EFFF&height=220&section=header&text=Sales%20Lakehouse%20Project&fontSize=42&fontColor=ffffff&animation=fadeIn&fontAlignY=38&desc=Medallion%20Architecture%20on%20Databricks&descAlignY=58&descSize=18" width="100%"/>

<img src="https://readme-typing-svg.demolab.com/?font=Fira+Code&size=20&pause=1000&color=0061FF&center=true&vCenter=true&width=600&lines=Bronze+%E2%9E%9C+Silver+%E2%9E%9C+Gold+Data+Pipeline;Incremental+Loads+%7C+SCD+Merge+%7C+Star+Schema;Built+with+Databricks+%2B+PySpark+%2B+SQL" alt="Typing SVG" />

<br/>

![Databricks](https://img.shields.io/badge/Databricks-FF3621?style=for-the-badge&logo=databricks&logoColor=white)
![PySpark](https://img.shields.io/badge/PySpark-E25A1C?style=for-the-badge&logo=apachespark&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=postgresql&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active-success?style=for-the-badge)

</div>

<br/>

## 📋 Table of Contents
- [✨ Overview](#-overview)
- [🏗️ Architecture](#️-architecture)
- [📂 Project Structure](#-project-structure)
- [🔄 Pipeline Walkthrough](#-pipeline-walkthrough)
- [⭐ Star Schema (Gold Layer)](#-star-schema-gold-layer)
- [🧠 Key Concepts](#-key-concepts)
- [🚀 How to Run](#-how-to-run)
- [📈 Sample Output](#-sample-output)
- [🔮 Future Improvements](#-future-improvements)

<br/>

## ✨ Overview

A **Medallion Architecture** data pipeline built on **Databricks**, transforming raw e-commerce sales data into a clean, query-ready **star schema**.

> 🎯 **Goal:** Take messy raw orders → clean & enrich them → model them into Facts & Dimensions for fast, reliable analytics.

| Layer | Purpose | Tech |
|:---:|:---|:---:|
| 🟫 **Bronze** | Raw, incrementally ingested data | PySpark + Watermarking |
| ⬜ **Silver** | Cleaned, deduplicated, enriched data | SQL `MERGE` (Upsert) |
| 🟨 **Gold** | Business-ready Dimensional Model | Star Schema (Facts + Dims) |

<br/>

## 🏗️ Architecture

```mermaid
flowchart LR
    A[("🗂️ source_data\n(raw orders)")] -->|incremental filter\non order_date| B["🟫 Bronze\nbronze_table"]
    B -->|clean + enrich| C["⬜ Silver\nsilver_table"]
    C -->|MERGE upsert| C
    C -->|build dimensions| D1["DimCustomers"]
    C -->|build dimensions| D2["DimProducts"]
    C -->|build dimensions| D3["DimPayments"]
    C -->|build dimensions| D4["DimRegions"]
    C -->|build dimensions| D5["DimSales"]
    D1 & D2 & D3 & D4 & D5 -->|join on keys| F["🟨 FactSales"]

    style A fill:#f5f5f5,stroke:#999
    style B fill:#cd7f32,stroke:#7a4a1c,color:#fff
    style C fill:#d9d9d9,stroke:#888
    style D1 fill:#ffd700,stroke:#b8860b
    style D2 fill:#ffd700,stroke:#b8860b
    style D3 fill:#ffd700,stroke:#b8860b
    style D4 fill:#ffd700,stroke:#b8860b
    style D5 fill:#ffd700,stroke:#b8860b
    style F fill:#ffb300,stroke:#b8860b,color:#fff
```

<br/>

## 📂 Project Structure

```
datamodeling (catalog)
│
├── 🗂️ default
│   └── source_data        # raw simulated order data
│
├── 🟫 bronze
│   └── bronze_table        # incrementally ingested raw records
│
├── ⬜ silver
│   └── silver_table        # cleaned + upserted records
│
└── 🟨 gold
    ├── DimCustomers
    ├── DimProducts
    ├── DimPayments
    ├── DimRegions
    ├── DimSales
    └── FactSales           # central fact table
```

<br/>

## 🔄 Pipeline Walkthrough

### 1️⃣ Source Notebook
Creates `source_data`, a simulated upstream orders table, and loads data in **two batches** — an initial load and an incremental load — to mimic a real-world streaming source.

### 2️⃣ Bronze Notebook 🟫
```python
last_load_date = spark.sql("SELECT max(order_date) FROM bronze_table").collect()[0][0]
```
- Checks the **highest date already loaded** (a "watermark").
- Pulls only **new rows** from `source_data` where `order_date > last_load_date`.
- Overwrites `bronze_table` with the combined incremental + historical batch.

### 3️⃣ Silver Notebook ⬜
- Adds derived columns: `Customer_Name_Upper`, `processDate`.
- Uses a **MERGE (upsert)** statement so existing records are **updated** and new records are **inserted** — no duplicates.

### 4️⃣ Gold Notebook 🟨
- Builds **5 dimension tables** using `DISTINCT` + `ROW_NUMBER()` to generate clean surrogate keys.
- Builds the **FactSales** table by `LEFT JOIN`-ing the silver table against every dimension, replacing natural keys (`customer_id`, `product_id`...) with surrogate keys (`DimCustomerKey`, `DimProductKey`...).

<br/>

## ⭐ Star Schema (Gold Layer)

```mermaid
erDiagram
    FactSales {
        int DimSaleKey
        int DimCustomerKey
        int DimProductKey
        int DimRegionKey
        int DimPaymentKey
        int quantity
        decimal unit_price
    }
    DimCustomers {
        int DimCustomerKey
        int customer_id
        string customer_name
        string customer_email
    }
    DimProducts {
        int DimProductKey
        int product_id
        string product_name
        string product_category
    }
    DimPayments {
        int DimPaymentKey
        string payment_type
    }
    DimRegions {
        int DimRegionKey
        string country
    }
    DimSales {
        int DimSaleKey
        int order_id
        date order_date
    }

    FactSales }o--|| DimCustomers : DimCustomerKey
    FactSales }o--|| DimProducts : DimProductKey
    FactSales }o--|| DimPayments : DimPaymentKey
    FactSales }o--|| DimRegions : DimRegionKey
    FactSales }o--|| DimSales : DimSaleKey
```

<br/>

## 🧠 Key Concepts

<details>
<summary><b>🟫 Medallion Architecture</b></summary>
<br/>
A layered design (Bronze → Silver → Gold) where data quality and structure increase at each stage — raw, then cleaned, then business-ready.
</details>

<details>
<summary><b>💧 Watermarking / Incremental Load</b></summary>
<br/>
Instead of reloading the entire source every run, the pipeline tracks the last loaded <code>order_date</code> and pulls only newer rows — saving compute and avoiding duplicate processing.
</details>

<details>
<summary><b>🔀 MERGE / Upsert</b></summary>
<br/>
A single SQL statement that <b>updates</b> a row if it already exists (matched on <code>order_id</code>) or <b>inserts</b> it if it's new — the standard pattern for keeping Silver tables in sync with Bronze.
</details>

<details>
<summary><b>🔑 Surrogate Keys</b></summary>
<br/>
Auto-generated integer keys (<code>DimCustomerKey</code>, <code>DimProductKey</code>...) created with <code>ROW_NUMBER()</code>, used instead of natural business keys. They make joins faster and protect the model from changes in source system IDs.
</details>

<details>
<summary><b>⭐ Star Schema</b></summary>
<br/>
A modeling pattern with one central <b>Fact</b> table (numeric, measurable events — here, sales) surrounded by <b>Dimension</b> tables (descriptive context — customers, products, payments, regions). Optimized for fast aggregation and BI reporting.
</details>

<br/>

## 🚀 How to Run

1. Run **Source** notebook → simulates raw order data.
2. Run **Bronze** notebook → ingests new rows incrementally.
3. Run **Silver** notebook → cleans + merges into the curated table.
4. Run **Gold** notebook → builds dimensions and the fact table.

```sql
-- Quick check: view the final reporting table
SELECT * FROM datamodeling.gold.FactSales;
```

<br/>

## 📈 Sample Output

| DimSaleKey | DimCustomerKey | DimProductKey | DimRegionKey | DimPaymentKey | quantity | unit_price |
|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| 1 | 1 | 1 | 1 | 2 | 1 | 999.99 |
| 2 | 2 | 2 | 2 | 2 | 2 | 199.99 |
| 3 | 3 | 3 | 1 | 1 | 1 | 129.99 |
| 4 | 4 | 4 | 2 | 1 | 1 | 899.99 |
| 5 | 5 | 1 | 3 | 1 | 2 | 129.99 |

<br/>

## 🔮 Future Improvements

- [ ] Switch Bronze/Silver merges to **Delta Lake `MERGE`** with deletion handling (full CDC).
- [ ] Add **data quality checks** (e.g. Great Expectations / DLT expectations).
- [ ] Orchestrate notebooks with **Databricks Workflows / Jobs**.
- [ ] Add a **BI dashboard** (Databricks SQL or Power BI) on top of the Gold layer.
- [ ] Parameterize the watermark logic for true streaming (Auto Loader).

<br/>

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:60EFFF,100:0061FF&height=120&section=footer"/>

**Built with ❤️ on Databricks Free Edition**

</div>
