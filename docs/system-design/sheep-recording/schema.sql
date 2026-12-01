-- Proposed physical model for the farmer app and the ESP32 weighing workflow.
-- Apply to an empty PostgreSQL schema. Base tables stay private to the backend.
BEGIN;
CREATE EXTENSION IF NOT EXISTS btree_gist;
CREATE SCHEMA sheep_recording;
SET LOCAL search_path = sheep_recording, public;

CREATE TABLE farms (
    farm_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    name text NOT NULL,
    time_zone text NOT NULL -- IANA name selected from pg_timezone_names
);

CREATE TABLE farm_members (
    member_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    farm_id uuid NOT NULL REFERENCES farms,
    account_id uuid NOT NULL, -- verified external authentication subject
    enabled boolean NOT NULL DEFAULT true,
    UNIQUE (farm_id, account_id)
);

CREATE TABLE sheep (
    sheep_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    farm_id uuid NOT NULL REFERENCES farms,
    display_name text NOT NULL,
    identifying_marks text,
    breed text,
    sex text CHECK (sex IN ('female', 'male')),
    birth_date date,
    birth_precision text NOT NULL DEFAULT 'unknown'
        CHECK (birth_precision IN ('unknown', 'estimated', 'exact')),
    CHECK ((birth_date IS NULL) = (birth_precision = 'unknown'))
);

-- A client allocates an entry ID once per save action (including retries).
CREATE TABLE health_records (
    entry_id uuid PRIMARY KEY,
    sheep_id uuid NOT NULL REFERENCES sheep,
    recorded_by uuid NOT NULL REFERENCES farm_members,
    event_date date NOT NULL,
    recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    kind text NOT NULL CHECK (kind IN ('observation', 'vaccination', 'medication', 'care')),
    detail text NOT NULL CHECK (btrim(detail) <> ''), -- finding, product name or procedure
    amount numeric,
    unit text,
    lot_number text,
    practitioner text,
    reason_or_result text,
    notes text,
    CHECK ((amount IS NULL) = (unit IS NULL)),
    CHECK (amount > 0 AND amount < 'Infinity'::numeric AND btrim(unit) <> ''),
    CHECK (amount IS NULL OR kind IN ('vaccination', 'medication'))
);

CREATE TABLE feed_records (
    entry_id uuid PRIMARY KEY,
    sheep_id uuid NOT NULL REFERENCES sheep,
    recorded_by uuid NOT NULL REFERENCES farm_members,
    event_date date NOT NULL,
    recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    feed_name text NOT NULL CHECK (btrim(feed_name) <> ''),
    amount numeric CHECK (amount > 0 AND amount < 'Infinity'::numeric),
    unit text CHECK (unit IN ('kg', 'g', 'liter', 'porsi')),
    notes text,
    CHECK ((amount IS NULL) = (unit IS NULL))
);

CREATE TABLE reproduction_records (
    entry_id uuid PRIMARY KEY,
    dam_id uuid NOT NULL REFERENCES sheep,
    recorded_by uuid NOT NULL REFERENCES farm_members,
    event_date date NOT NULL,
    recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    kind text NOT NULL CHECK (kind IN ('mating', 'pregnancy_check', 'birth')),
    sire_id uuid REFERENCES sheep,
    mating_method text,
    pregnancy_result text CHECK (pregnancy_result IN ('positive', 'negative', 'uncertain')),
    total_born integer CHECK (total_born >= 1),
    born_alive integer CHECK (born_alive BETWEEN 0 AND total_born),
    notes text,
    CHECK (sire_id <> dam_id),
    CHECK (kind = 'mating' OR (sire_id IS NULL AND mating_method IS NULL)),
    CHECK ((kind = 'pregnancy_check') = (pregnancy_result IS NOT NULL)),
    CHECK ((kind = 'birth') = (total_born IS NOT NULL)),
    CHECK (kind = 'birth' OR born_alive IS NULL)
);

CREATE TABLE scales (
    scale_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    farm_id uuid NOT NULL REFERENCES farms,
    device_code text NOT NULL UNIQUE,
    enabled boolean NOT NULL DEFAULT true
);

