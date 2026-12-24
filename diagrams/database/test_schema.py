"""Tests of the relational model on a real PostgreSQL 16.

Each test names, with @story, the stories of the report that it checks. All data is fictitious.
How to run them: see ../README.md
"""

import hashlib
import itertools
import os
import re
import subprocess
import uuid
from contextlib import contextmanager
from datetime import datetime, timedelta, timezone
from pathlib import Path

import psycopg
import pytest
from psycopg import errors as E

DB = "fixtrack_test"
HERE = Path(__file__).parent
CONN = f"host={os.environ.get('PGHOST', 'localhost')} port={os.environ.get('PGPORT', '5432')} user={os.environ.get('PGUSER', 'postgres')}"
A, B, STAFF = uuid.uuid4(), uuid.uuid4(), uuid.uuid4()
HASH = "$argon2id$v=19$m=19456,t=2,p=1$fictitious"
n = itertools.count(1)
COVERS = {}


def h(s):
    """SHA-256 of a token: the database never stores the token itself."""
    return hashlib.sha256(str(s).encode()).digest()


def now(**k):
    """Current time, moved by the given days, hours or minutes."""
    return datetime.now(timezone.utc) + timedelta(**k)


def story(*ids):
    """Stories of chapter 3 covered by a test. Annex B of the report is built from here."""

    def d(f):
        COVERS[f.__name__] = ids
        return f

    return d


@pytest.fixture(scope="session", autouse=True)
def database():
    with psycopg.connect(CONN + " dbname=postgres", autocommit=True) as c:
        c.execute(f"DROP DATABASE IF EXISTS {DB}")
        c.execute(f"CREATE DATABASE {DB}")
    subprocess.run(["psql", "-q", "-d", DB, "-f", str(HERE / "schema.sql")], check=True)
    for s, name in ((A, "shop-a"), (B, "shop-b")):
        with api(s) as c:
            ins(c, "shops.shops", id=s, name=name, slug=name, district="Lima", contact_phone="+51900000001")
            if s == A:
                ins(
                    c,
                    "iam.users",
                    id=STAFF,
                    kind="Staff",
                    shop_id=A,
                    role="Owner",
                    full_name="Staff Member",
                    email="base@example.com",
                    password_hash=HASH,
                    terms_accepted_at=now(),
                )


@contextmanager
def session(role, shop=None, customer=None):
    """One transaction with the given database role, as the API opens it for each request."""
    with psycopg.connect(CONN + f" dbname={DB}") as c:
        if role:
            c.execute(f"SET ROLE {role}")
        c.execute(
            "SELECT set_config('app.shop_id',%s,true),set_config('app.customer_user_id',%s,true)",
            (str(shop or ""), str(customer or "")),
        )
        yield c


def api(shop=None, customer=None):
    return session("fixtrack_api", shop, customer)


def jobs():
    return session("fixtrack_jobs")


def admin():
    return session(None)


def ins(c, table, **v):
    """Inserts one row."""
    c.execute(f"INSERT INTO {table}({','.join(v)}) VALUES ({','.join(['%s'] * len(v))})", list(v.values()))


def one(c, q, *a):
    """First column of the first row."""
    return c.execute(q, a or None).fetchone()[0]


def code():
    """Random tracking code: 13 characters of 5 bits (65 bits)."""
    a = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
    x = uuid.uuid4().int
    s = "".join(a[(x >> 5 * i) & 31] for i in range(13))
    return f"{s[:4]}-{s[4:8]}-{s[8:]}"


def customer(c, shop, **k):
    """Registers a customer."""
    i = uuid.uuid4()
    ins(
        c,
        "repair_orders.customers",
        **(
            dict(
                id=i,
                shop_id=shop,
                full_name="Fictitious Customer",
                phone=f"+519{next(n):08d}",
                privacy_informed_at=now(),
            )
            | k
        ),
    )
    return i


def device(c, shop, cu):
    """Registers a device of a customer."""
    i = uuid.uuid4()
    ins(c, "repair_orders.devices", id=i, shop_id=shop, customer_id=cu, type="Phone", brand="Brand", model="Model")
    return i


def hist(c, shop, o, **k):
    """Adds an entry to the order history."""
    ins(
        c,
        "repair_orders.order_history",
        **(dict(shop_id=shop, repair_order_id=o, actor_type="Staff", actor_id=STAFF) | k),
    )


def order(c, shop, cu=None, de=None, **k):
    """Creates an order in status Received."""
    cu = cu or customer(c, shop)
    de = de or device(c, shop, cu)
    i = uuid.uuid4()
    ins(
        c,
        "repair_orders.repair_orders",
        **(
            dict(
                id=i,
                shop_id=shop,
                customer_id=cu,
                device_id=de,
                reported_fault="Does not turn on",
                tracking_code=code(),
                pickup_days=15,
                warranty_days=90,
                created_by=STAFF,
            )
            | k
        ),
    )
    hist(c, shop, i, to_status="Received")
    return i


def move(c, shop, o, frm, to, **k):
    """Moves an order to another status, with its history entry and its handover record."""
    if to in ("Delivered", "ReturnedUnrepaired", "Abandoned"):
        k.setdefault("closed_at", now())
    if to == "Delivered":
        k.setdefault("warranty_ends_on", now(days=90).date())
    if to in ("Delivered", "ReturnedUnrepaired"):
        ins(
            c,
            "repair_orders.handovers",
            repair_order_id=o,
            shop_id=shop,
            kind="Delivery" if to == "Delivered" else "Return",
            received_by="Fictitious Customer",
            confirmed=True,
            amount_charged=0,
            handed_over_by=STAFF,
        )
    k = {"status": to} | k
    c.execute(f"UPDATE repair_orders.repair_orders SET {','.join(x + '=%s' for x in k)} WHERE id=%s", [*k.values(), o])
    hist(c, shop, o, from_status=frm, to_status=to)


def path(c, o, *st, **k):
    """Moves an order through several statuses."""
    for a, b in zip(st, st[1:]):
        move(c, A, o, a, b, **(k if b == st[-1] else {}))


