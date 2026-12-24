"""Checks that the tests detect errors: removes one protection of schema.sql at a time and runs test_schema.py.

A protection whose removal makes no test fail is not really tested. Run it as test_schema.py; see ../README.md
"""

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).parent
CHAPTER_3 = HERE.parents[1] / "docs" / "03-requirements-specification.md"
DROP = None  # removes the whole statement

# (protection, text of schema.sql, replacement)
MUTATIONS = [
    ("row-level security", "ENABLE ROW LEVEL SECURITY', t.s", "DISABLE ROW LEVEL SECURITY', t.s"),
    ("RLS also for the table owner", "FORCE ROW LEVEL SECURITY', t.s", "NO FORCE ROW LEVEL SECURITY', t.s"),
    ("one active order per device", "CREATE UNIQUE INDEX ux_orders_active", "CREATE INDEX ux_orders_active"),
    (
        "one quote awaiting an answer per order",
        "CREATE UNIQUE INDEX ux_quotes_pending",
        "CREATE INDEX ux_quotes_pending",
    ),
    ("one live link per channel", "CREATE UNIQUE INDEX ux_approval_links_live", "CREATE INDEX ux_approval_links_live"),
    ("transitions of figure 9", "('*','Received'),", "('*','Received'),('Received','Delivered'),"),
    ("sent quote is frozen", "CREATE TRIGGER trg_protect_quote ", DROP),
    ("items of a sent quote are frozen", "CREATE TRIGGER trg_protect_items ", DROP),
    ("total is the sum of the items", "CREATE CONSTRAINT TRIGGER trg_quote_total", DROP),
    ("order history chain", "CREATE TRIGGER trg_history_chain", DROP),
    ("insert-only audit log", "CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON audit", DROP),
    ("expired tracking code", "(t.code_expires_at IS NULL OR t.code_expires_at > now())", "true"),
    ("verified email", " AND a.email_verified_at IS NOT NULL", ""),
    ("email held by the shop", " AND c.email=a.email", ""),
    ("only drafts are editable", "  IF s<>'Draft' THEN", "  IF s NOT IN ('Draft','Pending') THEN"),
    (
        "sent quote only changes status",
        "       AND (to_jsonb(NEW) - '{status,row_version}'::text[]) = (to_jsonb(OLD) - '{status,row_version}'::text[]) THEN RETURN NEW",
        "       THEN RETURN NEW",
    ),
    ("one draft per order", "CREATE UNIQUE INDEX ux_quotes_draft", "CREATE INDEX ux_quotes_draft"),
    ("12-hour session", " AND expires_at <= created_at + interval '12 hours'", ""),
    ("7-day invitation", " CHECK (expires_at <= created_at + interval '7 days')", ""),
    ("10-minute code", " CHECK (expires_at <= created_at + interval '10 minutes')", ""),
    (
        "call has an author",
        "  CHECK (notice_channels IS NULL OR NOT ('Phone' = ANY(notice_channels)) OR actor_type = 'Staff'),\n",
        "",
    ),
    (
        "notice has a channel",
        "  CHECK ((entry_type = 'PickupNoticeSent') = (coalesce(cardinality(notice_channels),0) > 0)),\n",
        "",
    ),
    ("notice not duplicated", "dedup_key           varchar(200) NOT NULL UNIQUE", "dedup_key varchar(200) NOT NULL"),
    ("anonymized customer has no contact data", "ELSE num_nonnulls(full_name, phone, email)=0 END", "ELSE true END"),
    ("30 days before abandonment", "         AND closed_at >= first_pickup_notice_at + interval '30 days'", ""),
    ("2 notices before abandonment", "pickup_notices_sent >= 2 AND ", ""),
    ("approved quote has its record", "CREATE CONSTRAINT TRIGGER trg_quote_answered ", DROP),
    ("answer matches the quote", "CREATE TRIGGER trg_check_response", DROP),
    ("quote still valid", " OR q.valid_until <= now()", ""),
    ("non-original parts accepted", "NEW.decision='Approved' AND NOT NEW.accepted_non_original", "false"),
    (
        "status matches the handover record",
        "  IF handover IS DISTINCT FROM",
        "  IF false AND handover IS DISTINCT FROM",
    ),
    ("handover record is fixed", "CREATE TRIGGER trg_protect_handover", DROP),
    ("one pending invitation", "CREATE UNIQUE INDEX ux_invitations_pending", "CREATE INDEX ux_invitations_pending"),
    ("one live refresh token", "CREATE UNIQUE INDEX ux_refresh_tokens_live", "CREATE INDEX ux_refresh_tokens_live"),
    ("revoked session", " AND s.revoked_at IS NULL", ""),
    ("30-minute reset link", " CHECK (expires_at <= created_at + interval '30 minutes')", ""),
    ("1-hour block", "  CHECK (attempts < 5 OR blocked_until IS NOT NULL)\n", "  CHECK (true)\n"),
    ("reset after 100 failures", "CHECK (failed_attempts < 100 OR must_reset_password)", "CHECK (true)"),
    ("inactive shop page", "s.slug=p_slug AND s.is_active", "s.slug=p_slug"),
    (
        "no delete permission",
        "GRANT SELECT, INSERT, UPDATE ON ALL TABLES",
        "GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES",
    ),
]


def mutate(schema, find, replacement):
    assert schema.count(find) >= 1, f"Not found in schema.sql: {find}"
    if replacement is not DROP:
        return schema.replace(find, replacement, 1)
    start = schema.index(find)
    return schema[:start] + schema[schema.index(";", start) + 1 :]


def run_tests(folder):
    """Returns whether every test passed. Fails if the tests could not run: that is not a detected error."""
    env = {"CH3": str(CHAPTER_3)} | os.environ
    command = [sys.executable, "-m", "pytest", "-q", "-x", "-p", "no:cacheprovider", "test_schema.py"]
    result = subprocess.run(command, cwd=folder, env=env, capture_output=True, text=True)
    summary = result.stdout.strip().splitlines()[-1]
    if result.returncode == 0:
        return True
    assert result.returncode == 1 and " failed" in summary, f"The tests did not run:\n{result.stdout[-1500:]}"
    return False


def main():
    schema = (HERE / "schema.sql").read_text(encoding="utf-8")
    undetected = 0
    with tempfile.TemporaryDirectory() as folder:
        shutil.copy(HERE / "test_schema.py", folder)
        shutil.copy(HERE / "schema.sql", folder)
        assert run_tests(folder), "The tests must pass on the original schema first"
        for name, find, replacement in MUTATIONS:
            Path(folder, "schema.sql").write_text(mutate(schema, find, replacement), encoding="utf-8")
            detected = not run_tests(folder)
            undetected += not detected
            print("detected  " if detected else "UNDETECTED", name)
    print(f"{len(MUTATIONS)} mutations, {undetected} undetected")
    return undetected


if __name__ == "__main__":
    sys.exit(main())