CREATE TABLE tag_assignments (
    assignment_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    sheep_id uuid NOT NULL REFERENCES sheep,
    tag_code text NOT NULL CHECK (btrim(tag_code) <> '' AND tag_code = btrim(tag_code)),
    starts_at timestamptz NOT NULL,
    ends_at timestamptz,
    assigned_by uuid NOT NULL REFERENCES farm_members,
    removed_by uuid REFERENCES farm_members,
    CHECK ((ends_at IS NULL) = (removed_by IS NULL)),
    CHECK (ends_at > starts_at),
    EXCLUDE USING gist (tag_code WITH =, tstzrange(starts_at, ends_at, '[)') WITH &&),
    EXCLUDE USING gist (sheep_id WITH =, tstzrange(starts_at, ends_at, '[)') WITH &&)
);

CREATE TABLE scan_requests (
    request_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    sheep_id uuid NOT NULL REFERENCES sheep,
    scale_id uuid NOT NULL REFERENCES scales,
    requested_by uuid NOT NULL REFERENCES farm_members,
    expected_assignment_id uuid REFERENCES tag_assignments, -- null for first tag
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    state text NOT NULL DEFAULT 'waiting'
        CHECK (state IN ('waiting', 'ready', 'busy', 'scanned', 'cancelled', 'expired', 'saved')),
    ready_at timestamptz,
    scanned_at timestamptz,
    scanned_tag text,
    saved_assignment_id uuid UNIQUE REFERENCES tag_assignments,
    CHECK (expires_at > created_at),
    CHECK (ready_at >= created_at AND ready_at < expires_at),
    CHECK (scanned_at >= ready_at AND scanned_at < expires_at),
    CHECK (state NOT IN ('ready','scanned','saved') OR ready_at IS NOT NULL),
    CHECK ((scanned_at IS NULL) = (scanned_tag IS NULL)),
    CHECK (scanned_at IS NULL OR (ready_at IS NOT NULL AND btrim(scanned_tag) <> '')),
    CHECK (state NOT IN ('scanned','saved') OR scanned_at IS NOT NULL),
    CHECK ((state = 'saved') = (saved_assignment_id IS NOT NULL))
);

CREATE TABLE weighing_batches (
    batch_id uuid PRIMARY KEY,
    scale_id uuid NOT NULL REFERENCES scales,
    opened_at timestamptz NOT NULL
);

-- Stable ESP32 pass ID; the batch groups many one-sheep attempts.
-- A committed header serves as the durable receipt once all deferred checks pass.
CREATE TABLE weighing_passes (
    pass_id uuid PRIMARY KEY,
    batch_id uuid NOT NULL REFERENCES weighing_batches,
    original_tag text NOT NULL CHECK (btrim(original_tag) <> '' AND original_tag = btrim(original_tag)),
    measured_at timestamptz NOT NULL,
    clock_status text NOT NULL CHECK (clock_status IN ('trusted', 'uncertain', 'unknown')),
    first_sample_no integer NOT NULL CHECK (first_sample_no >= 0),
    last_sample_no integer NOT NULL CHECK (last_sample_no >= first_sample_no),
    window_start_no integer NOT NULL,
    window_end_no integer NOT NULL,
    local_weight_kg numeric NOT NULL CHECK (local_weight_kg > 0 AND local_weight_kg < 'Infinity'::numeric),
    rule_version text NOT NULL,
    contract_version text NOT NULL,
    raw_unit text NOT NULL CHECK (btrim(raw_unit) <> ''),
    payload_digest bytea NOT NULL CHECK (octet_length(payload_digest) = 32),
    receipt_id uuid UNIQUE NOT NULL DEFAULT gen_random_uuid(),
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK (first_sample_no <= window_start_no AND window_start_no <= window_end_no
           AND window_end_no <= last_sample_no)
);

CREATE TABLE weighing_samples (
    pass_id uuid NOT NULL REFERENCES weighing_passes,
    sample_no integer NOT NULL CHECK (sample_no >= 0),
    sampled_at timestamptz NOT NULL,
    raw_value numeric NOT NULL CHECK (raw_value > '-Infinity'::numeric AND raw_value < 'Infinity'::numeric),
    PRIMARY KEY (pass_id, sample_no)
);

CREATE TABLE pass_decisions (
    pass_id uuid PRIMARY KEY REFERENCES weighing_passes,
    assignment_id uuid REFERENCES tag_assignments,
    outcome text NOT NULL CHECK (outcome IN ('official', 'ended_assignment', 'no_assignment',
                                            'ambiguous_assignment', 'untrusted_clock')),
    decided_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    CHECK ((assignment_id IS NOT NULL) = (outcome IN ('official', 'ended_assignment')))
);