def quote(c, shop, o, version=1, prices=(80, 40), total=None, part=None, send=True, sent=0, valid=7, **k):
    """Creates a quote with its items and, unless send is False, sends it."""
    i = uuid.uuid4()
    ins(
        c,
        "quotes.quotes",
        **(
            dict(
                id=i,
                shop_id=shop,
                repair_order_id=o,
                version=version,
                findings="Damaged port",
                total=sum(prices) if total is None else total,
                estimated_days=2,
                warranty_days=90,
                created_by=STAFF,
            )
            | k
        ),
    )
    for p, x in enumerate(prices, 1):
        ins(
            c,
            "quotes.quote_items",
            shop_id=shop,
            quote_id=i,
            position=p,
            kind="Part" if part else "Labor",
            part_type=part,
            description="Work",
            price=x,
        )
    if send:
        c.execute(
            "UPDATE quotes.quotes SET status='Pending',sent_at=%s,valid_until=%s WHERE id=%s",
            (now(days=sent), now(days=sent + valid), i),
        )
    return i


def link(c, q, t=None, **k):
    """Creates an approval link for a quote."""
    i = uuid.uuid4()
    ins(
        c,
        "quotes.approval_links",
        **(dict(id=i, shop_id=A, quote_id=q, channel="Email", token_hash=h(t or i), expires_at=now(days=7)) | k),
    )
    return i


def answer(c, q, decision="Approved", status=None, **k):
    """Records the answer of the customer to a quote."""
    if "approval_link_id" not in k and k.get("channel") != "InPerson":
        k["approval_link_id"] = link(c, q)
    ins(
        c,
        "quotes.quote_responses",
        **(
            dict(quote_id=q, shop_id=A, decision=decision, channel="Email", quote_version=1, quote_total=120)
            | ({} if k.get("channel") == "InPerson" else {"ip_address": "192.0.2.1"})
            | k
        ),
    )
    c.execute("UPDATE quotes.quotes SET status=%s WHERE id=%s", (status or decision, q))


def expire(c, q):
    """Expires a quote, as the scheduled job does."""
    c.execute("UPDATE quotes.quotes SET status='Expired' WHERE id=%s", (q,))


bad = pytest.raises  # the database must reject the operation


# ================================================= structure
@story("TS15")
def test_no_fk_crosses_schemas():
    with admin() as c:
        assert (
            one(
                c,
                "SELECT count(*) FROM pg_constraint x JOIN pg_class a ON a.oid=conrelid JOIN pg_class b ON b.oid=confrelid WHERE contype='f' AND a.relnamespace<>b.relnamespace",
            )
            == 0
        )


@story("NF10", "TS10", "TS15")
def test_every_table_forces_rls():
    with admin() as c:
        assert c.execute("""SELECT n.nspname||'.'||c.relname FROM pg_class c JOIN pg_namespace n ON n.oid=relnamespace WHERE relkind='r' AND nspname NOT IN ('pg_catalog','information_schema')
        AND NOT (relrowsecurity AND relforcerowsecurity)""").fetchall() == [("notifications.webhook_events",)]


@story("NF10")
def test_roles_cannot_bypass_rls():
    with admin() as c:
        assert (
            c.execute(
                "SELECT rolname FROM pg_roles WHERE rolname LIKE 'fixtrack%' AND (rolsuper OR rolbypassrls)"
            ).fetchall()
            == []
        )
        assert one(c, "SELECT count(*) FROM pg_roles WHERE rolname LIKE 'fixtrack%'") == 4


@story("NF02")
def test_every_fk_has_index():
    with admin() as c:
        assert (
            c.execute("""SELECT conrelid::regclass::text,conname FROM pg_constraint k WHERE contype='f' AND NOT EXISTS
        (SELECT 1 FROM pg_index i WHERE i.indrelid=k.conrelid AND (i.indkey::int2[])[0:cardinality(k.conkey)-1] @> k.conkey)""").fetchall()
            == []
        )


@story("NF04")
def test_no_field_for_device_password():
    with admin() as c:
        assert (
            c.execute(
                r"SELECT table_name,column_name FROM information_schema.columns WHERE table_schema NOT IN ('pg_catalog','information_schema','iam') AND column_name ~ 'password|passcode|unlock|pattern|\mpin\M'"
            ).fetchall()
            == []
        )


@story("TS15")
def test_api_never_deletes():
    # Only the items of a draft, which a trigger also protects
    with admin() as c:
        assert c.execute(
            "SELECT table_name FROM information_schema.table_privileges WHERE grantee='fixtrack_api' AND privilege_type='DELETE'"
        ).fetchall() == [("quote_items",)]


# ================================================= isolation between shops
@story("NF10", "ES09", "TS10", "US08")
def test_shop_sees_only_its_rows():
    with api(A) as c:
        o = order(c, A)
    for s, k in ((B, 0), (A, 1), (None, 0)):
        with api(s) as c:
            assert one(c, "SELECT count(*) FROM repair_orders.repair_orders WHERE id=%s", o) == k


@story("ES09")
def test_cannot_write_into_other_shop():
    with bad(E.InsufficientPrivilege), api(A) as c:
        customer(c, B)


@story("ES09")
def test_cannot_change_other_shop():
    with api(A) as c:
        o = order(c, A)
    with api(B) as c:
        assert c.execute("UPDATE repair_orders.repair_orders SET reported_fault='x' WHERE id=%s", (o,)).rowcount == 0


@story("NF10")
def test_child_cannot_point_to_other_shop():
    with api(A) as c:
        cu = customer(c, A)
    with bad(E.ForeignKeyViolation), jobs() as c:
        device(c, B, cu)


@story("TS10")
def test_shop_does_not_leak_through_the_pool():
    """The same connection serves two shops: the value lasts only for the transaction."""
    with api(A) as c:
        order(c, A)
    with psycopg.connect(CONN + f" dbname={DB}") as c:
        c.execute("SET ROLE fixtrack_api")
        c.execute("SELECT set_config('app.shop_id',%s,true)", (str(A),))
        assert one(c, "SELECT count(*) FROM repair_orders.repair_orders") > 0
        c.commit()
        assert one(c, "SELECT count(*) FROM repair_orders.repair_orders") == 0


@story("NF10")
def test_gate_role_reads_only_its_columns():
    for sql in (
        "SELECT full_name FROM iam.users",
        "SELECT * FROM repair_orders.customers",
        "SELECT code_hash FROM customer_portal.link_requests",
    ):
        with bad(E.InsufficientPrivilege), session("fixtrack_gate") as c:
            c.execute(sql)


# ================================================= US05 to US11: customer, device and order
@story("US05")
def test_customer_not_duplicated_by_email():
    with bad(E.UniqueViolation), api(A) as c:
        customer(c, A, email="dup@example.com")
        customer(c, A, email="dup@example.com")


@story("US05")
def test_customer_not_duplicated_by_phone_without_email():
    with bad(E.UniqueViolation), api(A) as c:
        customer(c, A, phone="+51911111111")
        customer(c, A, phone="+51911111111")


