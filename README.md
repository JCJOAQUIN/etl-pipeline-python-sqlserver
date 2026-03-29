# etl-pipeline-python-sqlserver
Production-style ETL pipeline with Python and SQL Server. Handles API and Excel data ingestion, transformation, and efficient loading using TVPs. Designed with logging, environment configuration, and real-world data engineering practices.

# 🚀 ETL Pipeline - Python & SQL Server

This project is a **data engineering ETL pipeline** built using Python and SQL Server.
It extracts data from external sources, applies transformations, and loads it into a relational database.

---

## 📊 Architecture Diagram

```mermaid
flowchart LR

A[External APIs] --> B[Extract Layer]
C[Excel Files] --> B

B --> D[Transform Layer]

D --> E[Data Cleaning]
D --> F[Column Mapping]
D --> G[Date Normalization]

E --> H[Load Layer]
F --> H
G --> H

H --> I[SQL Server Database]

I --> J[Stored Procedures]
I --> K[Views]

H --> L[Logging System]

style B fill:#1f77b4,color:#fff
style D fill:#ff7f0e,color:#fff
style H fill:#2ca02c,color:#fff
```

```mermaid
flowchart TB

subgraph Sources
A1[External APIs]
A2[Excel Files]
end

subgraph Extract
B1[API Client]
B2[File Reader]
end

subgraph Transform
C1[Data Cleaning]
C2[Column Mapping]
C3[Normalization]
C4[Date Parsing]
end

subgraph Load
D1[Data Validation]
D2[TVP Bulk Insert]
D3[Stored Procedures]
end

subgraph Storage
E1[(SQL Server DB)]
end

subgraph Consumption
F1[Views]
F2[Reports / Analytics]
end

subgraph Observability
G1[Logging System]
end

A1 --> B1
A2 --> B2

B1 --> C1
B2 --> C1

C1 --> C2
C2 --> C3
C3 --> C4

C4 --> D1
D1 --> D2
D2 --> D3

D3 --> E1

E1 --> F1
F1 --> F2

B1 --> G1
B2 --> G1
C1 --> G1
D2 --> G1
```
---

## 📌 Overview

The pipeline follows a classic ETL architecture:

* **Extract**

  * Data retrieved from external APIs
  * Data ingestion from Excel files

* **Transform**

  * Data cleaning and normalization
  * Column mapping and restructuring
  * Date parsing and formatting
  * Handling missing and inconsistent values

* **Load**

  * Bulk data insertion into SQL Server
  * Use of Table-Valued Parameters (TVP)
  * Execution of stored procedures

---

## 🧰 Tech Stack

* **Python**

  * pandas
  * requests
  * pyodbc
  * python-dotenv

* **Database**

  * SQL Server
  * Stored Procedures
  * Views
  * Table-Valued Parameters (TVP)

---

## ⚙️ Project Structure

```bash
etl-project/
│
├── main.py
├── config/
├── extract/
├── transform/
├── load/
├── utils/
│
├── sql/
│   ├── tables.sql
│   ├── stored_procedures.sql
│   └── views.sql
│
├── mappings/
├── .env.example
├── requirements.txt
└── README.md
```

---

## 🔧 Setup & Installation

1. Clone the repository

```bash
git clone https://github.com/your-username/etl-pipeline-python-sqlserver.git
cd etl-pipeline-python-sqlserver
```

2. Create `.env` file

```env
DB_SERVER=your_server
DB_NAME=your_database
DB_USER=your_user
DB_PASSWORD=your_password

API_URL=https://api.example.com
API_KEY=your_api_key
```

3. Install dependencies

```bash
pip install -r requirements.txt
```

4. Run the pipeline

```bash
python main.py
```

---

## 📊 Features

* API data integration
* Excel data processing
* Advanced transformations with pandas
* Column mapping system
* Efficient bulk load using TVPs
* Logging system (file + console)
* Environment-based configuration

---

## 🧠 Key Concepts

* ETL architecture (Extract, Transform, Load)
* Data cleaning and normalization
* Handling heterogeneous data sources
* Performance optimization
* Scalable pipeline design

---

+--------------------------------------------------+
|              DATA PIPELINE DASHBOARD             |
+--------------------------------------------------+

📅 Date Range: 2026-01-01 → 2026-01-31

💰 Exchange Rates
--------------------------------------
USD/MXN Avg:        17.25
Max:                17.80
Min:                16.90

📦 Data Processing
--------------------------------------
Records Processed:  125,430
Errors:             12
Success Rate:       99.99%

📊 Data Sources
--------------------------------------
APIs:               ✔ Connected
Excel Files:        ✔ Processed

⚙️ Pipeline Status
--------------------------------------
Last Run:           SUCCESS
Duration:           2m 34s

---

## 🔒 Security & Data Privacy

This project is a **sanitized version of a real-world ETL solution**.

* No real credentials included
* No sensitive business data
* All endpoints and configurations are placeholders

---

## 👨‍💻 Author

Jose Carlos Joaquin Vazquez
Software Developer | Data Engineering Enthusiast

---

## ⭐ Final Notes

This project demonstrates how to build a production-style ETL pipeline integrating multiple data sources and applying best practices in data engineering.

```markdown
## 🧪 Environment Setup

1. Create virtual environment:
```

```bash
python -m venv venv
```

```markdown
2. Activate environment:
```

```bash
venv\Scripts\activate
```

```markdown
3. Install dependencies:
```

```markdown
pip install -r requirements.txt
```

```markdown
## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
```
