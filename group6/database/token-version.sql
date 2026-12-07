-- Logout support: tokens carry the version they were issued with. Safe to re-run.
ALTER TABLE Users ADD COLUMN IF NOT EXISTS TokenVersion INT NOT NULL DEFAULT 0;