@story("US05", "US35")
def test_same_email_in_two_shops():
    for s in (A, B):
        with api(s) as c:
            customer(c, s, email="dos@example.com")


@story("US05", "NF04")
def test_privacy_notice_is_required():
    with bad(E.NotNullViolation), api(A) as c:
        customer(c, A, privacy_informed_at=None)


@story("US06")
def test_one_active_order_per_device():
    with bad(E.UniqueViolation), api(A) as c:
        cu = customer(c, A)
        d = device(c, A, cu)
        order(c, A, cu, d)
        order(c, A, cu, d)


@story("US06")
def test_finished_order_frees_device():
    with api(A) as c:
        cu = customer(c, A)
        d = device(c, A, cu)
        o = order(c, A, cu, d)
        path(c, o, "Received", "ReadyForReturn", return_reason="CustomerWithdrew")
        move(c, A, o, "ReadyForReturn", "ReturnedUnrepaired")
        order(c, A, cu, d)


@story("US06", "TS01", "ES02")
@pytest.mark.parametrize("x", ["ABCD-1234-ABCDU", "ABCD-1234-ABCD", "abcd-1234-abcde", "ABCD12341ABCDEF"])
def test_tracking_code_format(x):
    with bad((E.CheckViolation, E.StringDataRightTruncation)), api(A) as c:
        order(c, A, tracking_code=x)


@story("US06")
def test_accessories_are_from_the_form():
    with api(A) as c:
        order(c, A, accessories=["Case", "Charger"])
    with bad(E.CheckViolation), api(A) as c:
        order(c, A, accessories=["Otro"])


@story("US31")
def test_order_keeps_its_deadlines_when_shop_changes_them():
    with api(A) as c:
        o = order(c, A)
        c.execute("UPDATE shops.shops SET pickup_days=5,warranty_days=30")
        assert c.execute(
            "SELECT pickup_days,warranty_days FROM repair_orders.repair_orders WHERE id=%s", (o,)
        ).fetchone() == (15, 90)
        c.rollback()


def intake(c):
    o = order(c, A)
    ins(c, "repair_orders.intake_conditions", repair_order_id=o, shop_id=A, recorded_by=STAFF)
    return o


@story("US24")
def test_photos_up_to_six():
    with api(A) as c:
        o = intake(c)
        for p in range(1, 7):
            ins(c, "repair_orders.intake_photos", shop_id=A, repair_order_id=o, position=p, file_key=uuid.uuid4().hex)
        with bad(E.CheckViolation):
            ins(c, "repair_orders.intake_photos", shop_id=A, repair_order_id=o, position=7, file_key="x7")
        c.rollback()


@story("US24")
def test_intake_checks_match_screen():
    with api(A) as c:
        o = intake(c)
        for p in ("Screen", "Housing", "Buttons", "Camera", "Charging"):
            ins(c, "repair_orders.intake_checks", repair_order_id=o, shop_id=A, part=p, is_damaged=p == "Screen")


@story("US24")
def test_intake_cannot_change_but_accepts_notes():
    with api(A) as c:
        o = intake(c)
    with api(A) as c:
        ins(c, "repair_orders.intake_notes", shop_id=A, repair_order_id=o, note="Customer remark", recorded_by=STAFF)
    with bad(E.InsufficientPrivilege), api(A) as c:
        c.execute("UPDATE repair_orders.intake_conditions SET description='Nuevo'")
    with bad(E.RestrictViolation), admin() as c:
        c.execute("UPDATE repair_orders.intake_conditions SET description='Nuevo'")


@story("US10")
def test_assignment_goes_to_history():
    with api(A) as c:
        o = order(c, A)
        hist(c, A, o, entry_type="TechnicianAssigned", technician_id=STAFF)
        hist(c, A, o, entry_type="TechnicianUnassigned", technician_id=STAFF)
        path(c, o, "Received", "InDiagnosis")
    with bad(E.CheckViolation), api(A) as c:
        hist(c, A, o, entry_type="TechnicianAssigned")


@story("US11")
def test_delivery_needs_warranty_and_handover():
    st = ("Received", "InDiagnosis", "AwaitingApproval", "InRepair", "ReadyForPickup")
    with api(A) as c:
        o = order(c, A)
        path(c, o, *st)
    with bad(E.CheckViolation), api(A) as c:
        c.execute("UPDATE repair_orders.repair_orders SET status='Delivered',closed_at=now() WHERE id=%s", (o,))
    with bad(E.CheckViolation), api(A) as c:
        c.execute(
            "UPDATE repair_orders.repair_orders SET status='Delivered',closed_at=now(),warranty_ends_on=current_date WHERE id=%s",
            (o,),
        )
        hist(c, A, o, from_status="ReadyForPickup", to_status="Delivered")
    with api(A) as c:
        move(c, A, o, "ReadyForPickup", "Delivered")


@story("US11")
def test_return_has_no_warranty():
    with bad(E.CheckViolation), api(A) as c:
        o = order(c, A)
        path(c, o, "Received", "ReadyForReturn", return_reason="CustomerWithdrew")
        move(c, A, o, "ReadyForReturn", "ReturnedUnrepaired", warranty_ends_on=now().date())


@story("US09")
def test_return_needs_reason():
    with bad(E.CheckViolation), api(A) as c:
        path(c, order(c, A), "Received", "ReadyForReturn")


@story("US33", "ES02")
def test_old_code_stops_working():
    x, y = code(), code()
    with api(A) as c:
        o = uuid.uuid4()
        tracked(c, o, x)
        c.execute("UPDATE tracking.tracked_orders SET tracking_code=%s WHERE repair_order_id=%s", (y, o))
    with api() as c:
        assert [one(c, "SELECT count(*) FROM tracking.find_by_code(%s)", z) for z in (x, y)] == [0, 1]


@story("US39")
def test_warranty_return_has_no_fee():
    with api(A) as c:
        o = order(c, A)
    with api(A) as c:
        order(c, A, original_order_id=o)
    with bad(E.CheckViolation), api(A) as c:
        order(c, A, original_order_id=o, diagnosis_fee=20)


@story("US39")
def test_warranty_decision_needs_reason():
    with bad(E.CheckViolation), api(A) as c:
        ins(
            c,
            "repair_orders.diagnoses",
            repair_order_id=order(c, A),
            shop_id=A,
            cause="x",
            warranty_covered=False,
            recorded_by=STAFF,
        )
    with bad(E.CheckViolation), api(A) as c:
        hist(c, A, order(c, A), entry_type="WarrantyDenied")