CREATE TABLE upload_conflicts (
    conflict_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    pass_id uuid NOT NULL REFERENCES weighing_passes,
    sending_scale_id uuid NOT NULL REFERENCES scales,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    conflicting_digest bytea NOT NULL CHECK (octet_length(conflicting_digest) = 32),
    submitted_evidence jsonb NOT NULL,
    UNIQUE (pass_id, sending_scale_id, conflicting_digest)
);

-- Field evidence can exist for a failed attempt that never reached the server.
CREATE TABLE trial_observations (
    observation_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    scale_id uuid NOT NULL REFERENCES scales,
    pass_id uuid REFERENCES weighing_passes,
    observer_id uuid NOT NULL REFERENCES farm_members,
    observed_at timestamptz NOT NULL,
    local_attempt_ref text,
    local_outcome text NOT NULL CHECK (local_outcome IN ('accepted','rejected','timeout','storage_failure')),
    fully_on_platform boolean,
    warning_count integer CHECK (warning_count >= 0),
    reference_kg numeric CHECK (reference_kg > 0 AND reference_kg < 'Infinity'::numeric),
    evidence_ref text, -- test log / raw local recording, including failed attempts
    notes text
);

-- Each reviewed row applies to one farm, optional breed/sex, and an inclusive age band.
CREATE TABLE age_references (
    reference_id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    farm_id uuid NOT NULL REFERENCES farms,
    breed text,
    sex text CHECK (sex IN ('female', 'male')),
    min_age_days integer NOT NULL CHECK (min_age_days >= 0),
    max_age_days integer NOT NULL CHECK (max_age_days >= min_age_days),
    lower_kg numeric NOT NULL CHECK (lower_kg > 0 AND lower_kg < 'Infinity'::numeric),
    source text NOT NULL CHECK (btrim(source) <> ''),
    version text NOT NULL,
    reviewed_at timestamptz NOT NULL,
    enabled boolean NOT NULL DEFAULT false
);

CREATE INDEX health_history_idx ON health_records (sheep_id, event_date DESC, recorded_at DESC);
CREATE INDEX feed_history_idx ON feed_records (sheep_id, event_date DESC, recorded_at DESC);
CREATE INDEX reproduction_history_idx ON reproduction_records (dam_id, event_date DESC, recorded_at DESC);
CREATE INDEX scan_poll_idx ON scan_requests (scale_id, expires_at) WHERE state IN ('waiting', 'ready');
CREATE INDEX official_assignment_idx ON pass_decisions (assignment_id) WHERE outcome = 'official';

-- All tag edits and reconciliation serialize on the farm row. At READ COMMITTED
-- the query after locking sees the preceding transaction's committed changes.
CREATE FUNCTION lock_assignment_farm() RETURNS trigger
LANGUAGE plpgsql SET search_path = sheep_recording, pg_catalog AS $$
BEGIN
    PERFORM 1 FROM farms f JOIN sheep s USING (farm_id)
      WHERE s.sheep_id = NEW.sheep_id FOR NO KEY UPDATE OF f;
    IF TG_OP = 'UPDATE' AND (OLD.ends_at IS NOT NULL OR NEW.ends_at IS NULL OR
       (NEW.assignment_id, NEW.sheep_id, NEW.tag_code, NEW.starts_at, NEW.assigned_by)
       IS DISTINCT FROM
       (OLD.assignment_id, OLD.sheep_id, OLD.tag_code, OLD.starts_at, OLD.assigned_by)) THEN
        RAISE EXCEPTION 'An assignment may only be closed once';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER assignment_lock BEFORE INSERT OR UPDATE ON tag_assignments
    FOR EACH ROW EXECUTE FUNCTION lock_assignment_farm();

CREATE FUNCTION decide_complete_pass() RETURNS trigger
LANGUAGE plpgsql SET search_path = sheep_recording, pg_catalog AS $$
DECLARE
    source_farm uuid;
    matched tag_assignments%ROWTYPE;
    reason text;
    samples bigint;
    first_no integer;
    last_no integer;
