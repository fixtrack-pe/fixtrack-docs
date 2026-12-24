"""Checks the event storming model (events.json) against chapter 3 of the report.

The order and quote lifecycles are read from the Mermaid sources of figures 9 and 10, so a change in the
report that is not in the model, or the other way round, makes a test fail. See ../README.md
"""

import json
import random
import re
from pathlib import Path

HERE = Path(__file__).parent
CHAPTER_3 = (HERE.parents[1] / "docs" / "03-requirements-specification.md").read_text(encoding="utf-8")
MODEL = json.loads((HERE / "events.json").read_text(encoding="utf-8"))
EVENTS = MODEL["events"]
BY_ID = {event["id"]: event for event in EVENTS}
START = "*"


def figure_transitions(index):
    """Transitions of the state diagram number `index` of chapter 3, without the final state."""
    diagram = re.findall(r"```mermaid\n(stateDiagram.*?)```", CHAPTER_3, re.S)[index]
    arrows = re.findall(r"^\s*(\S+) --> (\S+?)(?::|$)", diagram, re.M)
    return {(START if origin == "[*]" else origin, target) for origin, target in arrows if target != "[*]"}


def model_transitions(field):
    return {tuple(step.split(">")) for event in EVENTS for step in event.get(field, [])}


ORDER_LIFECYCLE = figure_transitions(0)  # figure 9
QUOTE_LIFECYCLE = figure_transitions(1)  # figure 10
STORY_IDS = set(re.findall(r"^#### ((?:US|TS|ES|NF)\d+)", CHAPTER_3, re.M))
STORY_EPICS = dict(re.findall(r"^\| \d+ \| FT-\d+ \| (\w+) \| .*? \| (EP\d+) \|", CHAPTER_3, re.M))


# ---------------------------------------------------------------- Lifecycles


def test_every_order_transition_has_an_event():
    assert ORDER_LIFECYCLE - model_transitions("orderTransitions") == set()


def test_no_event_invents_an_order_transition():
    assert model_transitions("orderTransitions") - ORDER_LIFECYCLE == set()


def test_quote_transitions_match_figure_10():
    assert model_transitions("quoteTransitions") == QUOTE_LIFECYCLE


# ---------------------------------------------------------------- Stories


def test_every_cited_story_exists():
    for event in EVENTS:
        assert set(event["stories"]) <= STORY_IDS, event["code"]


def test_every_story_of_the_repair_flow_has_an_event():
    """EP02 to EP04 are the repair flow. Read-only stories change nothing, so they have no event."""
    flow = {story for story, epic in STORY_EPICS.items() if epic in ("EP02", "EP03", "EP04") and story.startswith("US")}
    covered = {story for event in EVENTS for story in event["stories"]}
    assert flow - covered - set(MODEL["readOnlyStories"]) == set()


def test_notices_required_by_us30_are_sent():
    notified = {event["code"] for event in EVENTS if event["notifiesCustomer"]}
    required = {
        "RepairOrderCreated",
        "QuoteSent",
        "RepairCompleted",
        "DeviceMarkedForReturn",
        "PickupDeadlineExpired",
        "TrackingCodeRegenerated",
    }
    assert required <= notified


# ---------------------------------------------------------------- Rules of event storming


def test_event_names_are_past_facts_of_the_business():
    for event in EVENTS:
        name = event["name"].lower()
        assert re.search(r"\b(\w+ad[oa]s?|\w+id[oa]s?|puesto|devuelto|cubierta)\b", name), event["name"]
        assert not re.search(r"\b(actualizad|modificad|guardad|insertad|eliminad|procesad)", name), event["name"]


def test_codes_are_unique_and_in_the_past():
    codes = [event["code"] for event in EVENTS]
    names = [event["name"] for event in EVENTS]
    assert len(set(codes)) == len(codes) and len(set(names)) == len(names)
    for code in codes:
        assert re.fullmatch(r"([A-Z][a-zA-Z]+)(ed|Sent|Withdrew|Unrepaired|Irreparable|Out|Return)", code), code


def test_each_event_has_one_trigger():
    """A command has an actor who reads something before deciding. A policy has no actor."""
    for event in EVENTS:
        if event["trigger"] == "command":
            assert event.get("actor") and event.get("readModel"), event["code"]
            assert re.match(r"\w+(ar|er|ir)\b", event["action"]), event["action"]
        else:
            assert "actor" not in event, event["code"]
            assert re.match(r"(Al|Si|Tras|Ante|\d+ días)\b", event["action"]), event["action"]


def test_actors_respect_the_permissions_of_us22():
    technician = {
        "DiagnosisStarted",
        "DiagnosisRecorded",
        "DeviceDeclaredIrreparable",
        "QuoteSent",
        "QuoteSuperseded",
        "ExpiredQuoteClosed",
        "RepairCompleted",
        "AdditionalQuoteSent",
        "RepairNotCompleted",
        "WarrantyAccepted",
        "WarrantyDenied",
    }
    receptionist = {
        "DeviceRegistered",
        "RepairOrderCreated",
        "IntakeConditionRecorded",
        "DeviceDelivered",
        "DeviceReturnedUnrepaired",
        "WarrantyReturnRegistered",
        "PickupCallRegistered",
    }
    assert {event["code"] for event in EVENTS if event.get("actor") == "Técnico"} <= technician
    assert {event["code"] for event in EVENTS if event.get("actor") == "Recepcionista"} <= receptionist
    assert {event["code"] for event in EVENTS if event.get("actor") == "Dueño"} == {"OrderAbandoned"}


