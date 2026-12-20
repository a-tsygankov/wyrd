-- Baseline on the shared feedme2-db (Dec 2026).
--
-- wyrd moved off its own D1 database (wyrd-db) into feedme2-db, which it
-- shares with feedme2, moviecheck, the original feedme and howler, to stay
-- under the free plan's 10-database limit. Every wyrd table there carries
-- the wyrd_ prefix, and wrangler tracks wyrd's migrations in its own
-- wyrd_d1_migrations table (wrangler.toml migrations_table), so the apps
-- never see each other's tables or migration history.
--
-- This file recreates the schema that migrations/legacy/0000-0005 built in
-- wyrd-db, renamed. The legacy files stay for history only: wrangler reads
-- just the top level of migrations/, never legacy/.
--
-- The data was copied once by scripts/legacy-db-import.mjs in the deploy job,
-- which records the copy in wyrd_legacy_import.

CREATE TABLE wyrd_duel_log (
  id              TEXT    PRIMARY KEY,
  ts              INTEGER NOT NULL,
  caster          TEXT    NOT NULL CHECK (caster IN ('player', 'opponent')),
  spell           TEXT    NOT NULL,
  reaction        TEXT    CHECK (reaction IN ('null', 'reflect', 'silence')),
  seal_awarded_to TEXT    CHECK (seal_awarded_to IN ('player', 'opponent')),
  steps           TEXT    NOT NULL
);

CREATE TABLE wyrd_telemetry_events (
  id                TEXT    PRIMARY KEY,
  ts                INTEGER NOT NULL,
  event             TEXT    NOT NULL CHECK (event IN ('round', 'rematch', 'match_end')),
  session_id        TEXT    NOT NULL,
  match_seed        TEXT    NOT NULL,
  round             INTEGER NOT NULL,
  scenario_id       TEXT,
  telegraph_preset  TEXT    CHECK (telegraph_preset IN ('high', 'medium')),
  telegraph         TEXT,
  opponent_spell    TEXT,
  player_spell      TEXT,
  player_reaction   TEXT    CHECK (player_reaction IN ('null', 'reflect', 'silence')),
  opponent_reaction TEXT    CHECK (opponent_reaction IN ('null', 'reflect', 'silence')),
  player_seals      INTEGER NOT NULL,
  opponent_seals    INTEGER NOT NULL,
  player_gained     INTEGER NOT NULL DEFAULT 0,
  opponent_gained   INTEGER NOT NULL DEFAULT 0,
  time_to_commit_ms INTEGER,
  web_version       TEXT    NOT NULL
, mode TEXT NOT NULL DEFAULT 'solo' CHECK (mode IN ('solo', 'hotseat')), rules TEXT NOT NULL DEFAULT 'classic' CHECK (rules IN ('classic', 'teeth', 'pulse', 'resolve')), end_reason TEXT CHECK (end_reason IN ('seals', 'resolve')), scries INTEGER NOT NULL DEFAULT 0, weather TEXT, sudden_death INTEGER NOT NULL DEFAULT 0, pressed_by TEXT, retreated_by TEXT);

CREATE INDEX wyrd_duel_log_ts ON wyrd_duel_log (ts DESC);

CREATE INDEX wyrd_telemetry_events_scenario ON wyrd_telemetry_events (event, scenario_id);

CREATE INDEX wyrd_telemetry_events_session_ts ON wyrd_telemetry_events (session_id, ts);

-- One row once the data from wyrd-db has been copied in: the import step
-- skips when it finds it, so redeploys never copy twice.
CREATE TABLE wyrd_legacy_import (
  source      TEXT    PRIMARY KEY,
  imported_at INTEGER NOT NULL,
  row_counts  TEXT    NOT NULL
);
