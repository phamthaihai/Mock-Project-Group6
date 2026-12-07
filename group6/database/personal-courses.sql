-- Private study courses created by students. Safe to re-run.
ALTER TABLE Courses ADD COLUMN IF NOT EXISTS IsPersonal BOOLEAN NOT NULL DEFAULT FALSE;