@story("US07")
def test_list_uses_index():
    with api(A) as c:
        c.execute("SET enable_seqscan=off")
        assert "ix_orders_list" in " ".join(
            r[0]
            for r in c.execute(
                "EXPLAIN SELECT * FROM repair_orders.repair_orders WHERE status='InRepair' ORDER BY created_at DESC LIMIT 20"
            )
        )


@story("US09", "TS02")
def test_optimistic_concurrency():
    with api(A) as c:
        o = order(c, A)
    for k in (1, 0):
        with api(A) as c:
            assert (
                c.execute(
                    "UPDATE repair_orders.repair_orders SET technician_id=%s,row_version=row_version+1 WHERE id=%s AND row_version=1",
                    (STAFF, o),
                ).rowcount
                == k
            )


# ================================================= figure 9, read from chapter 3
ES = {
    "R": "Received",
    "D": "InDiagnosis",
    "W": "AwaitingApproval",
    "IR": "InRepair",
    "L": "ReadyForPickup",
    "E": "Delivered",
    "PD": "ReadyForReturn",
    "DS": "ReturnedUnrepaired",
    "A": "Abandoned",
}


def fig9():
    f = (
        Path(os.environ.get("CH3", HERE.parents[1] / "docs" / "03-requirements-specification.md"))
        .read_text()
        .split("*Figura 9.")[0]
        .split("```mermaid")[-1]
    )
    return {(ES[a], ES[b]) for a, b in re.findall(r"^\s*(\w+) --> (\w+)", f, re.M)}


@story("US09", "TS02")
def test_transitions_equal_figure_9():
    ok = fig9()
    assert len(ok) == 14
    with admin() as c:
        c.execute("ALTER TABLE repair_orders.order_history DISABLE TRIGGER trg_history_chain")
        o = order_admin(c)
        got = set()
        for a, b in itertools.product(ES.values(), repeat=2):
            try:
                with c.transaction():
                    hist(c, A, o, from_status=a, to_status=b)
                got.add((a, b))
            except E.CheckViolation:
                pass
        c.rollback()
    assert got == ok


def order_admin(c):
    return order(c, A)


@story("US09")
def test_status_without_history_rejected():
    with api(A) as c:
        o = order(c, A)
    with bad(E.CheckViolation), api(A) as c:
        c.execute("UPDATE repair_orders.repair_orders SET status='InDiagnosis' WHERE id=%s", (o,))


@story("US09")
def test_history_cannot_skip():
    with bad(E.CheckViolation), api(A) as c:
        o = order(c, A)
        move(c, A, o, "InDiagnosis", "InRepair")


# ================================================= US25: pickup and abandonment
@story("US25")
@pytest.mark.parametrize("notices,days,ok", [(2, 30, 1), (1, 30, 0), (2, 29, 0)])
def test_abandon_needs_30_days_and_2_notices(notices, days, ok):
    def run():
        with api(A) as c:
            o = order(c, A)
            path(
                c,
                o,
                "Received",
                "ReadyForReturn",
                return_reason="CustomerWithdrew",
                first_pickup_notice_at=now(days=-days, minutes=-1),
                pickup_notices_sent=notices,
            )
            hist(
                c,
                A,
                o,
                entry_type="PickupNoticeSent",
                notice_channels=["Email", "WhatsApp"],
                actor_type="System",
                actor_id=None,
            )
            move(c, A, o, "ReadyForReturn", "Abandoned")

    if ok:
        run()
    else:
        with bad(E.CheckViolation):
            run()


@story("US25")
def test_call_counts_as_a_notice_and_says_who_made_it():
    with api(A) as c:
        o = order(c, A)
        hist(c, A, o, entry_type="PickupNoticeSent", notice_channels=["Phone"], reason="No answer")
    with bad(E.CheckViolation), api(A) as c:
        hist(c, A, o, entry_type="PickupNoticeSent", notice_channels=["Phone"], actor_type="System", actor_id=None)
    for x in (None, [], ["Fax"]):
        with bad(E.CheckViolation), api(A) as c:
            hist(c, A, o, entry_type="PickupNoticeSent", notice_channels=x)


@story("US25", "US31")
def test_pickup_deadline_before_abandon():
    with bad(E.CheckViolation), api(A) as c:
        c.execute("UPDATE shops.shops SET pickup_days=30")


# ================================================= quotes
@story("US13")
def test_total_is_sum():
    with bad(E.CheckViolation), api(A) as c:
        quote(c, A, order(c, A), total=100)


@story("US13")
def test_quote_without_items():
    with bad(E.CheckViolation), api(A) as c:
        quote(c, A, order(c, A), prices=(), total=50)


@story("US13")
def test_item_price_positive():
    with bad(E.CheckViolation), api(A) as c:
        quote(c, A, order(c, A), prices=(80, 0))


@story("US13")
def test_draft_can_be_edited_and_is_not_sent():
    with api(A) as c:
        o = order(c, A)
        q = quote(c, A, o, send=False)
        c.execute("DELETE FROM quotes.quote_items WHERE quote_id=%s AND position=2", (q,))
        c.execute("UPDATE quotes.quote_items SET price=90 WHERE quote_id=%s", (q,))
        c.execute("UPDATE quotes.quotes SET total=90 WHERE id=%s", (q,))
        assert c.execute("SELECT status,sent_at,valid_until FROM quotes.quotes WHERE id=%s", (q,)).fetchone() == (
            "Draft",
            None,
            None,
        )
    with bad(E.UniqueViolation), api(A) as c:
        quote(c, A, o, 2, send=False)
    with bad((E.CheckViolation, E.UniqueViolation)), api(A) as c:
        answer(c, q)


@story("US13")
def test_empty_draft_is_saved_but_not_sent():
    with api(A) as c:
        q = quote(c, A, order(c, A), prices=(), send=False)
    with bad(E.CheckViolation), api(A) as c:
        c.execute(
            "UPDATE quotes.quotes SET status='Pending',sent_at=now(),valid_until=now()+interval '7 days' WHERE id=%s",
            (q,),
        )


@story("US13", "US14", "ES07")
@pytest.mark.parametrize(
    "sql",
    [
        "UPDATE quotes.quotes SET total=1 WHERE id=%s",
        "UPDATE quotes.quotes SET valid_until=valid_until+interval '1 day' WHERE id=%s",
        "UPDATE quotes.quote_items SET price=1 WHERE quote_id=%s",
        "DELETE FROM quotes.quote_items WHERE quote_id=%s",
        "UPDATE quotes.quotes SET status='Draft',sent_at=NULL,valid_until=NULL WHERE id=%s",
    ],
)
def test_sent_quote_is_what_the_customer_saw(sql):
    with bad(E.RestrictViolation), api(A) as c:
        c.execute(sql, (quote(c, A, order(c, A)),))


