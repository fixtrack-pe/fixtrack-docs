"""Checks that the events, the class diagrams, the database, the C4 model and the stories say the same.

The database part creates its own empty database from ../database/schema.sql. See ../README.md
"""

import ast
import json
import os
import re
import subprocess
from html import unescape
from pathlib import Path

import psycopg
import pytest

HERE = Path(__file__).parent
DIAGRAMS = HERE.parent
DB = "fixtrack_consistency"
CONN = f"host={os.environ.get('PGHOST', 'localhost')} port={os.environ.get('PGPORT', '5432')} user={os.environ.get('PGUSER', 'postgres')}"


def read_json(name):
    return json.loads((HERE / name).read_text(encoding="utf-8"))


EVENTS = read_json("events.json")["events"]
DESIGN = read_json("classes.json")
TRACEABILITY = read_json("traceability.json")
CONTEXTS = DESIGN["contexts"]
CLASSES = [(context, name, data) for context, d in CONTEXTS.items() for name, data in d["classes"].items()]
C4 = (DIAGRAMS / "structurizr" / "workspace.dsl").read_text(encoding="utf-8")
CHAPTER_3 = (DIAGRAMS.parent / "docs" / "03-requirements-specification.md").read_text(encoding="utf-8")
STORY_IDS = set(re.findall(r"^#### ((?:US|TS|ES|NF)\d+)", CHAPTER_3, re.M))

# Components that are not in the C4 model because they are not part of the API
OUTSIDE_C4 = {"Landing", "Proceso", "Despliegue"}
C4_VARIABLES = {"repair-orders": "repairOrders", "customer-portal": "portal"}


def method_names(data):
    return {re.split(r"[(:]", method)[0] for method in data.get("methods", [])}


def snake(name):
    return re.sub(r"(?<=[a-z0-9])(?=[A-Z])", "_", name.replace("WhatsApp", "Whatsapp")).lower()


@pytest.fixture(scope="module")
def db():
    with psycopg.connect(CONN + " dbname=postgres", autocommit=True) as admin:
        admin.execute(f"DROP DATABASE IF EXISTS {DB}")
        admin.execute(f"CREATE DATABASE {DB}")
        subprocess.run(["psql", "-q", "-d", DB, "-f", str(DIAGRAMS / "database" / "schema.sql")], check=True)
        with psycopg.connect(f"{CONN} dbname={DB}") as connection:
            yield connection
        admin.execute(f"DROP DATABASE {DB}")


@pytest.fixture(scope="module")
def columns(db):
    """Columns of each table: {(schema, table): {column}}."""
    tables = {}
    query = """SELECT table_schema, table_name, column_name FROM information_schema.columns
               WHERE table_schema = ANY(%s)"""
    for schema, table, column in db.execute(query, ([d["schema"] for d in CONTEXTS.values()],)):
        tables.setdefault((schema, table), set()).add(column)
    return tables


# ---------------------------------------------------------------- Events and classes


def test_every_event_is_published_by_its_aggregate():
    publishers = {}
    for context, name, data in CLASSES:
        for method, codes in data.get("publishes", {}).items():
            assert method in method_names(data), (name, method)
            for code in codes:
                publishers.setdefault(code, set()).add((context, name))
    assert set(publishers) == {event["code"] for event in EVENTS}
    for event in EVENTS:
        # The webhook of WhatsApp publishes an event of the outbox
        allowed = {(event["context"], event["aggregate"]), (event["context"], "WebhookEvent")}
        assert publishers[event["code"]] & allowed, event["code"]


@pytest.mark.parametrize("context", CONTEXTS)
def test_class_diagram_shows_every_class(context):
    svg = (DIAGRAMS / "classes" / f"{context}.svg").read_text(encoding="utf-8")
    texts = {unescape(text).strip() for text in re.findall(r"<text[^>]*>([^<]*)", svg)}
    for name, data in CONTEXTS[context]["classes"].items():
        assert name in texts, name
        members = [f"+ {member}" for member in data.get("attributes", []) + data.get("methods", [])]
        missing = [member for member in members + data.get("values", []) if member not in texts]
        assert not missing, (name, missing)


# ---------------------------------------------------------------- Classes and database


