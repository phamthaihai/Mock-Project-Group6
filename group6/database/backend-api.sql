-- Adds the columns and the password-reset table used by the REST API (run after schema.sql). Safe to re-run.
ALTER TABLE Users ADD COLUMN IF NOT EXISTS Avatar TEXT NULL;
ALTER TABLE Users ADD COLUMN IF NOT EXISTS GoogleLinked BOOLEAN NULL;

CREATE TABLE IF NOT EXISTS PasswordResets(
  Email VARCHAR(150) NOT NULL PRIMARY KEY,
  CodeHash VARCHAR(100) NOT NULL,
  ExpiresAt TIMESTAMP NOT NULL,
  Tries INT NOT NULL DEFAULT 0,
  SentAt TIMESTAMP NOT NULL);