@story("US13")
def test_part_needs_type():
    with bad(E.CheckViolation), api(A) as c:
        ins(
            c,
            "quotes.quote_items",
            shop_id=A,
            quote_id=quote(c, A, order(c, A), send=False),
            position=9,
            kind="Part",
            description="Pantalla",
            price=10,
        )


@story("US13")
def test_one_pending_quote():
    with bad(E.UniqueViolation), api(A) as c:
        o = order(c, A)
        quote(c, A, o)
        quote(c, A, o, 2)


@story("US29")
def test_reissue_expired():
    with api(A) as c:
        o = order(c, A)
        q = quote(c, A, o)
        expire(c, q)
        c.execute("UPDATE quotes.quotes SET status='Superseded' WHERE id=%s", (q,))
        quote(c, A, o, 2)


@story("US29")
def test_replace_a_pending_quote():
    with api(A) as c:
        o = order(c, A)
        q = quote(c, A, o)
        d = quote(c, A, o, 2, send=False)
        c.execute("UPDATE quotes.quotes SET status='Superseded' WHERE id=%s", (q,))
        c.execute(
            "UPDATE quotes.quotes SET status='Pending',sent_at=now(),valid_until=now()+interval '7 days' WHERE id=%s",
            (d,),
        )
    with bad(E.CheckViolation), api(A) as c:
        answer(c, q)


@story("US26", "TS19")
def test_expired_additional_goes_back_to_repair():
    with api(A) as c:
        o = order(c, A)
        path(c, o, "Received", "InDiagnosis", "AwaitingApproval")
        q = quote(c, A, o)
        answer(c, q)
        move(c, A, o, "AwaitingApproval", "InRepair", approved_total=120)
        d = quote(c, A, o, kind="Additional", sequence=2)
        move(c, A, o, "InRepair", "AwaitingApproval")
    with jobs() as c:
        c.execute("UPDATE quotes.quotes SET status='Expired' WHERE id=%s", (d,))
        c.execute("UPDATE repair_orders.repair_orders SET status='InRepair' WHERE id=%s", (o,))
        hist(c, A, o, from_status="AwaitingApproval", to_status="InRepair", actor_type="System", actor_id=None)
    with api(A) as c:
        assert (
            c.execute("SELECT approved_total FROM repair_orders.repair_orders WHERE id=%s", (o,)).fetchone()[0] == 120
        )


@story("US29")
def test_close_expired_changes_nothing_else():
    with api(A) as c:
        q = quote(c, A, order(c, A))
        expire(c, q)
        c.execute("UPDATE quotes.quotes SET closed_at=now() WHERE id=%s", (q,))
    with bad(E.RestrictViolation), api(A) as c:
        c.execute("UPDATE quotes.quotes SET estimated_days=9 WHERE id=%s", (q,))


@story("US26", "ES07")
def test_additional_quote_keeps_the_approved_one():
    with api(A) as c:
        o = order(c, A)
        q = quote(c, A, o)
        answer(c, q)
        quote(c, A, o, kind="Additional", sequence=2)
        assert one(c, "SELECT status FROM quotes.quotes WHERE id=%s", q) == "Approved"
    with bad(E.CheckViolation), api(A) as c:
        quote(c, A, order(c, A), kind="Additional")


@story("US14", "US29")
def test_expired_cannot_be_approved():
    with bad(E.RestrictViolation), api(A) as c:
        q = quote(c, A, order(c, A))
        expire(c, q)
        c.execute("UPDATE quotes.quotes SET status='Approved' WHERE id=%s", (q,))


@story("US14", "TS04")
def test_past_validity_cannot_be_answered_even_if_job_did_not_run():
    with bad(E.CheckViolation), api(A) as c:
        answer(c, quote(c, A, order(c, A), sent=-8))


@story("ES07", "US14", "US15")
@pytest.mark.parametrize(
    "sql",
    [
        "UPDATE quotes.quotes SET total=1 WHERE id=%s",
        "UPDATE quotes.quotes SET status='Rejected' WHERE id=%s",
        "UPDATE quotes.quote_items SET price=1 WHERE quote_id=%s",
    ],
)
def test_approved_is_frozen(sql):
    with bad(E.RestrictViolation), api(A) as c:
        q = quote(c, A, order(c, A))
        answer(c, q)
        c.execute(sql, (q,))


@story("ES08", "US14")
def test_approval_needs_its_record():
    with bad(E.CheckViolation), api(A) as c:
        q = quote(c, A, order(c, A))
        c.execute("UPDATE quotes.quotes SET status='Approved' WHERE id=%s", (q,))
    with bad(E.CheckViolation), api(A) as c:
        answer(c, quote(c, A, order(c, A)), "Rejected", "Approved")


@story("ES08")
def test_record_matches_what_customer_saw():
    with bad(E.CheckViolation), api(A) as c:
        answer(c, quote(c, A, order(c, A)), quote_total=999)


@story("US13", "US14", "US28")
@pytest.mark.parametrize("part", ["Alternative", "Used"])
def test_non_original_needs_express_acceptance(part):
    with bad(E.CheckViolation), api(A) as c:
        answer(c, quote(c, A, order(c, A), part=part))
    with api(A) as c:
        answer(c, quote(c, A, order(c, A), part=part), accepted_non_original=True)


@story("US14", "US15")
def test_single_response():
    with bad((E.UniqueViolation, E.CheckViolation)), api(A) as c:
        q = quote(c, A, order(c, A))
        answer(c, q)
        answer(c, q, "Rejected")


@story("US28")
def test_in_person_needs_evidence():
    with bad(E.CheckViolation), api(A) as c:
        answer(c, quote(c, A, order(c, A)), channel="InPerson")
    with api(A) as c:
        answer(
            c,
            quote(c, A, order(c, A)),
            channel="InPerson",
            evidence_type="Signature",
            evidence_file_key="f",
            registered_by=STAFF,
        )


@story("ES03")
def test_link_of_another_quote_or_channel():
    with bad(E.CheckViolation), api(A) as c:
        answer(c, quote(c, A, order(c, A)), approval_link_id=link(c, quote(c, A, order(c, A))))
    with bad(E.CheckViolation), api(A) as c:
        q = quote(c, A, order(c, A))
        answer(c, q, approval_link_id=link(c, q, channel="WhatsApp"))