def test_every_table_has_one_class(columns):
    tables = [(CONTEXTS[context]["schema"], data["table"]) for context, _, data in CLASSES if "table" in data]
    assert len(set(tables)) == len(tables)
    assert set(tables) == set(columns)


def test_attributes_match_the_columns(columns):
    value_objects = DESIGN["valueObjectColumns"]
    differences = {}
    for context, name, data in CLASSES:
        if "table" not in data:
            continue
        expected = set(DESIGN["columnsWithoutAttribute"].get(data["table"], []))
        for attribute in data["attributes"]:
            field, kind = attribute.split(": ")
            kind = re.split(r"[ ?\[]", kind)[0]
            expected |= set(value_objects[kind]) if kind in value_objects else {snake(field)}
        difference = (expected ^ columns[(CONTEXTS[context]["schema"], data["table"])]) - {"shop_id"}
        if difference:
            differences[name] = sorted(difference)
    assert differences == {}


def test_value_objects_have_one_column_per_attribute():
    for _, name, data in CLASSES:
        if name in DESIGN["valueObjectColumns"]:
            assert len(data["attributes"]) == len(DESIGN["valueObjectColumns"][name]), name


def test_enumerations_match_the_check_constraints(db):
    checks = " ".join(
        row[0] for row in db.execute("SELECT pg_get_constraintdef(oid) FROM pg_constraint WHERE contype = 'c'")
    )
    arrays = re.findall(r"(?:ANY \(+|<@ \(*)ARRAY\[(.*?)\]", checks)
    allowed = [set(re.findall(r"'([\w-]+)'::", array)) for array in arrays]
    for _, name, data in CLASSES:
        if data["kind"] == "Enumeration":
            assert set(data["values"]) in allowed, name


# ---------------------------------------------------------------- Contracts and C4


def test_c4_uses_the_same_schemas():
    for context in CONTEXTS.values():
        assert f'"Esquema {context["schema"]}"' in C4, context["schema"]


def test_contracts_between_contexts_match():
    """What a context asks for is offered by the other one with the same signature, and C4 has the arrow."""
    used = set()
    for contract in DESIGN["contracts"]:
        consumer, interface = contract["consumer"], contract["interface"]
        offered = {}
        for provider in contract["providers"]:
            owner, facade = provider["context"], provider["facade"]
            offered |= {method: (owner, facade) for method in CONTEXTS[owner]["classes"][facade]["methods"]}
            origin, target = (C4_VARIABLES.get(context, context) for context in (consumer, owner))
            assert re.search(rf"fixtrack\.api\.{origin}\s+-> fixtrack\.api\.{target} ", C4), (consumer, owner)
        for method in CONTEXTS[consumer]["classes"][interface]["methods"]:
            assert method in offered, (consumer, interface, method)
            used.add((*offered[method], method))
    for context, name, data in CLASSES:
        if name.endswith("Facade") and name != "INotificationsFacade":  # any context can ask for a notice
            for method in data["methods"]:
                assert (context, name, method) in used, f"{name}.{method} is not used"


# ---------------------------------------------------------------- Stories


def test_every_story_has_a_component():
    assert set(TRACEABILITY) == STORY_IDS
    components = set(re.findall(r'= (?:component|container) "([^"]+)"', C4)) | OUTSIDE_C4
    for story, row in TRACEABILITY.items():
        assert row["component"] in components, story


def test_traceability_names_exist(columns):
    methods = {}
    for _, name, data in CLASSES:
        methods.setdefault(name, set()).update(method_names(data))
    tables = {table for _, table in columns}
    cited = set()
    for story, row in TRACEABILITY.items():
        for reference in row.get("classes", []):
            name, _, method = reference.partition(".")
            assert name in methods and (not method or method in methods[name]), (story, reference)
        assert set(row.get("tables", [])) <= tables, story
        cited |= set(row.get("tables", []))
    assert tables - cited == set()


def test_database_tests_name_real_stories():
    source = (DIAGRAMS / "database" / "test_schema.py").read_text(encoding="utf-8")
    cited = {
        argument.value
        for node in ast.parse(source).body
        if isinstance(node, ast.FunctionDef)
        for decorator in node.decorator_list
        if isinstance(decorator, ast.Call) and getattr(decorator.func, "id", "") == "story"
        for argument in decorator.args
    }
    assert cited and cited <= STORY_IDS