BEGIN
    SELECT count(*), min(sample_no), max(sample_no) INTO samples, first_no, last_no
      FROM weighing_samples WHERE pass_id = NEW.pass_id;
    IF samples <> NEW.last_sample_no::bigint - NEW.first_sample_no + 1
       OR first_no <> NEW.first_sample_no OR last_no <> NEW.last_sample_no THEN
        RAISE EXCEPTION 'Incomplete or out-of-range samples for pass %', NEW.pass_id;
    END IF;
    SELECT f.farm_id INTO STRICT source_farm FROM farms f JOIN scales s USING (farm_id)
      JOIN weighing_batches b USING (scale_id) WHERE b.batch_id = NEW.batch_id
      FOR NO KEY UPDATE OF f;
    IF NEW.clock_status <> 'trusted' THEN
        reason := 'untrusted_clock';
    ELSE
        BEGIN
            SELECT t.* INTO STRICT matched FROM tag_assignments t JOIN sheep s USING (sheep_id)
              WHERE s.farm_id = source_farm AND t.tag_code = NEW.original_tag
                AND tstzrange(t.starts_at, t.ends_at, '[)') @> NEW.measured_at;
            reason := CASE WHEN matched.ends_at IS NULL THEN 'official' ELSE 'ended_assignment' END;
        EXCEPTION
            WHEN no_data_found THEN reason := 'no_assignment';
            WHEN too_many_rows THEN reason := 'ambiguous_assignment';
        END;
    END IF;
    INSERT INTO pass_decisions (pass_id, assignment_id, outcome)
    VALUES (NEW.pass_id, CASE WHEN reason IN ('official','ended_assignment') THEN matched.assignment_id END, reason);
    RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER complete_pass AFTER INSERT ON weighing_passes
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION decide_complete_pass();

-- The ingestion writer inserts samples only in the transaction creating the pass.
CREATE FUNCTION check_sample_open() RETURNS trigger
LANGUAGE plpgsql SET search_path = sheep_recording, pg_catalog AS $$
BEGIN
    IF EXISTS (SELECT FROM pass_decisions WHERE pass_id = NEW.pass_id) THEN
        RAISE EXCEPTION 'Pass already sealed';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER sample_seal BEFORE INSERT ON weighing_samples
    FOR EACH ROW EXECUTE FUNCTION check_sample_open();

-- Internal storage interface. The authenticated device identity comes from the
-- service. The JSON keys below are illustrative, independent of wire encoding.
CREATE FUNCTION store_pass(source_scale_id uuid, evidence jsonb)
RETURNS TABLE (storage_state text, durable_receipt uuid)
LANGUAGE plpgsql SET search_path = sheep_recording, pg_catalog AS $$
DECLARE
    p weighing_passes%ROWTYPE;
    saved weighing_passes%ROWTYPE;
    canonical jsonb;
    digest bytea;
BEGIN
    SELECT * INTO p FROM jsonb_populate_record(NULL::weighing_passes, evidence);
    IF NOT EXISTS (SELECT FROM weighing_batches b JOIN scales s USING (scale_id)
                   WHERE b.batch_id = p.batch_id AND s.scale_id = source_scale_id AND s.enabled) THEN
        RAISE EXCEPTION 'Unknown batch or unavailable scale';
    END IF;
    IF jsonb_typeof(evidence->'samples') IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION 'Expected an array of numbered samples';
    END IF;
    -- Remove identical repetitions. Divergent samples at the same position
    -- remain distinct and the composite sample key rejects the entire new pass.
    SELECT jsonb_set(evidence, '{samples}', coalesce(jsonb_agg(v ORDER BY
           (v->>'sample_no')::integer, v), '[]'::jsonb)) INTO canonical
      FROM (SELECT DISTINCT value AS v FROM jsonb_array_elements(evidence->'samples')) ordered;
    digest := sha256(convert_to(canonical::text, 'UTF8'));
    -- Serialize even when there is no pass row yet; collisions merely serialize extra work.
    PERFORM pg_advisory_xact_lock(hashtextextended(p.pass_id::text, 0));
    SELECT * INTO saved FROM weighing_passes WHERE pass_id = p.pass_id;
    IF FOUND THEN
        IF saved.payload_digest = digest THEN
            RETURN QUERY SELECT 'stored'::text, saved.receipt_id;
        ELSE
            INSERT INTO upload_conflicts (pass_id, sending_scale_id, conflicting_digest, submitted_evidence)
            VALUES (p.pass_id, source_scale_id, digest, evidence) ON CONFLICT DO NOTHING;
            RETURN QUERY SELECT 'conflict'::text, NULL::uuid;
        END IF;
        RETURN;
    END IF;
    INSERT INTO weighing_passes (pass_id, batch_id, original_tag, measured_at, clock_status,
        first_sample_no, last_sample_no, window_start_no, window_end_no, local_weight_kg,
        rule_version, contract_version, raw_unit, payload_digest)
    VALUES (p.pass_id, p.batch_id, p.original_tag, p.measured_at, p.clock_status,
        p.first_sample_no, p.last_sample_no, p.window_start_no, p.window_end_no, p.local_weight_kg,
        p.rule_version, p.contract_version, p.raw_unit, digest) RETURNING receipt_id INTO saved.receipt_id;
    INSERT INTO weighing_samples (pass_id, sample_no, sampled_at, raw_value)
    SELECT p.pass_id, s.sample_no, s.sampled_at, s.raw_value
      FROM jsonb_to_recordset(canonical->'samples') AS s(sample_no integer, sampled_at timestamptz, raw_value numeric);
    RETURN QUERY SELECT 'stored'::text, saved.receipt_id;