@story("TS08", "US27")
def test_one_live_link_per_channel():
    with api(A) as c:
        q = quote(c, A, order(c, A))
        link(c, q)
        link(c, q, channel="WhatsApp")
    with bad(E.UniqueViolation), api(A) as c:
        link(c, q, issue_number=2)
    with api(A) as c:
        c.execute("UPDATE quotes.approval_links SET revoked_at=now() WHERE quote_id=%s", (q,))
        link(c, q, issue_number=2)


@story("TS08", "ES03")
def test_link_resolution():
    t, v = uuid.uuid4(), uuid.uuid4()
    with api(A) as c:
        q = quote(c, A, order(c, A))
        link(c, q, t)
        q2 = quote(c, A, order(c, A))
        link(c, q2, v, expires_at=now(days=-1))
    f = "SELECT quote_id,is_usable FROM quotes.resolve_approval_link(%s)"
    with api() as c:
        assert [c.execute(f, (h(x),)).fetchall() for x in (t, v, "otro")] == [[(q, True)], [(q2, False)], []]


@story("TS04", "US14")
def test_approval_is_atomic():
    with api(A) as c:
        o = order(c, A)
        path(c, o, "Received", "InDiagnosis", "AwaitingApproval")
        q = quote(c, A, o)
    with bad(E.CheckViolation), api(A) as c:
        answer(c, q)
        move(c, A, o, "AwaitingApproval", "Delivered")
    with api(A) as c:
        assert one(c, "SELECT status FROM quotes.quotes WHERE id=%s", q) == "Pending"
    with api(A) as c:
        answer(c, q)
        move(c, A, o, "AwaitingApproval", "InRepair", approved_total=120)


# ================================================= tracking and customer portal
def tracked(c, o, cd, shop=A, **k):
    ins(
        c,
        "tracking.tracked_orders",
        **(
            dict(
                repair_order_id=o,
                shop_id=shop,
                tracking_code=cd,
                device_label="Brand Model",
                status="Received",
                warranty_days=90,
                received_at=now(),
                updated_at=now(),
            )
            | k
        ),
    )


@story("US16", "US17", "TS03")
def test_tracking_by_code():
    a, b = code(), code()
    with api(A) as c:
        tracked(c, uuid.uuid4(), a)
        tracked(c, uuid.uuid4(), b, code_expires_at=now(days=-1))
    with api() as c:
        assert [one(c, "SELECT count(*) FROM tracking.find_by_code(%s)", x) for x in (a, a.lower(), b, code())] == [
            1,
            1,
            0,
            0,
        ]
        assert one(c, "SELECT count(*) FROM tracking.tracked_orders") == 0


@story("US16", "TS03")
def test_tracking_has_no_personal_data():
    with admin() as c:
        assert (
            one(
                c,
                r"SELECT count(*) FROM information_schema.columns WHERE table_schema='tracking' AND column_name ~ 'customer|email|phone|name'",
            )
            == 0
        )


@story("US32", "TS11")
def test_public_page_only_if_active():
    s = uuid.uuid4()
    f = "SELECT count(*) FROM shops.find_public_profile('shop-c')"
    with api(s) as c:
        ins(c, "shops.shops", id=s, name="C", slug="shop-c", district="Lima", contact_phone="+51900000002")
    with api() as c:
        assert one(c, f) == 1
        assert one(c, "SELECT count(*) FROM shops.shops") == 0
    with api(s) as c:
        c.execute("UPDATE shops.shops SET is_active=false")
    with api() as c:
        assert one(c, f) == 0
        assert one(c, "SELECT count(*) FROM shops.find_public_profiles(%s)", [s]) == 1


def account(email, verified=True):
    u, a = uuid.uuid4(), uuid.uuid4()
    with api(customer=u) as c:
        ins(
            c,
            "iam.users",
            id=u,
            kind="Customer",
            full_name="Cliente",
            email=email,
            password_hash=HASH,
            terms_accepted_at=now(),
        )
        ins(
            c,
            "customer_portal.customer_accounts",
            id=a,
            user_id=u,
            email=email,
            email_verified_at=now() if verified else None,
        )
    return u, a


def linked(c, a, o):
    ins(c, "customer_portal.linked_orders", customer_account_id=a, repair_order_id=o)


@story("US35", "TS20")
def test_customer_sees_only_linked_orders_of_any_shop():
    (u, a), (u2, _) = account("uno@example.com"), account("otro@example.com")
    os_ = [uuid.uuid4() for _ in range(3)]
    f = "SELECT count(*) FROM tracking.find_for_customer(%s)"
    for o, s in zip(os_, (A, B, A)):
        with api(s) as c:
            tracked(c, o, code(), s)
    with api(customer=u) as c:
        [linked(c, a, o) for o in os_[:2]]
    with api(customer=u) as c:
        assert one(c, f, os_) == 2
    with api(customer=u2) as c:
        assert one(c, f, os_) == 0
        assert one(c, "SELECT count(*) FROM customer_portal.linked_orders") == 0


@story("US35", "US05")
def test_verified_email_finds_orders_and_follows_corrections():
    u, a = account("lucia@example.com")
    f = "SELECT count(*) FROM tracking.find_for_customer(%s)"
    ids = lambda c: [r[0] for r in c.execute("SELECT * FROM repair_orders.find_orders_by_email('Lucia@example.com')")]
    os_ = []
    for s in (A, B):
        with api(s) as c:
            cu = customer(c, s, email="lucia@example.com")
            o = order(c, s, cu)
            tracked(c, o, code(), s)
            os_.append(o)
    with api(customer=u) as c:
        assert sorted(ids(c)) == sorted(os_)
        assert one(c, f, os_) == 2
        assert one(c, "SELECT count(*) FROM repair_orders.customers") == 0
    with api(B) as c:
        c.execute("UPDATE repair_orders.customers SET email='otra@example.com' WHERE id=%s", (cu,))
    with api(customer=u) as c:
        assert ids(c) == os_[:1]
        assert one(c, f, os_) == 1


@story("US34")
def test_unverified_customer_sees_nothing():
    u, a = account("sin@example.com", False)
    o = uuid.uuid4()
    with api(A) as c:
        tracked(c, o, code())
    with api(customer=u) as c:
        linked(c, a, o)
        assert one(c, "SELECT count(*) FROM tracking.find_for_customer(%s)", [o]) == 0


