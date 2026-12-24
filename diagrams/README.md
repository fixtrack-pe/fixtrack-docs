# Diagrams and data model

Sources of the diagrams of chapter 5 of the report. The names in the diagrams, the database and the code are the same.

| Folder | Content |
|---|---|
| `structurizr/workspace.dsl` | C4 model: context, containers, components, a dynamic view and deployment |
| `classes/` | Class diagram of each bounded context, complete (the report splits the largest ones) |
| `database/schema.sql` | Relational model for PostgreSQL 16, one schema per bounded context. Basis of the first migration (TS15) |
| `database/test_schema.py` | Tests of the model. Each one names the stories it checks |

The texts of the diagrams are in Spanish because they are part of the report.

## View the C4 model

Requires Docker. From the root of the repository:

```bash
docker run -it --rm -p 8080:8080 -v "$(pwd)/diagrams/structurizr:/usr/local/structurizr" structurizr/structurizr local
```

Then open <http://localhost:8080>. In Git Bash on Windows, put `MSYS_NO_PATHCONV=1` before `docker`.

## Test the database

Requires Docker, Python 3.12 or newer and `psql` (included with PostgreSQL). The password is only for this temporary container.

```bash
docker run -d --rm --name fixtrack-db -e POSTGRES_PASSWORD=local -p 5432:5432 postgres:16
pip install "psycopg[binary]" pytest

export PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=local
python -m pytest diagrams/database

docker stop fixtrack-db
```

The tests create and replace their own database, `fixtrack_test`, and use only fictitious data.
