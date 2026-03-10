@"
# 🎂 Banking Data Cake Pipeline

End-to-end data engineering project built with **Apache Airflow**, **dbt**, and **Docker**.

## 🏗️ Architecture (Medallion)
``````
CSV File → 🥚 Bronze → 🧁 Silver → 🎂 Gold
``````

## 🛠️ Tech Stack
- 🐳 Docker & Docker Compose
- 🌬️ Apache Airflow 2.9
- 📦 dbt 1.7
- 🐘 PostgreSQL 15

## 🚀 How to Run
``````bash
docker compose up postgres -d
docker compose up airflow-webserver airflow-scheduler -d
``````
Open http://localhost:8080 → login: admin / admin123

## 📊 Pipeline Steps
1. **load_csv_to_bronze** → Loads raw CSV into PostgreSQL
2. **run_dbt_silver** → Cleans data, removes duplicates & bad records
3. **run_dbt_gold** → Business metrics & customer risk scores

## 👨‍💻 Author
Zakaria — Data Scientist learning Data Engineering
"@ | Out-File -FilePath "README.md" -Encoding utf8

git add README.md
git commit -m "📝 Add professional README"
git push