@story("US36", "ES10")
def test_order_links_to_one_account():
    (u, a), (u2, a2) = account("x1@example.com"), account("x2@example.com")
    o = uuid.uuid4()
    with api(customer=u) as c:
        linked(c, a, o)
    with bad(E.UniqueViolation), api(customer=u2) as c:
        linked(c, a2, o)


@story("US36")
def test_confirmation_code_lasts_10_minutes():
    u, a = account("z1@example.com")
    with bad(E.CheckViolation), api(customer=u) as c:
        ins(
            c,
            "customer_portal.link_requests",
            customer_account_id=a,
            repair_order_id=uuid.uuid4(),
            code_hash=h(1),
            expires_at=now(minutes=11),
        )


@story("ES10")
def test_five_failures_block_the_order_for_everyone():
    (u, a), (u2, _) = account("y1@example.com"), account("y2@example.com")
    o = uuid.uuid4()
    r = dict(customer_account_id=a, repair_order_id=o, code_hash=h(1), expires_at=now(minutes=9), attempts=5)
    with bad(E.CheckViolation), api(customer=u) as c:
        ins(c, "customer_portal.link_requests", **r)
    with api(customer=u) as c:
        ins(c, "customer_portal.link_requests", **r, blocked_until=now(hours=1))
    with api(customer=u2) as c:
        assert one(c, "SELECT customer_portal.link_blocked_until(%s)", o) > now(minutes=59)


# ================================================= access
def staff(c, shop, email, **k):
    ins(
        c,
        "iam.users",
        **(
            dict(
                kind="Staff",
                shop_id=shop,
                role="Owner",
                full_name="Staff Member",
                email=email,
                password_hash=HASH,
                terms_accepted_at=now(),
            )
            | k
        ),
    )


@story("US21", "TS05", "US20")
def test_sign_in_lookup():
    with api(A) as c:
        staff(c, A, "dueno@example.com")
    with api() as c:
        assert one(c, "SELECT shop_id FROM iam.find_for_sign_in('Staff','Dueno@example.com')") == A
        assert one(c, "SELECT count(*) FROM iam.find_for_sign_in('Customer','dueno@example.com')") == 0
        assert one(c, "SELECT count(*) FROM iam.users") == 0


@story("US20")
def test_email_and_slug_are_unique():
    with bad(E.UniqueViolation), api(B) as c:
        staff(c, B, "base@example.com")
    s = uuid.uuid4()
    with bad(E.UniqueViolation), api(s) as c:
        ins(c, "shops.shops", id=s, name="X", slug="shop-a", district="Lima", contact_phone="+51900000003")


@story("NF03", "US22", "TS20")
@pytest.mark.parametrize(
    "k",
    [
        {"role": None},
        {"role": "Admin"},
        {"password_hash": "texto-plano"},
        {"kind": "Customer"},
        {"terms_accepted_at": None},
    ],
)
def test_invalid_staff(k):
    with bad((E.CheckViolation, E.InsufficientPrivilege, E.NotNullViolation)), api(A) as c:
        staff(c, A, f"{uuid.uuid4()}@example.com", **k)


@story("ES01", "US38")
def test_100_failures_force_reset():
    with bad(E.CheckViolation), api(A) as c:
        staff(c, A, "cien@example.com", failed_attempts=100)
    with api(A) as c:
        staff(c, A, "cien@example.com", failed_attempts=100, must_reset_password=True)


@story("US22", "ES04")
def test_invitation():
    v = dict(
        shop_id=A,
        email="new@example.com",
        role="Technician",
        token_hash=h("inv"),
        expires_at=now(days=6),
        invited_by=STAFF,
    )
    with bad(E.CheckViolation), api(A) as c:
        ins(c, "iam.staff_invitations", **v | {"expires_at": now(days=8)})
    with bad(E.CheckViolation), api(A) as c:
        ins(c, "iam.staff_invitations", **v | {"role": "Owner"})
    with api(A) as c:
        ins(c, "iam.staff_invitations", **v)
    with bad(E.UniqueViolation), api(A) as c:
        ins(c, "iam.staff_invitations", **v | {"token_hash": h("inv2")})
    with api() as c:
        assert one(c, "SELECT count(*) FROM iam.find_invitation(%s)", h("inv")) == 1
    with api(A) as c:
        c.execute("UPDATE iam.staff_invitations SET accepted_at=now()")
    with api() as c:
        assert one(c, "SELECT count(*) FROM iam.find_invitation(%s)", h("inv")) == 0


@story("US21", "TS05", "ES06", "US22")
def test_refresh_rotation_and_revocation():
    s = uuid.uuid4()
    a, b = uuid.uuid4(), uuid.uuid4()
    f = "SELECT already_used,is_valid FROM iam.find_refresh_token(%s)"
    with api(A) as c:
        ins(c, "iam.sessions", id=s, user_id=STAFF, expires_at=now(hours=11))
        ins(c, "iam.refresh_tokens", session_id=s, token_hash=h(a), expires_at=now(minutes=30))
    with bad(E.UniqueViolation), api(A) as c:
        ins(c, "iam.refresh_tokens", session_id=s, token_hash=h(b), expires_at=now(minutes=30))
    with api(A) as c:
        c.execute("UPDATE iam.refresh_tokens SET used_at=now() WHERE session_id=%s", (s,))
        ins(c, "iam.refresh_tokens", session_id=s, token_hash=h(b), expires_at=now(minutes=30))
    with api() as c:
        assert [c.execute(f, (h(x),)).fetchone() for x in (a, b)] == [(True, False), (False, True)]
    with api(B) as c:
        assert c.execute("UPDATE iam.sessions SET revoked_at=now()").rowcount == 0
    with api(A) as c:
        c.execute("UPDATE iam.sessions SET revoked_at=now() WHERE id=%s", (s,))
    with api() as c:
        assert c.execute(f, (h(b),)).fetchone() == (False, False)


@story("US21", "TS05")
def test_session_lasts_12_hours_at_most():
    with bad(E.CheckViolation), api(A) as c:
        ins(c, "iam.sessions", user_id=STAFF, expires_at=now(hours=13))


@story("US41", "US38")
def test_password_change_closes_only_the_other_sessions():
    mine, other = uuid.uuid4(), uuid.uuid4()
    f = "SELECT is_valid FROM iam.find_refresh_token(%s)"
    with api(A) as c:
        for s in (mine, other):
            ins(c, "iam.sessions", id=s, user_id=STAFF, expires_at=now(hours=11))
            ins(c, "iam.refresh_tokens", session_id=s, token_hash=h(s), expires_at=now(minutes=30))
    with api(A) as c:
        c.execute("UPDATE iam.users SET password_hash=%s WHERE id=%s", (HASH + "2", STAFF))
        c.execute("UPDATE iam.sessions SET revoked_at=now() WHERE user_id=%s AND id<>%s", (STAFF, mine))
    with api() as c:
        assert [one(c, f, h(s)) for s in (mine, other)] == [True, False]