END $$;

CREATE VIEW official_weights AS
SELECT t.sheep_id, p.pass_id, t.assignment_id, p.measured_at, p.local_weight_kg AS weight_kg
FROM pass_decisions d JOIN weighing_passes p USING (pass_id)
JOIN tag_assignments t USING (assignment_id) WHERE d.outcome = 'official';

CREATE VIEW weight_trends AS
SELECT s.sheep_id, pair.previous_at, pair.latest_at, pair.previous_kg, pair.latest_kg,
       round(100 * (pair.latest_kg - pair.previous_kg) / nullif(pair.previous_kg, 0), 1) AS change_pct,
       round(1000 * (pair.latest_kg - pair.previous_kg) /
             nullif((pair.latest_at AT TIME ZONE f.time_zone)::date -
                    (pair.previous_at AT TIME ZONE f.time_zone)::date, 0)) AS daily_gain_g
FROM sheep s JOIN farms f USING (farm_id)
LEFT JOIN LATERAL (
    SELECT w.measured_at AS latest_at, w.weight_kg AS latest_kg,
           lead(w.measured_at) OVER by_time AS previous_at,
           lead(w.weight_kg) OVER by_time AS previous_kg
    FROM official_weights w WHERE w.sheep_id = s.sheep_id
    WINDOW by_time AS (ORDER BY w.measured_at DESC, w.pass_id DESC)
    ORDER BY w.measured_at DESC, w.pass_id DESC LIMIT 1
) pair ON true;

CREATE VIEW age_weight_assessments AS
SELECT s.sheep_id, w.latest_at, w.latest_kg, age.days AS age_days,
       ref.reference_id, ref.lower_kg, ref.source, ref.version,
       CASE WHEN w.latest_at IS NULL THEN 'no_official_weight'
            WHEN s.birth_precision <> 'exact' THEN 'birth_date_uncertain'
            WHEN age.days < 0 THEN 'measurement_before_birth'
            WHEN ref.matches = 0 THEN 'no_reviewed_reference'
            WHEN ref.matches > 1 THEN 'ambiguous_reference'
            WHEN w.latest_kg < ref.lower_kg THEN 'below_reference'
            ELSE 'at_or_above_reference' END AS assessment
FROM sheep s JOIN farms f USING (farm_id) JOIN weight_trends w USING (sheep_id)
CROSS JOIN LATERAL (SELECT (w.latest_at AT TIME ZONE f.time_zone)::date - s.birth_date AS days) age
CROSS JOIN LATERAL (
    SELECT count(*) AS matches,
           CASE WHEN count(*) = 1 THEN (array_agg(r.reference_id))[1] END AS reference_id,
           CASE WHEN count(*) = 1 THEN min(r.lower_kg) END AS lower_kg,
           CASE WHEN count(*) = 1 THEN min(r.source) END AS source,
           CASE WHEN count(*) = 1 THEN min(r.version) END AS version
    FROM age_references r WHERE r.farm_id = s.farm_id AND r.enabled AND s.birth_precision = 'exact'
      AND (r.breed IS NULL OR r.breed = s.breed) AND (r.sex IS NULL OR r.sex = s.sex)
      AND age.days BETWEEN r.min_age_days AND r.max_age_days
) ref;
COMMIT;
