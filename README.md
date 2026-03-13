# MySQL Query Trainer

A local, hands-on SQL practice environment with:

- A **MySQL database** preloaded with realistic e-commerce style data.
- One **large fact table** (`page_views`) with **200,000 rows**.
- A Python CLI trainer that gives you **Easy → Medium → Hard** exercises.
- Immediate feedback by comparing your result set to a reference answer.

## What's included

- `docker-compose.yml` – runs MySQL 8 locally.
- `sql/init/01_schema_and_seed.sql` – schema + data generation at container startup.
- `challenges.json` – progressive SQL challenges.
- `trainer.py` – interactive practice tool.
- `requirements.txt` – Python dependency.

## Quick start

1. Start MySQL:

```bash
docker compose up -d
```

2. Install Python dependency:

```bash
python3 -m pip install -r requirements.txt
```

3. Run the trainer:

```bash
python3 trainer.py
```

## Default DB credentials

- Host: `127.0.0.1`
- Port: `3306`
- User: `trainer`
- Password: `trainerpass`
- Database: `sql_practice`

You can override these with environment variables:

- `MYSQL_HOST`
- `MYSQL_PORT`
- `MYSQL_USER`
- `MYSQL_PASSWORD`
- `MYSQL_DATABASE`

## How the trainer works

- Choose a level (`easy`, `medium`, `hard`) and challenge.
- Write SQL (multi-line supported, end with `;`).
- The tool runs your query and compares it to a hidden reference query.
- If the result sets match, you pass.

## Notes

- The checker compares full result sets (including values). It is strict about matching result content.
- For learning, each challenge includes a hint and expected columns.
- You can always inspect `challenges.json` after solving if you want to learn alternative query patterns.