@story("US38")
def test_password_reset_single_use_30_minutes():
    with bad(E.CheckViolation), api(A) as c:
        ins(c, "iam.password_reset_tokens", user_id=STAFF, token_hash=h("r0"), expires_at=now(hours=2))
    with api(A) as c:
        ins(c, "iam.password_reset_tokens", user_id=STAFF, token_hash=h("r1"), expires_at=now(minutes=29))
    with api() as c:
        assert one(c, "SELECT user_id FROM iam.find_password_reset(%s)", h("r1")) == STAFF
    with api(A) as c:
        c.execute("UPDATE iam.password_reset_tokens SET used_at=now()")
    with api() as c:
        assert one(c, "SELECT count(*) FROM iam.find_password_reset(%s)", h("r1")) == 0


# ================================================= notices, audit and privacy
NOTI = "INSERT INTO notifications.outbox_messages(shop_id,channel,template,recipient,dedup_key) VALUES (%s,'Email','order_ready','a@example.com',%s) ON CONFLICT (dedup_key) DO NOTHING"


@story("TS19", "TS07")
def test_job_twice_one_notice():
    k = uuid.uuid4().hex
    with jobs() as c:
        assert [c.execute(NOTI, (A, k)).rowcount for _ in range(2)] == [1, 0]


@story("TS07")
def test_max_five_attempts():
    with bad(E.CheckViolation), jobs() as c:
        c.execute(NOTI, (A, uuid.uuid4().hex))
        c.execute("UPDATE notifications.outbox_messages SET attempts=6")


@story("TS07", "US18")
def test_notice_is_saved_with_the_change_or_not_at_all():
    k = uuid.uuid4().hex
    with bad(E.CheckViolation), api(A) as c:
        o = order(c, A)
        c.execute(NOTI, (A, k))
        move(c, A, o, "Received", "Delivered")
    with jobs() as c:
        assert one(c, "SELECT count(*) FROM notifications.outbox_messages WHERE dedup_key=%s", k) == 0


@story("TS07")
def test_two_workers_never_take_same_notice():
    with jobs() as c:
        [c.execute(NOTI, (A, uuid.uuid4().hex)) for _ in range(4)]
    q = "SELECT id FROM notifications.outbox_messages WHERE status='Pending' ORDER BY next_attempt_at,id LIMIT 2 FOR UPDATE SKIP LOCKED"
    with jobs() as a, jobs() as b:
        x = {r[0] for r in a.execute(q)}
        y = {r[0] for r in b.execute(q)}
        assert len(x) == len(y) == 2 and not x & y


@story("US30", "TS12")
def test_phone_is_e164_and_stop_reaches_every_shop():
    with bad(E.CheckViolation), api(A) as c:
        customer(c, A, phone="987654321")
    for s in (A, B):
        with api(s) as c:
            customer(c, s, phone="+51922222222", whatsapp_consent_at=now())
    with jobs() as c:
        assert (
            c.execute(
                "UPDATE repair_orders.customers SET whatsapp_revoked_at=now() WHERE phone='+51922222222'"
            ).rowcount
            == 2
        )


@story("ES13")
def test_webhook_event_once():
    with api() as c:
        assert [
            c.execute(
                "INSERT INTO notifications.webhook_events(event_id) VALUES ('wamid.1') ON CONFLICT DO NOTHING"
            ).rowcount
            for _ in range(2)
        ] == [1, 0]


@story("NF07", "TS09", "ES08")
def test_audit_is_append_only():
    with api(A) as c:
        ins(
            c,
            "audit.audit_log",
            shop_id=A,
            repair_order_id=uuid.uuid4(),
            actor_type="Staff",
            action="QuoteApproved",
            entity_type="Quote",
            entity_id=uuid.uuid4(),
            channel="Web",
        )
    for sql in ("UPDATE audit.audit_log SET action='x'", "DELETE FROM audit.audit_log"):
        for role in ("fixtrack_api", "fixtrack_jobs"):
            with bad(E.InsufficientPrivilege), session(role, A) as c:
                c.execute(sql)
        with bad(E.RestrictViolation), admin() as c:
            c.execute(sql)


@story("US37")
def test_audit_of_an_order_includes_quotes_and_notices():
    o = uuid.uuid4()
    with api(A) as c:
        for e in ("RepairOrder", "Quote", "OutboxMessage"):
            ins(
                c,
                "audit.audit_log",
                shop_id=A,
                repair_order_id=o,
                actor_type="System",
                action="x",
                entity_type=e,
                entity_id=uuid.uuid4(),
                channel="System",
            )
        assert one(c, "SELECT count(*) FROM audit.audit_log WHERE repair_order_id=%s", o) == 3


@story("NF05")
def test_anonymize_everywhere_and_keep_the_order():
    with api(A) as c:
        cu = customer(c, A, email="borrar@example.com")
        o = order(c, A, cu)
        path(c, o, "Received", "InDiagnosis", "AwaitingApproval", "InRepair", "ReadyForPickup", "Delivered")
        c.execute(
            "INSERT INTO notifications.outbox_messages(shop_id,repair_order_id,channel,template,recipient,dedup_key,status,sent_at) VALUES (%s,%s,'Email','t','borrar@example.com',%s,'Sent',now())",
            (A, o, str(o)),
        )
    with jobs() as c:
        c.execute(
            "UPDATE repair_orders.customers SET full_name=NULL,phone=NULL,email=NULL,anonymized_at=now() WHERE id=%s",
            (cu,),
        )
        c.execute("UPDATE repair_orders.handovers SET received_by=NULL WHERE repair_order_id=%s", (o,))
        c.execute("UPDATE notifications.outbox_messages SET recipient=NULL,payload='{}' WHERE repair_order_id=%s", (o,))
        assert one(c, "SELECT count(*) FROM repair_orders.repair_orders WHERE customer_id=%s", cu) == 1
    with bad(E.CheckViolation), jobs() as c:
        c.execute("UPDATE repair_orders.customers SET email='vuelve@example.com' WHERE id=%s", (cu,))
    with bad(E.RestrictViolation), jobs() as c:
        c.execute("UPDATE repair_orders.handovers SET amount_charged=1 WHERE repair_order_id=%s", (o,))
