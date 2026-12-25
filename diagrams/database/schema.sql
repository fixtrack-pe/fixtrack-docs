-- FixTrack: relational model for PostgreSQL 16.
-- One database with one schema per bounded context.
-- Rules of the model:
--   1. No foreign keys between schemas: a context stores only the identifier of the other.
--   2. Every shop table has shop_id and an RLS policy (NF10, TS10, ES09).
--   3. Child tables reference (shop_id, id) of their parent, so they can never belong to another shop.
--      Only tracking.find_for_customer reads other schemas, and it checks that the order belongs to the customer.
--   4. Money is numeric(10,2) in soles; dates are timestamptz.

\set ON_ERROR_STOP on
BEGIN;

-- ---------------------------------------------------------------- Roles
-- owner: migrations · api: requests · jobs: scheduled jobs (TS19) · gate: only the entry functions
-- None is a superuser or has BYPASSRLS, and RLS also applies to the owner of the tables (FORCE).
DO $$ BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='fixtrack_owner') THEN CREATE ROLE fixtrack_owner NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='fixtrack_api')   THEN CREATE ROLE fixtrack_api   NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='fixtrack_jobs')  THEN CREATE ROLE fixtrack_jobs  NOLOGIN; END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='fixtrack_gate')  THEN CREATE ROLE fixtrack_gate  NOLOGIN; END IF;
END $$;
GRANT CREATE ON DATABASE :"DBNAME" TO fixtrack_owner;
GRANT fixtrack_owner, fixtrack_gate TO CURRENT_USER;
SET ROLE fixtrack_owner;

CREATE SCHEMA iam;
CREATE SCHEMA shops;
CREATE SCHEMA repair_orders;
CREATE SCHEMA quotes;
CREATE SCHEMA tracking;
CREATE SCHEMA customer_portal;
CREATE SCHEMA notifications;
CREATE SCHEMA audit;
CREATE SCHEMA shared;

-- Shop and user of the request. The API sets them after validating the token (TS10).
-- When they are not set they return NULL and the policies show no rows (NF10).
CREATE FUNCTION shared.current_shop_id() RETURNS uuid LANGUAGE sql STABLE
  RETURN nullif(current_setting('app.shop_id', true), '')::uuid;
CREATE FUNCTION shared.current_customer_user_id() RETURNS uuid LANGUAGE sql STABLE
  RETURN nullif(current_setting('app.customer_user_id', true), '')::uuid;
CREATE FUNCTION shared.reject_change() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'Table %.% is insert-only', TG_TABLE_SCHEMA, TG_TABLE_NAME USING ERRCODE='restrict_violation'; END $$;

