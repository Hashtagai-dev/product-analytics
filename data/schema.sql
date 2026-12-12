-- product-analytics: PostgreSQL 16 reference schema (metadata, persons, flags; plus a small-scale events table).
CREATE EXTENSION IF NOT EXISTS citext;

CREATE OR REPLACE FUNCTION gen_uuid_v7() RETURNS uuid AS $$
  SELECT encode(set_bit(set_bit(overlay(uuid_send(gen_random_uuid()) PLACING
    substring(int8send(floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint) FROM 3)
    FROM 1 FOR 6), 52, 1), 53, 1), 'hex')::uuid;
$$ LANGUAGE sql VOLATILE;

CREATE TABLE projects (
  id           uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  name         text NOT NULL,
  api_key      text NOT NULL UNIQUE,                 -- public capture key
  region       text NOT NULL DEFAULT 'eu' CHECK (region IN ('eu','us')),
  anonymize_ip boolean NOT NULL DEFAULT true
);

CREATE TABLE persons (
  id          uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  project_id  uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  properties  jsonb NOT NULL DEFAULT '{}',
  version     bigint NOT NULL DEFAULT 0,
  created_at  timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE person_distinct_ids (
  project_id   uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  distinct_id  text NOT NULL CHECK (length(distinct_id) BETWEEN 1 AND 200),
  person_id    uuid NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
  PRIMARY KEY (project_id, distinct_id)
);
CREATE INDEX person_distinct_ids_person_idx ON person_distinct_ids (person_id);

-- identify(anonymousId → userId): link both ids to one person. If both already have different persons,
-- merge the anonymous person into the identified one (its properties fill gaps; $set wins on the target).
CREATE OR REPLACE FUNCTION identify(p_project uuid, p_anonymous text, p_user text) RETURNS uuid AS $$
DECLARE anon_person uuid; user_person uuid;
BEGIN
  SELECT person_id INTO anon_person FROM person_distinct_ids WHERE project_id = p_project AND distinct_id = p_anonymous FOR UPDATE;
  SELECT person_id INTO user_person FROM person_distinct_ids WHERE project_id = p_project AND distinct_id = p_user FOR UPDATE;

  IF user_person IS NULL AND anon_person IS NULL THEN
    INSERT INTO persons (project_id) VALUES (p_project) RETURNING id INTO user_person;
    INSERT INTO person_distinct_ids VALUES (p_project, p_anonymous, user_person), (p_project, p_user, user_person);
  ELSIF user_person IS NULL THEN
    user_person := anon_person;
    INSERT INTO person_distinct_ids VALUES (p_project, p_user, user_person);
  ELSIF anon_person IS NULL THEN
    INSERT INTO person_distinct_ids VALUES (p_project, p_anonymous, user_person);
  ELSIF anon_person <> user_person THEN
    UPDATE persons SET properties = (SELECT properties FROM persons WHERE id = anon_person) || properties,
                       version = version + 1
     WHERE id = user_person;
    UPDATE person_distinct_ids SET person_id = user_person WHERE person_id = anon_person;
    DELETE FROM persons WHERE id = anon_person;
  END IF;
  RETURN user_person;
END $$ LANGUAGE plpgsql;

-- Variant weights total 100 and every rollout is 0-100 (CHECK can't hold subqueries, so a function does).
CREATE OR REPLACE FUNCTION flag_filters_valid(f jsonb) RETURNS boolean AS $$
  SELECT (NOT (f ? 'variants') OR (SELECT coalesce(sum((v->>'weight')::numeric), 0) FROM jsonb_array_elements(f->'variants') v) = 100)
     AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(coalesce(f->'groups', '[]')) g
                      WHERE (g->>'rolloutPercent')::numeric NOT BETWEEN 0 AND 100);
$$ LANGUAGE sql IMMUTABLE;

CREATE TABLE feature_flags (
  id          uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  project_id  uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  key         text NOT NULL CHECK (key ~ '^[a-z0-9][a-z0-9_-]{0,99}$'),
  active      boolean NOT NULL DEFAULT false,
  filters     jsonb NOT NULL DEFAULT '{"groups":[]}',   -- { groups: [{ conditions, rolloutPercent }], variants?: [{ key, weight }] }
  version     int NOT NULL DEFAULT 1,
  updated_at  timestamptz NOT NULL DEFAULT now(),
  UNIQUE (project_id, key),
  CHECK (flag_filters_valid(filters))
);

CREATE TABLE flag_versions (
  flag_id     uuid NOT NULL REFERENCES feature_flags(id) ON DELETE CASCADE,
  version     int NOT NULL,
  filters     jsonb NOT NULL,
  active      boolean NOT NULL,
  changed_by  uuid,
  changed_at  timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (flag_id, version)
);

-- Every change bumps the version and keeps the history (audit + "what was live when").
CREATE OR REPLACE FUNCTION version_flag() RETURNS trigger AS $$
BEGIN
  IF TG_OP = 'UPDATE' THEN
    IF NEW.filters IS NOT DISTINCT FROM OLD.filters AND NEW.active = OLD.active THEN RETURN NEW; END IF;
    NEW.version := OLD.version + 1;
  END IF;
  NEW.updated_at := now();
  RETURN NEW;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER feature_flags_version BEFORE INSERT OR UPDATE ON feature_flags FOR EACH ROW EXECUTE FUNCTION version_flag();

CREATE OR REPLACE FUNCTION record_flag_version() RETURNS trigger AS $$
BEGIN
  INSERT INTO flag_versions (flag_id, version, filters, active) VALUES (NEW.id, NEW.version, NEW.filters, NEW.active)
  ON CONFLICT DO NOTHING;
  RETURN NULL;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER feature_flags_history AFTER INSERT OR UPDATE ON feature_flags FOR EACH ROW EXECUTE FUNCTION record_flag_version();

CREATE TABLE experiments (
  id          uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  flag_id     uuid NOT NULL REFERENCES feature_flags(id) ON DELETE RESTRICT,
  name        text NOT NULL,
  metric      jsonb NOT NULL,
  min_sample  int,
  starts_at   timestamptz,
  ends_at     timestamptz,
  CHECK (ends_at IS NULL OR starts_at IS NOT NULL AND ends_at > starts_at)
);
CREATE UNIQUE INDEX experiments_one_running ON experiments (flag_id) WHERE starts_at IS NOT NULL AND ends_at IS NULL;

-- Variant weights are locked while an experiment runs on the flag.
CREATE OR REPLACE FUNCTION lock_running_variants() RETURNS trigger AS $$
BEGIN
  IF NEW.filters->'variants' IS DISTINCT FROM OLD.filters->'variants'
     AND EXISTS (SELECT 1 FROM experiments WHERE flag_id = NEW.id AND starts_at IS NOT NULL AND ends_at IS NULL) THEN
    RAISE EXCEPTION 'Variants of "%" cannot change while its experiment is running', NEW.key USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER feature_flags_lock_variants BEFORE UPDATE ON feature_flags FOR EACH ROW EXECUTE FUNCTION lock_running_variants();

CREATE TABLE cohorts (
  id                uuid PRIMARY KEY DEFAULT gen_uuid_v7(),
  project_id        uuid NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
  name              text NOT NULL,
  definition        jsonb,                          -- null for static cohorts
  last_computed_at  timestamptz
);
CREATE TABLE cohort_members (
  cohort_id  uuid NOT NULL REFERENCES cohorts(id) ON DELETE CASCADE,
  person_id  uuid NOT NULL REFERENCES persons(id) ON DELETE CASCADE,
  PRIMARY KEY (cohort_id, person_id)
);

-- Small-scale track only (< ~10 M events/month); at scale the events live in ClickHouse.
CREATE TABLE events (
  uuid         uuid NOT NULL,
  project_id   uuid NOT NULL,
  event        text NOT NULL,
  distinct_id  text NOT NULL,
  timestamp    timestamptz NOT NULL,
  properties   jsonb NOT NULL DEFAULT '{}',
  PRIMARY KEY (project_id, timestamp, uuid)
) PARTITION BY RANGE (timestamp);
CREATE TABLE events_default PARTITION OF events DEFAULT;
CREATE INDEX events_brin ON events USING brin (timestamp);