def test_every_stage_has_a_pivotal_event():
    for phase in MODEL["phases"][:-1]:  # notices happen in any stage
        assert any(event["pivotal"] for event in EVENTS if event["phase"] == phase), phase


def test_each_aggregate_belongs_to_one_context():
    contexts = {}
    for event in EVENTS:
        contexts.setdefault(event["aggregate"], set()).add(event["context"])
    assert all(len(owners) == 1 for owners in contexts.values()), contexts


def test_only_quotes_changes_the_quote_status():
    assert {event["context"] for event in EVENTS if event.get("quoteTransitions")} == {"quotes"}


def test_every_event_is_reachable():
    warranty_only = {30, 31}  # they follow the diagnosis of a warranty return
    reached, pending = {1, 6}, [1, 6]
    while pending:
        for following in BY_ID[pending.pop()].get("next", []):
            if following not in reached:
                reached.add(following)
                pending.append(following)
    expected = {event["id"] for event in EVENTS if event["phase"] != MODEL["phases"][-1]}
    assert expected - reached - warranty_only == set()


def test_hotspots_point_to_real_events_and_stories():
    for hotspot in MODEL["hotspots"]:
        assert hotspot["event"] in BY_ID and set(hotspot["stories"]) <= STORY_IDS, hotspot["id"]


def test_texts_fit_on_a_board_note():
    for event in EVENTS:
        assert len(event["name"]) <= 40 and len(event["action"]) <= 55, event["code"]


# ---------------------------------------------------------------- Simulation

SENT, APPROVED, REJECTED, LINK_REISSUED, QUOTE_EXPIRED, REPLACED, CLOSED = 11, 12, 13, 14, 15, 16, 17
DIAGNOSIS_STARTED, DIAGNOSIS_RECORDED, WARRANTY_STARTED = 7, 8, 24
ADDITIONAL_SENT, ADDITIONAL_REJECTED, RESUMED = 20, 21, 38
DEADLINE_EXPIRED, CALL, DELIVERED, RETURNED, ABANDONED = 27, 41, 23, 26, 28
CONTACT_CORRECTED, WARRANTY_RETURN, ACCEPTED, DENIED, CODE_EXPIRED = 40, 29, 30, 31, 32


def possible_events(current, order, warranty, additional, rng):
    """Events that may follow the current one, given the state of the order and of its quote."""
    options = list(BY_ID[current].get("next", []))
    if current == DIAGNOSIS_STARTED and warranty:
        options = [ACCEPTED, DENIED]
    if additional and current in (ADDITIONAL_SENT, LINK_REISSUED):
        options = [option for option in options if option != REJECTED]
        options += [] if ADDITIONAL_REJECTED in options else [ADDITIONAL_REJECTED]
    if current == CONTACT_CORRECTED:
        options = [LINK_REISSUED] if order == "W" else [5, DIAGNOSIS_STARTED, 9]
    if current == QUOTE_EXPIRED:
        options = [RESUMED] if additional else [REPLACED, CLOSED]
    if not additional or current == QUOTE_EXPIRED:
        options = [option for option in options if option != ADDITIONAL_REJECTED]
    if current in (DEADLINE_EXPIRED, CALL):
        options = [DELIVERED if order == "L" else RETURNED, ABANDONED]
    if current == DIAGNOSIS_RECORDED and order != "D":
        options = []
    if current == WARRANTY_STARTED and rng.random() < 0.5:
        options = [CODE_EXPIRED]
    return options


def test_twenty_thousand_random_orders_follow_the_figures():
    """No order leaves the diagrams of chapter 3, and all of them can reach a final status."""
    rng = random.Random(7)
    final, seen, ends = {"E", "DS", "A"}, set(), set()
    for _ in range(20_000):
        order, quote, warranty, additional, previous, current = START, None, False, False, None, 1
        for step in range(200):
            event = BY_ID[current]
            if current == SENT:
                assert order == "D" or (order == "W" and previous == REPLACED)
            for origin, target in (change.split(">") for change in event.get("orderTransitions", [])):
                if origin == order or (origin == START and current in (2, WARRANTY_RETURN)):
                    assert (origin, target) in ORDER_LIFECYCLE
                    seen.add((origin, target))
                    order = target
                    break
            if current in (SENT, ADDITIONAL_SENT):
                seen |= {(START, "DR"), ("DR", "P")}
                quote = "P"
            elif event.get("quoteTransitions"):
                targets = [t for o, t in (change.split(">") for change in event["quoteTransitions"]) if o == quote]
                assert targets, (event["code"], quote)
                seen.add((quote, targets[0]))
                quote = targets[0]
            if current == ADDITIONAL_SENT:
                additional = True
            if current in (APPROVED, ADDITIONAL_REJECTED):
                additional = False
            if current == WARRANTY_RETURN:
                warranty, quote = True, None
            options = possible_events(current, order, warranty, additional, rng)
            if current == QUOTE_EXPIRED:
                additional = False
            if not options:
                break
            previous, current = current, rng.choice(options)
        ends.add(order)
        assert order in final or step == 199, (order, current)
    assert final <= ends
    assert (ORDER_LIFECYCLE | QUOTE_LIFECYCLE) - seen - {("P", "SU")} == set()