-- ---------------------------------------------------------------- shops
CREATE TABLE shops.shops (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name                varchar(120) NOT NULL,
  slug                varchar(60)  NOT NULL UNIQUE CHECK (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  district            varchar(60)  NOT NULL,               -- A1: sign-up asks only for the district
  address             varchar(200),                        -- A7: completed in Settings
  contact_phone       varchar(16)  NOT NULL CHECK (contact_phone ~ '^\+[1-9][0-9]{7,14}$'),
  whatsapp_phone      varchar(16)  CHECK (whatsapp_phone ~ '^\+[1-9][0-9]{7,14}$'),
  repairs_phones      boolean      NOT NULL DEFAULT true,
  repairs_laptops     boolean      NOT NULL DEFAULT false,
  -- Shop Settings (US31, A7)
  logo_file_key       varchar(200),
  opening_hours       jsonb        NOT NULL DEFAULT '{}',
  quote_validity_days smallint     NOT NULL DEFAULT 7  CHECK (quote_validity_days BETWEEN 1 AND 60),
  pickup_days         smallint     NOT NULL DEFAULT 15 CHECK (pickup_days BETWEEN 1 AND 29),   -- before the 30 days of abandonment (US25)
  warranty_days       smallint     NOT NULL DEFAULT 90 CHECK (warranty_days BETWEEN 0 AND 730),
  notify_by_email     boolean      NOT NULL DEFAULT true,
  notify_by_whatsapp  boolean      NOT NULL DEFAULT true,
  is_active           boolean      NOT NULL DEFAULT true,
  created_at          timestamptz  NOT NULL DEFAULT now(),
  CHECK (repairs_phones OR repairs_laptops)
);

-- ---------------------------------------------------------------- iam
CREATE TABLE iam.users (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  kind              varchar(10)  NOT NULL CHECK (kind IN ('Staff','Customer')),
  shop_id           uuid,
  role              varchar(15)  CHECK (role IN ('Owner','Receptionist','Technician')),
  full_name         varchar(120) NOT NULL,
  email             varchar(254) NOT NULL CHECK (email = lower(email) AND email LIKE '%_@_%'),
  password_hash     varchar(200) NOT NULL CHECK (password_hash LIKE '$argon2id$%'),                     -- NF03
  language          varchar(6)   NOT NULL DEFAULT 'es-419' CHECK (language IN ('es-419','en-US')),      -- US23, NF09
  terms_accepted_at timestamptz  NOT NULL,                                                              -- A1, C4: Peruvian Law 29733
  -- ES01: progressive wait from the 5th failure; at 100 the password must be reset
  failed_attempts   smallint     NOT NULL DEFAULT 0 CHECK (failed_attempts BETWEEN 0 AND 100),
  next_attempt_at   timestamptz,
  must_reset_password boolean    NOT NULL DEFAULT false,
  is_active         boolean      NOT NULL DEFAULT true,
  created_at        timestamptz  NOT NULL DEFAULT now(),
  UNIQUE (kind, email),
  CHECK (failed_attempts < 100 OR must_reset_password),
  -- Staff belong to a single shop and have a role; a customer has neither
  CHECK ((kind='Staff' AND shop_id IS NOT NULL AND role IS NOT NULL) OR (kind='Customer' AND shop_id IS NULL AND role IS NULL))
);
CREATE INDEX ix_users_shop ON iam.users (shop_id) WHERE shop_id IS NOT NULL;

-- US22, A8: the account is created when the person accepts the invitation and sets a password
CREATE TABLE iam.staff_invitations (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id     uuid         NOT NULL,
  email       varchar(254) NOT NULL CHECK (email = lower(email) AND email LIKE '%_@_%'),
  role        varchar(15)  NOT NULL CHECK (role IN ('Receptionist','Technician')),                      -- never Owner
  token_hash  bytea        NOT NULL UNIQUE CHECK (octet_length(token_hash)=32),
  expires_at  timestamptz  NOT NULL CHECK (expires_at <= created_at + interval '7 days'),
  accepted_at timestamptz,
  revoked_at  timestamptz,
  invited_by  uuid         NOT NULL REFERENCES iam.users,
  created_at  timestamptz  NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX ux_invitations_pending ON iam.staff_invitations (shop_id, email) WHERE accepted_at IS NULL AND revoked_at IS NULL;
CREATE INDEX ix_invitations_invited_by ON iam.staff_invitations (invited_by);

-- One session per sign-in. The JWT carries its id: once revoked it stops working at once (ES06, US22)
CREATE TABLE iam.sessions (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    uuid        NOT NULL REFERENCES iam.users,
  created_at timestamptz NOT NULL DEFAULT now(),
  expires_at timestamptz NOT NULL,                                                                      -- US21: 12 hours at most
  revoked_at timestamptz,
  CHECK (expires_at > created_at AND expires_at <= created_at + interval '12 hours')
);
CREATE INDEX ix_sessions_user ON iam.sessions (user_id);
-- TS05: rotating refresh token. If a used one arrives, the whole session is revoked
CREATE TABLE iam.refresh_tokens (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  session_id uuid        NOT NULL REFERENCES iam.sessions ON DELETE CASCADE,
  token_hash bytea       NOT NULL UNIQUE CHECK (octet_length(token_hash)=32),
  expires_at timestamptz NOT NULL,                                                                      -- US21: 30 minutes without activity
  used_at    timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_refresh_tokens_session ON iam.refresh_tokens (session_id);
CREATE UNIQUE INDEX ux_refresh_tokens_live ON iam.refresh_tokens (session_id) WHERE used_at IS NULL;

CREATE TABLE iam.password_reset_tokens (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    uuid        NOT NULL REFERENCES iam.users,
  token_hash bytea       NOT NULL UNIQUE CHECK (octet_length(token_hash)=32),
  expires_at timestamptz NOT NULL CHECK (expires_at <= created_at + interval '30 minutes'),             -- US38
  used_at    timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_password_reset_user ON iam.password_reset_tokens (user_id);
CREATE UNIQUE INDEX ux_password_reset_live ON iam.password_reset_tokens (user_id) WHERE used_at IS NULL;

-- ---------------------------------------------------------------- repair_orders
CREATE TABLE repair_orders.customers (
  id                    uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id               uuid         NOT NULL,
  full_name             varchar(120),
  phone                 varchar(16)  CHECK (phone ~ '^\+[1-9][0-9]{7,14}$'),
  email                 varchar(254) CHECK (email = lower(email) AND email LIKE '%_@_%'),
  privacy_informed_at   timestamptz  NOT NULL,
  whatsapp_consent_at   timestamptz,
  whatsapp_revoked_at   timestamptz,                      -- US30: answered "STOP" or withdrew consent
  marketing_consent_at  timestamptz,
  email_stopped_at      timestamptz,                      -- N1: unsubscribed from email notices
  language              varchar(6)   NOT NULL DEFAULT 'es-419' CHECK (language IN ('es-419','en-US')), -- NF09: language of the notices
  erasure_requested_at  timestamptz,                      -- NF05: the 10 business days start here
  anonymized_at         timestamptz,
  created_at            timestamptz  NOT NULL DEFAULT now(),
  UNIQUE (shop_id, id),
  -- NF05: anonymized = no contact data; until then, name and phone are required
  CHECK (CASE WHEN anonymized_at IS NULL THEN full_name IS NOT NULL AND phone IS NOT NULL ELSE num_nonnulls(full_name, phone, email)=0 END)
);
-- US05: the same customer is not duplicated within a shop
CREATE UNIQUE INDEX ux_customers_email ON repair_orders.customers (shop_id, email) WHERE email IS NOT NULL;
CREATE UNIQUE INDEX ux_customers_phone ON repair_orders.customers (shop_id, phone) WHERE email IS NULL AND phone IS NOT NULL;
CREATE INDEX ix_customers_email ON repair_orders.customers (email) WHERE email IS NOT NULL;            -- US35: searches across all shops
CREATE INDEX ix_customers_phone ON repair_orders.customers (phone) WHERE phone IS NOT NULL;            -- "STOP" arrives with only the number

CREATE TABLE repair_orders.devices (
  id            uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id       uuid        NOT NULL,
  customer_id   uuid        NOT NULL,
  type          varchar(10) NOT NULL CHECK (type IN ('Phone','Laptop')),
  brand         varchar(60) NOT NULL,
  model         varchar(80) NOT NULL,
  serial_number varchar(40),
  created_at    timestamptz NOT NULL DEFAULT now(),
  UNIQUE (shop_id, id),
  FOREIGN KEY (shop_id, customer_id) REFERENCES repair_orders.customers (shop_id, id)
);
CREATE INDEX ix_devices_customer ON repair_orders.devices (shop_id, customer_id);
CREATE INDEX ix_devices_serial ON repair_orders.devices (shop_id, serial_number) WHERE serial_number IS NOT NULL;

CREATE TABLE repair_orders.repair_orders (
  id                       uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id                  uuid          NOT NULL,
  customer_id              uuid          NOT NULL,
  device_id                uuid          NOT NULL,
  original_order_id        uuid,
  technician_id            uuid,
  status                   varchar(20)   NOT NULL DEFAULT 'Received' CHECK (status IN
    ('Received','InDiagnosis','AwaitingApproval','InRepair','ReadyForPickup','Delivered','ReadyForReturn','ReturnedUnrepaired','Abandoned')),
  reported_fault           varchar(1000) NOT NULL,
  accessories              varchar(10)[] NOT NULL DEFAULT '{}' CHECK (accessories <@ ARRAY['Charger','Case','SimCard','MemoryCard']::varchar[]),  -- A4
  diagnosis_fee            numeric(10,2) NOT NULL DEFAULT 0 CHECK (diagnosis_fee >= 0),
  fee_waived_if_approved   boolean       NOT NULL DEFAULT true,
  approved_total           numeric(10,2) NOT NULL DEFAULT 0 CHECK (approved_total >= 0),                -- sum of the approved quotes
  -- US31: copy of the shop terms; if the shop changes them, this order keeps its own
  pickup_days              smallint      NOT NULL CHECK (pickup_days BETWEEN 1 AND 29),
  warranty_days            smallint      NOT NULL CHECK (warranty_days BETWEEN 0 AND 730),
  tracking_code            char(15)      NOT NULL UNIQUE CHECK (tracking_code ~ '^[0-9A-HJKMNP-TV-Z]{4}-[0-9A-HJKMNP-TV-Z]{4}-[0-9A-HJKMNP-TV-Z]{5}$'),
  tracking_code_issued_at  timestamptz   NOT NULL DEFAULT now(),
  tracking_code_expires_at timestamptz,
  return_reason            varchar(25)   CHECK (return_reason IN ('CustomerWithdrew','Irreparable','QuoteRejected','QuoteExpired','RepairNotCompleted')),
  return_notes             varchar(500),
  first_pickup_notice_at   timestamptz,
  pickup_deadline          timestamptz,
  pickup_notices_sent      smallint      NOT NULL DEFAULT 0 CHECK (pickup_notices_sent >= 0),           -- one notice through two channels counts once
  warranty_ends_on         date,
  closed_at                timestamptz,                                                                 -- delivery, return or abandonment
  created_by               uuid          NOT NULL,
  created_at               timestamptz   NOT NULL DEFAULT now(),
  updated_at               timestamptz   NOT NULL DEFAULT now(),                                        -- A3, US16: last update
  row_version              integer       NOT NULL DEFAULT 1,
  UNIQUE (shop_id, id),
  FOREIGN KEY (shop_id, customer_id)       REFERENCES repair_orders.customers (shop_id, id),
  FOREIGN KEY (shop_id, device_id)         REFERENCES repair_orders.devices (shop_id, id),
  FOREIGN KEY (shop_id, original_order_id) REFERENCES repair_orders.repair_orders (shop_id, id),
  CHECK (original_order_id IS NULL OR (original_order_id <> id AND diagnosis_fee = 0)),                 -- US39: a warranty return is not charged for diagnosis
  CHECK (status NOT IN ('ReadyForReturn','ReturnedUnrepaired') OR return_reason IS NOT NULL),           -- the reason is always recorded
  CHECK ((status IN ('Delivered','ReturnedUnrepaired','Abandoned')) = (closed_at IS NOT NULL)),
  CHECK ((status = 'Delivered') = (warranty_ends_on IS NOT NULL)),                                      -- US11: a return without repair gives no warranty
  CHECK (status <> 'Abandoned' OR (pickup_notices_sent >= 2 AND first_pickup_notice_at IS NOT NULL
         AND closed_at >= first_pickup_notice_at + interval '30 days'))                                 -- US25
);
-- US06: a device cannot have two active orders
CREATE UNIQUE INDEX ux_orders_active_device ON repair_orders.repair_orders (shop_id, device_id)
  WHERE status NOT IN ('Delivered','ReturnedUnrepaired','Abandoned');
CREATE INDEX ix_orders_list       ON repair_orders.repair_orders (shop_id, status, created_at DESC);   -- US07
CREATE INDEX ix_orders_customer   ON repair_orders.repair_orders (shop_id, customer_id);
CREATE INDEX ix_orders_device     ON repair_orders.repair_orders (shop_id, device_id);
CREATE INDEX ix_orders_technician ON repair_orders.repair_orders (shop_id, technician_id) WHERE technician_id IS NOT NULL;
CREATE INDEX ix_orders_original   ON repair_orders.repair_orders (shop_id, original_order_id) WHERE original_order_id IS NOT NULL;
CREATE INDEX ix_orders_pickup     ON repair_orders.repair_orders (pickup_deadline) WHERE status IN ('ReadyForPickup','ReadyForReturn'); -- TS19

-- US24, A4 step 2: the intake condition is not modified; it only accepts new notes
CREATE TABLE repair_orders.intake_conditions (
  repair_order_id uuid PRIMARY KEY,
  shop_id         uuid        NOT NULL,
  description     varchar(1000),
  recorded_by     uuid        NOT NULL,
  recorded_at     timestamptz NOT NULL DEFAULT now(),
  UNIQUE (shop_id, repair_order_id),
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES repair_orders.repair_orders (shop_id, id)
);
CREATE TABLE repair_orders.intake_checks (
  repair_order_id uuid        NOT NULL,
  shop_id         uuid        NOT NULL,
  part            varchar(10) NOT NULL CHECK (part IN ('Screen','Housing','Buttons','Camera','Charging')),
  is_damaged      boolean     NOT NULL,
  PRIMARY KEY (repair_order_id, part),
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES repair_orders.intake_conditions (shop_id, repair_order_id)
);
CREATE INDEX ix_intake_checks_order ON repair_orders.intake_checks (shop_id, repair_order_id);
CREATE TABLE repair_orders.intake_photos (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id         uuid         NOT NULL,
  repair_order_id uuid         NOT NULL,
  position        smallint     NOT NULL CHECK (position BETWEEN 1 AND 6),
  file_key        varchar(200) NOT NULL UNIQUE,
  UNIQUE (repair_order_id, position),
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES repair_orders.intake_conditions (shop_id, repair_order_id)
);
CREATE INDEX ix_intake_photos_order ON repair_orders.intake_photos (shop_id, repair_order_id);
CREATE TABLE repair_orders.intake_notes (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id         uuid         NOT NULL,
  repair_order_id uuid         NOT NULL,
  note            varchar(500) NOT NULL,
  recorded_by     uuid         NOT NULL,
  recorded_at     timestamptz  NOT NULL DEFAULT now(),
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES repair_orders.intake_conditions (shop_id, repair_order_id)
);
CREATE INDEX ix_intake_notes_order ON repair_orders.intake_notes (shop_id, repair_order_id);

CREATE TABLE repair_orders.diagnoses (
  repair_order_id  uuid PRIMARY KEY,
  shop_id          uuid          NOT NULL,
  cause            varchar(1000) NOT NULL,
  warranty_covered boolean,
  warranty_reason  varchar(500),
  recorded_by      uuid          NOT NULL,
  recorded_at      timestamptz   NOT NULL DEFAULT now(),
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES repair_orders.repair_orders (shop_id, id),
  CHECK ((warranty_covered IS NULL) = (warranty_reason IS NULL))                                        -- US39: the decision requires a reason
);
CREATE INDEX ix_diagnoses_order ON repair_orders.diagnoses (shop_id, repair_order_id);

-- Order history: status changes and the other facts required by the report (US10, US25, US39)
CREATE TABLE repair_orders.order_history (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  shop_id         uuid        NOT NULL,
  repair_order_id uuid        NOT NULL,
  entry_type      varchar(20) NOT NULL DEFAULT 'StatusChanged' CHECK (entry_type IN
    ('StatusChanged','TechnicianAssigned','TechnicianUnassigned','PickupNoticeSent','WarrantyDenied')),
  from_status     varchar(20),
  to_status       varchar(20),
  reason          varchar(500),
  technician_id   uuid,
  notice_channels varchar(8)[] CHECK (notice_channels <@ ARRAY['Email','WhatsApp','Phone']::varchar[]),  -- channels used by the pickup notice
  actor_type      varchar(8)  NOT NULL CHECK (actor_type IN ('Staff','Customer','System')),
  actor_id        uuid,
  occurred_at     timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES repair_orders.repair_orders (shop_id, id),
  CHECK (actor_type <> 'Staff' OR actor_id IS NOT NULL),
  CHECK (entry_type <> 'WarrantyDenied' OR reason IS NOT NULL),
  CHECK ((entry_type IN ('TechnicianAssigned','TechnicianUnassigned')) = (technician_id IS NOT NULL)),
  -- US25: one notice through two channels is a single entry, and a call always says who made it
  CHECK ((entry_type = 'PickupNoticeSent') = (coalesce(cardinality(notice_channels),0) > 0)),
  CHECK (notice_channels IS NULL OR NOT ('Phone' = ANY(notice_channels)) OR actor_type = 'Staff'),
  -- Figure 9: the only possible transitions
  CHECK (CASE WHEN entry_type='StatusChanged' THEN (coalesce(from_status,'*'), coalesce(to_status,'*')) IN (
    ('*','Received'),('Received','InDiagnosis'),('InDiagnosis','AwaitingApproval'),('AwaitingApproval','InRepair'),
    ('InRepair','AwaitingApproval'),('InRepair','ReadyForPickup'),('ReadyForPickup','Delivered'),('Received','ReadyForReturn'),
    ('InDiagnosis','ReadyForReturn'),('InDiagnosis','InRepair'),('InRepair','ReadyForReturn'),('AwaitingApproval','ReadyForReturn'),
    ('ReadyForReturn','ReturnedUnrepaired'),('ReadyForPickup','Abandoned'),('ReadyForReturn','Abandoned'))
    ELSE num_nonnulls(from_status, to_status)=0 END)
);
CREATE INDEX ix_order_history_order ON repair_orders.order_history (shop_id, repair_order_id, occurred_at);

-- US11: record of who picked up the device and how much was charged
CREATE TABLE repair_orders.handovers (
  repair_order_id uuid PRIMARY KEY,
  shop_id         uuid          NOT NULL,
  kind            varchar(8)    NOT NULL CHECK (kind IN ('Delivery','Return')),
  received_by     varchar(120),                                                                         -- cleared on anonymization (NF05)
  confirmed       boolean       NOT NULL CHECK (confirmed),
  amount_charged  numeric(10,2) NOT NULL CHECK (amount_charged >= 0),
  handed_over_by  uuid          NOT NULL,
  handed_over_at  timestamptz   NOT NULL DEFAULT now(),
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES repair_orders.repair_orders (shop_id, id)
);
CREATE INDEX ix_handovers_order ON repair_orders.handovers (shop_id, repair_order_id);
CREATE FUNCTION repair_orders.protect_handover() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF TG_OP='UPDATE' AND NEW.received_by IS NULL AND (to_jsonb(NEW) - 'received_by') = (to_jsonb(OLD) - 'received_by') THEN RETURN NEW; END IF;
  RAISE EXCEPTION 'The handover record cannot be modified' USING ERRCODE='restrict_violation';
END $$;
CREATE TRIGGER trg_protect_handover BEFORE UPDATE OR DELETE ON repair_orders.handovers FOR EACH ROW EXECUTE FUNCTION repair_orders.protect_handover();

-- The history is a chain without gaps and the order status is always the last one in the history.
-- With the CHECK above, the database rejects any change that is not in figure 9.
CREATE FUNCTION repair_orders.check_history_chain() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE last_status text;
BEGIN
  IF NEW.entry_type <> 'StatusChanged' THEN RETURN NEW; END IF;
  SELECT to_status INTO last_status FROM repair_orders.order_history WHERE repair_order_id=NEW.repair_order_id AND entry_type='StatusChanged' ORDER BY id DESC LIMIT 1;
  IF NEW.from_status IS DISTINCT FROM last_status THEN
    RAISE EXCEPTION 'The history expected to start from %, not from %', last_status, NEW.from_status USING ERRCODE='check_violation'; END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER trg_history_chain BEFORE INSERT ON repair_orders.order_history FOR EACH ROW EXECUTE FUNCTION repair_orders.check_history_chain();
CREATE FUNCTION repair_orders.check_status_recorded() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE current_status text; last_status text; handover text;
BEGIN
  SELECT status INTO current_status FROM repair_orders.repair_orders WHERE id=NEW.id;
  SELECT to_status INTO last_status FROM repair_orders.order_history WHERE repair_order_id=NEW.id AND entry_type='StatusChanged' ORDER BY id DESC LIMIT 1;
  SELECT kind INTO handover FROM repair_orders.handovers WHERE repair_order_id=NEW.id;
  IF current_status IS DISTINCT FROM last_status THEN
    RAISE EXCEPTION 'The order is % but its history ends in %', current_status, last_status USING ERRCODE='check_violation'; END IF;
  IF handover IS DISTINCT FROM (CASE current_status WHEN 'Delivered' THEN 'Delivery' WHEN 'ReturnedUnrepaired' THEN 'Return' END) THEN
    RAISE EXCEPTION 'Status % does not match the handover record', current_status USING ERRCODE='check_violation'; END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_status_recorded AFTER INSERT OR UPDATE OF status ON repair_orders.repair_orders
  DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION repair_orders.check_status_recorded();

-- ---------------------------------------------------------------- quotes
CREATE TABLE quotes.quotes (
  id                     uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id                uuid          NOT NULL,
  repair_order_id        uuid          NOT NULL,   -- repair_orders.repair_orders.id, no FK
  kind                   varchar(10)   NOT NULL DEFAULT 'Main' CHECK (kind IN ('Main','Additional')),
  sequence               smallint      NOT NULL DEFAULT 1,                 -- 1 = main; 2, 3... = additional (US26)
  version                smallint      NOT NULL CHECK (version >= 1),       -- goes up when it replaces the previous one (US29)
  status                 varchar(10)   NOT NULL DEFAULT 'Draft'   CHECK (status IN ('Draft','Pending','Approved','Rejected','Expired','Superseded')),
  findings               varchar(1000) NOT NULL,                           -- what the technician found, as the customer sees it (A6, C3)
  total                  numeric(10,2) NOT NULL DEFAULT 0 CHECK (total >= 0),
  estimated_days         smallint      NOT NULL CHECK (estimated_days > 0),
  warranty_days          smallint      NOT NULL CHECK (warranty_days >= 0),
  warranty_denial_reason varchar(500),              -- US39: the customer sees why the warranty does not cover the fault
  sent_at                timestamptz,               -- validity starts when it is sent; also measures M2
  valid_until            timestamptz,
  closed_at              timestamptz,               -- US29: expired and closed without renewal
  created_by             uuid          NOT NULL,
  created_at             timestamptz   NOT NULL DEFAULT now(),
  row_version            integer       NOT NULL DEFAULT 1,
  UNIQUE (shop_id, id),
  UNIQUE (repair_order_id, sequence, version),
  CHECK ((kind='Main' AND sequence=1) OR (kind='Additional' AND sequence>=2)),
  -- US13: a draft has no validity; once sent it has total, sent date and validity
  CHECK (CASE WHEN status='Draft' THEN num_nonnulls(sent_at, valid_until)=0 ELSE num_nonnulls(sent_at, valid_until)=2 AND total > 0 AND valid_until > sent_at END)
);
-- Only one quote awaiting an answer and one draft per order
CREATE UNIQUE INDEX ux_quotes_pending ON quotes.quotes (repair_order_id) WHERE status='Pending';
CREATE UNIQUE INDEX ux_quotes_draft   ON quotes.quotes (repair_order_id) WHERE status='Draft';
CREATE INDEX ix_quotes_order  ON quotes.quotes (shop_id, repair_order_id);
CREATE INDEX ix_quotes_expiry ON quotes.quotes (valid_until) WHERE status='Pending';                    -- TS19

CREATE TABLE quotes.quote_items (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id     uuid          NOT NULL,
  quote_id    uuid          NOT NULL,
  position    smallint      NOT NULL CHECK (position >= 1),
  kind        varchar(5)    NOT NULL CHECK (kind IN ('Labor','Part')),
  part_type   varchar(12)   CHECK (part_type IN ('Original','Alternative','Used')),
  description varchar(200)  NOT NULL,
  price       numeric(10,2) NOT NULL CHECK (price > 0),                                                 -- US13
  UNIQUE (quote_id, position),
  FOREIGN KEY (shop_id, quote_id) REFERENCES quotes.quotes (shop_id, id),
  CHECK ((kind='Part') = (part_type IS NOT NULL))
);
CREATE INDEX ix_quote_items_quote ON quotes.quote_items (shop_id, quote_id);

-- TS08: single-use link bound to the version. One per channel, to know where the customer answered (US14, ES08)
CREATE TABLE quotes.approval_links (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id      uuid        NOT NULL,
  quote_id     uuid        NOT NULL,
  channel      varchar(8)  NOT NULL CHECK (channel IN ('Email','WhatsApp')),
  issue_number smallint    NOT NULL DEFAULT 1 CHECK (issue_number >= 1),    -- 1 = first sending; the rest are resends (US27, ES11)
  token_hash   bytea       NOT NULL UNIQUE CHECK (octet_length(token_hash)=32),
  expires_at   timestamptz NOT NULL,
  used_at      timestamptz,
  revoked_at   timestamptz,
  created_at   timestamptz NOT NULL DEFAULT now(),
  UNIQUE (shop_id, id),
  UNIQUE (quote_id, issue_number, channel),
  FOREIGN KEY (shop_id, quote_id) REFERENCES quotes.quotes (shop_id, id)
);
-- When a link is resent or used, the others stop working
CREATE UNIQUE INDEX ux_approval_links_live ON quotes.approval_links (quote_id, channel) WHERE used_at IS NULL AND revoked_at IS NULL;
CREATE INDEX ix_approval_links_quote ON quotes.approval_links (shop_id, quote_id);

-- US14, US15, US28, ES08: record of the answer. Only one per quote.
CREATE TABLE quotes.quote_responses (
  quote_id              uuid PRIMARY KEY,
  shop_id               uuid          NOT NULL,
  decision              varchar(8)    NOT NULL CHECK (decision IN ('Approved','Rejected')),
  channel               varchar(8)    NOT NULL CHECK (channel IN ('Email','WhatsApp','InPerson')),
  quote_version         smallint      NOT NULL,
  quote_total           numeric(10,2) NOT NULL,
  accepted_non_original boolean       NOT NULL DEFAULT false,
  approval_link_id      uuid,
  ip_address            inet,
  evidence_type         varchar(14)   CHECK (evidence_type IN ('Signature','SignedDocument')),             -- US28: signature on screen or photo
  evidence_file_key     varchar(200),
  registered_by         uuid,
  answered_at           timestamptz   NOT NULL DEFAULT now(),
  FOREIGN KEY (shop_id, quote_id)         REFERENCES quotes.quotes (shop_id, id),
  FOREIGN KEY (shop_id, approval_link_id) REFERENCES quotes.approval_links (shop_id, id),
  UNIQUE (approval_link_id),
  CHECK (CASE WHEN channel='InPerson'
    THEN num_nonnulls(evidence_type, evidence_file_key, registered_by)=3 AND approval_link_id IS NULL
    ELSE num_nonnulls(approval_link_id, ip_address)=2 AND num_nonnulls(evidence_type, evidence_file_key, registered_by)=0 END)
);
CREATE INDEX ix_quote_responses_quote ON quotes.quote_responses (shop_id, quote_id);
CREATE INDEX ix_quote_responses_link  ON quotes.quote_responses (shop_id, approval_link_id);
-- An answer is accepted only if the quote is pending and valid, and matches what the customer saw
CREATE FUNCTION quotes.check_response() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE q quotes.quotes; l quotes.approval_links;
BEGIN
  SELECT * INTO q FROM quotes.quotes WHERE id=NEW.quote_id FOR UPDATE;
  IF q.status <> 'Pending' OR q.valid_until <= now() THEN RAISE EXCEPTION 'The quote can no longer be answered' USING ERRCODE='check_violation'; END IF;
  IF (NEW.quote_version, NEW.quote_total) IS DISTINCT FROM (q.version, q.total) THEN RAISE EXCEPTION 'The version or the total does not match' USING ERRCODE='check_violation'; END IF;
  IF NEW.decision='Approved' AND NOT NEW.accepted_non_original AND EXISTS (SELECT 1 FROM quotes.quote_items i WHERE i.quote_id=NEW.quote_id AND i.part_type IN ('Alternative','Used')) THEN
    RAISE EXCEPTION 'Non-original parts have not been expressly accepted' USING ERRCODE='check_violation'; END IF;
  IF NEW.approval_link_id IS NOT NULL THEN
    SELECT * INTO l FROM quotes.approval_links WHERE id=NEW.approval_link_id;
    IF l.quote_id <> NEW.quote_id OR l.channel <> NEW.channel OR l.used_at IS NOT NULL OR l.revoked_at IS NOT NULL OR l.expires_at <= now() THEN
      RAISE EXCEPTION 'The link is not valid for this quote' USING ERRCODE='check_violation'; END IF;
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER trg_check_response BEFORE INSERT ON quotes.quote_responses FOR EACH ROW EXECUTE FUNCTION quotes.check_response();

-- An approved or rejected quote always has its record, with the same decision (checked on commit)
CREATE FUNCTION quotes.check_answered() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE st text; d text;
BEGIN
  SELECT status INTO st FROM quotes.quotes WHERE id=(to_jsonb(NEW)->>(CASE TG_TABLE_NAME WHEN 'quotes' THEN 'id' ELSE 'quote_id' END))::uuid;
  SELECT decision INTO d FROM quotes.quote_responses WHERE quote_id=(to_jsonb(NEW)->>(CASE TG_TABLE_NAME WHEN 'quotes' THEN 'id' ELSE 'quote_id' END))::uuid;
  IF d IS DISTINCT FROM (CASE WHEN st IN ('Approved','Rejected') THEN st END) THEN
    RAISE EXCEPTION 'The quote is % and its answer is %', st, d USING ERRCODE='check_violation'; END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_quote_answered    AFTER INSERT OR UPDATE OF status ON quotes.quotes DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION quotes.check_answered();
CREATE CONSTRAINT TRIGGER trg_response_recorded AFTER INSERT ON quotes.quote_responses DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION quotes.check_answered();

-- ES07: a sent quote cannot be altered; to correct it, a new version is sent (US29)
CREATE FUNCTION quotes.protect_answered_quote() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE s text;
BEGIN
  IF TG_TABLE_NAME='quotes' THEN
    IF TG_OP='DELETE' THEN RAISE EXCEPTION 'A quote cannot be deleted' USING ERRCODE='restrict_violation'; END IF;
    -- Figure 10: an expired quote can only become Superseded or be closed without renewal, with nothing else changed
    IF OLD.status='Expired' AND NEW.status IN ('Expired','Superseded')
       AND (to_jsonb(NEW) - '{status,closed_at,row_version}'::text[]) = (to_jsonb(OLD) - '{status,closed_at,row_version}'::text[]) THEN RETURN NEW; END IF;
    IF OLD.status='Draft' AND NEW.status IN ('Draft','Pending') THEN RETURN NEW; END IF;
    -- A sent quote only changes its status: the customer always answers what was shown
    IF OLD.status='Pending' AND NEW.status IN ('Pending','Approved','Rejected','Expired','Superseded')
       AND (to_jsonb(NEW) - '{status,row_version}'::text[]) = (to_jsonb(OLD) - '{status,row_version}'::text[]) THEN RETURN NEW; END IF;
    RAISE EXCEPTION 'A quote in status % does not allow this change', OLD.status USING ERRCODE='restrict_violation';
  END IF;
  SELECT status INTO s FROM quotes.quotes WHERE id=coalesce(NEW.quote_id, OLD.quote_id);
  IF s<>'Draft' THEN RAISE EXCEPTION 'A quote in status % cannot be changed', s USING ERRCODE='restrict_violation'; END IF;
  RETURN coalesce(NEW, OLD);
END $$;
CREATE TRIGGER trg_protect_quote BEFORE UPDATE OR DELETE ON quotes.quotes FOR EACH ROW EXECUTE FUNCTION quotes.protect_answered_quote();
CREATE TRIGGER trg_protect_items BEFORE INSERT OR UPDATE OR DELETE ON quotes.quote_items FOR EACH ROW EXECUTE FUNCTION quotes.protect_answered_quote();

-- US13: the total is always the sum of the items, and no quote is empty (checked on commit)
CREATE FUNCTION quotes.check_quote_total() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE q uuid := CASE WHEN TG_TABLE_NAME='quotes' THEN to_jsonb(NEW)->>'id' ELSE coalesce(to_jsonb(NEW),to_jsonb(OLD))->>'quote_id' END;
        t numeric; items numeric;
BEGIN
  SELECT total INTO t FROM quotes.quotes WHERE id=q;
  SELECT coalesce(sum(price),0) INTO items FROM quotes.quote_items WHERE quote_id=q;
  IF t <> items THEN RAISE EXCEPTION 'Total % is not the sum of the items %', t, items USING ERRCODE='check_violation'; END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER trg_quote_total AFTER INSERT OR UPDATE ON quotes.quotes DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION quotes.check_quote_total();
CREATE CONSTRAINT TRIGGER trg_items_total AFTER INSERT OR UPDATE OR DELETE ON quotes.quote_items DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION quotes.check_quote_total();

-- ---------------------------------------------------------------- tracking
-- Read copy of the order, updated from its events. It has no name, phone or email (US16, TS03).
-- The quote and the shop data are not copied: they are requested from quotes and shops.
CREATE TABLE tracking.tracked_orders (
  repair_order_id    uuid PRIMARY KEY,
  shop_id            uuid          NOT NULL,
  tracking_code      char(15)      NOT NULL UNIQUE,
  code_expires_at    timestamptz,
  device_label       varchar(150)  NOT NULL,
  is_warranty_return boolean       NOT NULL DEFAULT false,
  status             varchar(20)   NOT NULL,
  return_reason      varchar(25),
  amount_due         numeric(10,2) NOT NULL DEFAULT 0,     -- C2: amount to pay on pickup
  pickup_deadline    timestamptz,
  warranty_days      smallint      NOT NULL,
  warranty_ends_on   date,
  received_at        timestamptz   NOT NULL,
  updated_at         timestamptz   NOT NULL,
  UNIQUE (shop_id, repair_order_id)
);
CREATE TABLE tracking.tracked_steps (
  id              bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  shop_id         uuid        NOT NULL,
  repair_order_id uuid        NOT NULL,
  status          varchar(20) NOT NULL,
  occurred_at     timestamptz NOT NULL,
  FOREIGN KEY (shop_id, repair_order_id) REFERENCES tracking.tracked_orders (shop_id, repair_order_id) ON DELETE CASCADE
);
CREATE INDEX ix_tracked_steps_order ON tracking.tracked_steps (shop_id, repair_order_id, occurred_at);

-- ---------------------------------------------------------------- customer_portal
CREATE TABLE customer_portal.customer_accounts (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id           uuid         NOT NULL UNIQUE,      -- iam.users.id, no FK
  email             varchar(254) NOT NULL UNIQUE CHECK (email = lower(email)),
  email_verified_at timestamptz,
  created_at        timestamptz  NOT NULL DEFAULT now()
);
CREATE TABLE customer_portal.email_verifications (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_account_id uuid        NOT NULL REFERENCES customer_portal.customer_accounts ON DELETE CASCADE,
  token_hash          bytea       NOT NULL UNIQUE CHECK (octet_length(token_hash)=32),
  expires_at          timestamptz NOT NULL,
  used_at             timestamptz
);
CREATE INDEX ix_email_verifications_account ON customer_portal.email_verifications (customer_account_id);
-- Orders linked with their code (US36). Those with the verified email are not copied: they are looked up on request (US35),
-- so an email corrected by the shop is reflected at once (US05)
CREATE TABLE customer_portal.linked_orders (
  customer_account_id uuid        NOT NULL REFERENCES customer_portal.customer_accounts ON DELETE CASCADE,
  repair_order_id     uuid        NOT NULL UNIQUE,     -- repair_orders.repair_orders.id, no FK
  linked_at           timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (customer_account_id, repair_order_id)
);
CREATE TABLE customer_portal.link_requests (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_account_id uuid        NOT NULL REFERENCES customer_portal.customer_accounts ON DELETE CASCADE,
  repair_order_id     uuid        NOT NULL,
  code_hash           bytea       NOT NULL CHECK (octet_length(code_hash)=32),  -- keyed HMAC: 6 digits with a plain hash can be guessed
  attempts            smallint    NOT NULL DEFAULT 0 CHECK (attempts BETWEEN 0 AND 5),
  blocked_until       timestamptz,                     -- ES10: 5 failures block the order for 1 hour
  expires_at          timestamptz NOT NULL CHECK (expires_at <= created_at + interval '10 minutes'),   -- US36
  confirmed_at        timestamptz,
  created_at          timestamptz NOT NULL DEFAULT now(),
  CHECK (attempts < 5 OR blocked_until IS NOT NULL)
);
CREATE INDEX ix_link_requests_order ON customer_portal.link_requests (repair_order_id);
CREATE INDEX ix_link_requests_account ON customer_portal.link_requests (customer_account_id);

-- ---------------------------------------------------------------- notifications
-- Outbox (TS07): a row is inserted in the same transaction as the change that causes it.
CREATE TABLE notifications.outbox_messages (
  id                  uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  shop_id             uuid,                            -- null in account notices (verify email, reset password)
  repair_order_id     uuid,                            -- repair_orders.repair_orders.id, no FK
  channel             varchar(8)   NOT NULL CHECK (channel IN ('Email','WhatsApp')),
  template            varchar(60)  NOT NULL,
  recipient           varchar(254),
  language            varchar(6)   NOT NULL DEFAULT 'es-419' CHECK (language IN ('es-419','en-US')),
  payload             jsonb        NOT NULL DEFAULT '{}',
  dedup_key           varchar(200) NOT NULL UNIQUE,    -- TS19: running the job again does not duplicate notices
  status              varchar(9)   NOT NULL DEFAULT 'Pending' CHECK (status IN ('Pending','Sent','Failed','Discarded')), -- Discarded: consent was withdrawn before sending
  attempts            smallint     NOT NULL DEFAULT 0 CHECK (attempts BETWEEN 0 AND 5),
  next_attempt_at     timestamptz  NOT NULL DEFAULT now(),
  provider_message_id varchar(200),
  sent_at             timestamptz,
  created_at          timestamptz  NOT NULL DEFAULT now(),
  CHECK (status <> 'Sent' OR sent_at IS NOT NULL),
  CHECK (status <> 'Pending' OR recipient IS NOT NULL)
);
CREATE INDEX ix_outbox_pending ON notifications.outbox_messages (next_attempt_at) WHERE status='Pending';
CREATE INDEX ix_outbox_order   ON notifications.outbox_messages (shop_id, repair_order_id) WHERE repair_order_id IS NOT NULL;
-- ES13: a webhook event is processed only once
CREATE TABLE notifications.webhook_events (
  event_id    varchar(200) PRIMARY KEY,
  received_at timestamptz  NOT NULL DEFAULT now()
);

-- ---------------------------------------------------------------- audit
CREATE TABLE audit.audit_log (
  id          bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  shop_id     uuid,
  repair_order_id uuid,                                    -- US37: the audit log is queried by order
  actor_type  varchar(8)  NOT NULL CHECK (actor_type IN ('Staff','Customer','Link','System')),
  actor_id    uuid,
  action      varchar(60) NOT NULL,
  entity_type varchar(40) NOT NULL,
  entity_id   uuid        NOT NULL,
  channel     varchar(10) NOT NULL CHECK (channel IN ('Web','Email','WhatsApp','InPerson','System')),
  ip_address  inet,
  data        jsonb       NOT NULL DEFAULT '{}',
  occurred_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_audit_order  ON audit.audit_log (shop_id, repair_order_id, occurred_at) WHERE repair_order_id IS NOT NULL;
CREATE INDEX ix_audit_entity ON audit.audit_log (shop_id, entity_type, entity_id, occurred_at);

-- ---------------------------------------------------------------- Insert-only tables
CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON audit.audit_log                   FOR EACH ROW EXECUTE FUNCTION shared.reject_change();
CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON repair_orders.order_history       FOR EACH ROW EXECUTE FUNCTION shared.reject_change();
CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON repair_orders.intake_conditions   FOR EACH ROW EXECUTE FUNCTION shared.reject_change();
CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON repair_orders.intake_checks       FOR EACH ROW EXECUTE FUNCTION shared.reject_change();
CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON repair_orders.intake_photos       FOR EACH ROW EXECUTE FUNCTION shared.reject_change();
CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON repair_orders.intake_notes        FOR EACH ROW EXECUTE FUNCTION shared.reject_change();
CREATE TRIGGER trg_append_only BEFORE UPDATE OR DELETE ON quotes.quote_responses            FOR EACH ROW EXECUTE FUNCTION shared.reject_change();

-- ---------------------------------------------------------------- Permissions and RLS
GRANT USAGE ON SCHEMA iam, shops, repair_orders, quotes, tracking, customer_portal, notifications, audit, shared TO fixtrack_api, fixtrack_jobs;
-- No story deletes data. The only exception is the items of a draft, and the trigger protects the others
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA iam, shops, repair_orders, quotes, tracking, customer_portal, notifications TO fixtrack_api, fixtrack_jobs;
GRANT DELETE ON quotes.quote_items TO fixtrack_api;
GRANT DELETE ON iam.refresh_tokens, iam.sessions, iam.password_reset_tokens, customer_portal.email_verifications, customer_portal.link_requests, notifications.webhook_events TO fixtrack_jobs;
REVOKE UPDATE ON repair_orders.order_history, repair_orders.intake_conditions, repair_orders.intake_checks, repair_orders.intake_photos, repair_orders.intake_notes, quotes.quote_responses FROM fixtrack_api, fixtrack_jobs;
GRANT SELECT, INSERT ON audit.audit_log TO fixtrack_api, fixtrack_jobs;                                 -- NF07: insert only

DO $$
DECLARE t record; own text;
BEGIN
  FOR t IN SELECT n.nspname s, c.relname n, EXISTS (SELECT 1 FROM pg_attribute a WHERE a.attrelid=c.oid AND a.attname='shop_id') has_shop
           FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
           WHERE c.relkind='r' AND n.nspname IN ('iam','shops','repair_orders','quotes','tracking','customer_portal','notifications','audit') AND c.relname <> 'webhook_events' LOOP
    own := CASE
      WHEN t.has_shop                              THEN 'shop_id = shared.current_shop_id()'
      WHEN t.n = 'shops'                           THEN 'id = shared.current_shop_id()'
      WHEN t.n = 'customer_accounts'               THEN 'user_id = shared.current_customer_user_id()'
      WHEN t.s = 'customer_portal'                 THEN 'customer_account_id IN (SELECT id FROM customer_portal.customer_accounts)'
      WHEN t.n IN ('sessions','password_reset_tokens') THEN 'user_id IN (SELECT id FROM iam.users)'
      WHEN t.n = 'refresh_tokens'                  THEN 'session_id IN (SELECT id FROM iam.sessions)' END;
    IF own IS NULL THEN RAISE EXCEPTION 'Table %.% has no policy', t.s, t.n; END IF;
    EXECUTE format('ALTER TABLE %I.%I ENABLE ROW LEVEL SECURITY', t.s, t.n);
    EXECUTE format('ALTER TABLE %I.%I FORCE ROW LEVEL SECURITY', t.s, t.n);
    EXECUTE format('CREATE POLICY own_rows ON %I.%I TO fixtrack_api USING (%s) WITH CHECK (%s)', t.s, t.n, own, own);
    EXECUTE format('CREATE POLICY jobs_all ON %I.%I TO fixtrack_jobs USING (true) WITH CHECK (true)', t.s, t.n);
  END LOOP;
END $$;
-- Customers do not belong to a shop: each one sees only their own user
CREATE POLICY own_customer_user ON iam.users TO fixtrack_api
  USING (kind='Customer' AND id = shared.current_customer_user_id()) WITH CHECK (kind='Customer' AND id = shared.current_customer_user_id());

-- ---------------------------------------------------------------- Entry functions
-- Requests that arrive before the shop is known. Each function looks up an exact key and returns the minimum;
-- there is no other way to read data of a shop without setting app.shop_id first.
-- They belong to fixtrack_gate, which can only read these columns: an error in a function would expose nothing else.
GRANT USAGE ON SCHEMA iam, shops, repair_orders, quotes, tracking, customer_portal, shared TO fixtrack_gate;
GRANT SELECT (id, kind, shop_id, role, email, password_hash, language, failed_attempts, next_attempt_at, must_reset_password, is_active) ON iam.users TO fixtrack_gate;
GRANT SELECT (id, shop_id, email, role, token_hash, expires_at, accepted_at, revoked_at) ON iam.staff_invitations TO fixtrack_gate;
GRANT SELECT ON iam.sessions, iam.refresh_tokens, iam.password_reset_tokens TO fixtrack_gate;
GRANT SELECT (id, name, slug, district, address, contact_phone, whatsapp_phone, opening_hours, logo_file_key, warranty_days, is_active) ON shops.shops TO fixtrack_gate;
GRANT SELECT (id, shop_id, quote_id, channel, token_hash, expires_at, used_at, revoked_at) ON quotes.approval_links TO fixtrack_gate;
GRANT SELECT ON tracking.tracked_orders TO fixtrack_gate;
GRANT SELECT (id, user_id, email, email_verified_at) ON customer_portal.customer_accounts TO fixtrack_gate;
GRANT SELECT (id, shop_id, email) ON repair_orders.customers TO fixtrack_gate;
GRANT SELECT (id, shop_id, customer_id) ON repair_orders.repair_orders TO fixtrack_gate;
GRANT SELECT ON customer_portal.linked_orders TO fixtrack_gate;
GRANT SELECT (repair_order_id, blocked_until) ON customer_portal.link_requests TO fixtrack_gate;
DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['iam.users','iam.staff_invitations','iam.sessions','iam.refresh_tokens','iam.password_reset_tokens','shops.shops','quotes.approval_links','tracking.tracked_orders','repair_orders.customers','repair_orders.repair_orders',
    'customer_portal.customer_accounts','customer_portal.linked_orders','customer_portal.link_requests'] LOOP
    EXECUTE format('CREATE POLICY gate_read ON %s FOR SELECT TO fixtrack_gate USING (true)', t);
  END LOOP;
END $$;
GRANT CREATE ON SCHEMA iam, shops, repair_orders, quotes, tracking, customer_portal TO fixtrack_gate;
SET ROLE fixtrack_gate;

CREATE FUNCTION iam.find_for_sign_in(p_kind text, p_email text)
RETURNS TABLE (id uuid, shop_id uuid, role varchar, password_hash varchar, language varchar, failed_attempts smallint, next_attempt_at timestamptz, must_reset_password boolean)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT u.id, u.shop_id, u.role, u.password_hash, u.language, u.failed_attempts, u.next_attempt_at, u.must_reset_password FROM iam.users u WHERE u.kind=p_kind AND u.email=lower(p_email) AND u.is_active $$;

CREATE FUNCTION iam.find_invitation(p_token_hash bytea)
RETURNS TABLE (id uuid, shop_id uuid, email varchar, role varchar) LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT i.id, i.shop_id, i.email, i.role FROM iam.staff_invitations i WHERE i.token_hash=p_token_hash AND i.accepted_at IS NULL AND i.revoked_at IS NULL AND i.expires_at > now() $$;

-- Also returns used tokens: a used one is the signal to revoke the session
CREATE FUNCTION iam.find_refresh_token(p_token_hash bytea)
RETURNS TABLE (session_id uuid, user_id uuid, kind varchar, shop_id uuid, already_used boolean, is_valid boolean) LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT s.id, u.id, u.kind, u.shop_id, t.used_at IS NOT NULL, t.used_at IS NULL AND t.expires_at > now() AND s.revoked_at IS NULL AND s.expires_at > now() AND u.is_active
   FROM iam.refresh_tokens t JOIN iam.sessions s ON s.id=t.session_id JOIN iam.users u ON u.id=s.user_id WHERE t.token_hash=p_token_hash $$;

CREATE FUNCTION iam.find_password_reset(p_token_hash bytea)
RETURNS TABLE (id uuid, user_id uuid, kind varchar, shop_id uuid) LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT r.id, u.id, u.kind, u.shop_id FROM iam.password_reset_tokens r JOIN iam.users u ON u.id=r.user_id WHERE r.token_hash=p_token_hash AND r.used_at IS NULL AND r.expires_at > now() AND u.is_active $$;

CREATE FUNCTION shops.find_public_profile(p_slug text)                                                  -- TS11, US32
RETURNS TABLE (id uuid, name varchar, slug varchar, district varchar, address varchar, contact_phone varchar, whatsapp_phone varchar, opening_hours jsonb, logo_file_key varchar, warranty_days smallint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT s.id, s.name, s.slug, s.district, s.address, s.contact_phone, s.whatsapp_phone, s.opening_hours, s.logo_file_key, s.warranty_days FROM shops.shops s WHERE s.slug=p_slug AND s.is_active $$;

CREATE FUNCTION shops.find_public_profiles(p_ids uuid[])                                                -- C2 and customer repairs: also when the shop has been deactivated
RETURNS TABLE (id uuid, name varchar, slug varchar, district varchar, address varchar, contact_phone varchar, whatsapp_phone varchar, opening_hours jsonb, logo_file_key varchar)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT s.id, s.name, s.slug, s.district, s.address, s.contact_phone, s.whatsapp_phone, s.opening_hours, s.logo_file_key FROM shops.shops s WHERE s.id = ANY(p_ids) $$;

CREATE FUNCTION tracking.find_by_code(p_code text)                                                      -- TS03
RETURNS SETOF tracking.tracked_orders LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT t.* FROM tracking.tracked_orders t WHERE t.tracking_code=upper(p_code) AND (t.code_expires_at IS NULL OR t.code_expires_at > now()) $$;

CREATE FUNCTION tracking.find_for_customer(p_orders uuid[])                                             -- TS20
RETURNS SETOF tracking.tracked_orders LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT t.* FROM tracking.tracked_orders t WHERE t.repair_order_id = ANY(p_orders)
   AND EXISTS (SELECT 1 FROM customer_portal.customer_accounts a WHERE a.user_id=shared.current_customer_user_id() AND a.email_verified_at IS NOT NULL
     AND (EXISTS (SELECT 1 FROM customer_portal.linked_orders l WHERE l.customer_account_id=a.id AND l.repair_order_id=t.repair_order_id)
       OR EXISTS (SELECT 1 FROM repair_orders.repair_orders o JOIN repair_orders.customers c ON c.id=o.customer_id AND c.shop_id=o.shop_id WHERE o.id=t.repair_order_id AND c.email=a.email))) $$;

CREATE FUNCTION repair_orders.find_orders_by_email(p_email text)                                        -- US35: returns only identifiers
RETURNS SETOF uuid LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT o.id FROM repair_orders.repair_orders o JOIN repair_orders.customers c ON c.id=o.customer_id AND c.shop_id=o.shop_id WHERE c.email=lower(p_email) $$;

-- Also returns expired or used links: C3 shows that quote as read-only. Answering requires is_usable (TS08: 410)
CREATE FUNCTION quotes.resolve_approval_link(p_token_hash bytea)
RETURNS TABLE (link_id uuid, shop_id uuid, quote_id uuid, channel varchar, is_usable boolean) LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT l.id, l.shop_id, l.quote_id, l.channel, l.used_at IS NULL AND l.revoked_at IS NULL AND l.expires_at > now() FROM quotes.approval_links l WHERE l.token_hash=p_token_hash $$;

CREATE FUNCTION customer_portal.link_blocked_until(p_order uuid)                                        -- ES10: the block belongs to the order, whichever account tries
RETURNS timestamptz LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS
$$ SELECT max(r.blocked_until) FROM customer_portal.link_requests r WHERE r.repair_order_id=p_order AND r.blocked_until > now() $$;

REVOKE EXECUTE ON FUNCTION iam.find_for_sign_in, iam.find_invitation, iam.find_refresh_token, iam.find_password_reset, shops.find_public_profile, shops.find_public_profiles,
  repair_orders.find_orders_by_email, tracking.find_by_code, tracking.find_for_customer, quotes.resolve_approval_link, customer_portal.link_blocked_until FROM PUBLIC;
GRANT EXECUTE ON FUNCTION iam.find_for_sign_in, iam.find_invitation, iam.find_refresh_token, iam.find_password_reset, shops.find_public_profile, shops.find_public_profiles,
  repair_orders.find_orders_by_email, tracking.find_by_code, tracking.find_for_customer, quotes.resolve_approval_link, customer_portal.link_blocked_until TO fixtrack_api;
SET ROLE fixtrack_owner;
REVOKE CREATE ON SCHEMA iam, shops, repair_orders, quotes, tracking, customer_portal FROM fixtrack_gate;

RESET ROLE;
COMMIT;
