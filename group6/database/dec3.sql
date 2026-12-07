-- 3 Dec update (OPTIONAL: the app creates this table itself at startup, see support/Dec2Schema.java)
-- Achievement badges a learner has unlocked.
CREATE TABLE IF NOT EXISTS UserAchievements(
  UserId INT NOT NULL REFERENCES Users(UserId) ON DELETE CASCADE,
  Code VARCHAR(30) NOT NULL,
  EarnedAt TIMESTAMP NOT NULL DEFAULT LOCALTIMESTAMP,
  PRIMARY KEY (UserId, Code));
