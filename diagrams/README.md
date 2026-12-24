# Diagrams and data model

Sources of the diagrams of chapter 5 of the report. The names in the diagrams, the database and the code are the same.

| Folder | Content |
|---|---|
| `structurizr/workspace.dsl` | C4 model: context, containers, components, a dynamic view and deployment |
| `classes/` | Class diagram of each bounded context, complete (the report splits the largest ones) |
| `database/schema.sql` | Relational model for PostgreSQL 16, one schema per bounded context. Basis of the first migration (TS15) |
| `database/test_schema.py` | Tests of the model. Each one names the stories it checks |
| `database/mutation_check.py` | Removes one protection of the schema at a time and checks that a test fails |
| `model/events.json` | The 41 domain events of the event storming, with their trigger, aggregate, stories and transitions |
| `model/classes.json` | Classes, attributes and methods of each bounded context, and the contracts between contexts |
| `model/traceability.json` | Component, classes and tables of each of the 88 stories. Source of Annex B |
| `model/test_events.py` | Checks the events against the lifecycles of chapter 3 and simulates 20,000 orders |
| `model/test_consistency.py` | Checks that the events, the classes, the database, the C4 model and the stories say the same |

The texts of the diagrams are in Spanish because they are part of the report.

## View the C4 model

Requires Docker. From the root of the repository:

```bash
docker run -it --rm -p 8080:8080 -v "$(pwd)/diagrams/structurizr:/usr/local/structurizr" structurizr/structurizr local
```

Then open <http://localhost:8080>. In Git Bash on Windows, put `MSYS_NO_PATHCONV=1` before `docker`.

## Run the checks

Requires Docker, Python 3.12 or newer and `psql` (included with PostgreSQL). The password is only for this temporary container.

```bash
docker run -d --rm --name fixtrack-db -e POSTGRES_PASSWORD=local -p 5432:5432 postgres:16
pip install "psycopg[binary]" pytest

export PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=local
python -m pytest diagrams
python diagrams/database/mutation_check.py

docker stop fixtrack-db
```

The tests create and replace their own databases, `fixtrack_test` and `fixtrack_consistency`, and use only fictitious data.

When a story, an event, a class or a table changes, update its file here first. The tests then show what else has to change.
