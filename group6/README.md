# SkillTrail

Spring Boot 4 + Thymeleaf app on **PostgreSQL** (it used SQL Server before).

## Run locally
1. Create an empty database: `createdb skilltrail`
2. Load the schema and the sample data (order matters):
   ```
   psql skilltrail -f database/schema.sql -f database/backend-api.sql -f database/email-verification.sql -f database/seed-courses.sql
   ```
   The Week 5 and skill-assessment tables are created by the app at startup, and the extra roadmap courses are added automatically when a stage is empty.
3. Set the environment variables (see `.env.example`; Spring does not read that file by itself) and start:
   ```
   export SKILLTRAIL_DB_PASSWORD=...   # SKILLTRAIL_DB_URL / SKILLTRAIL_DB_USERNAME have local defaults
   export SKILLTRAIL_JWT_SECRET=...    # at least 32 random characters
   ./mvnw spring-boot:run
   ```
   Windows PowerShell: `$env:SKILLTRAIL_DB_PASSWORD = "..."` then `.\mvnw.cmd spring-boot:run`.

Admin login after `schema.sql`: `admin@gmail.com` / `123456` (change it).

## Deploy on Render
1. **New > PostgreSQL**. Note the *Internal* host, port, database name, user and password.
2. **New > Web Service**, runtime **Docker**, root directory = the folder with the `Dockerfile`.
3. Environment variables on the web service:
   - `SKILLTRAIL_DB_URL` = `jdbc:postgresql://<internal-host>:5432/<database>` (or set `SKILLTRAIL_DB_HOST`, `SKILLTRAIL_DB_PORT`, `SKILLTRAIL_DB_NAME` instead)
   - `SKILLTRAIL_DB_USERNAME`, `SKILLTRAIL_DB_PASSWORD`
   - `SKILLTRAIL_JWT_SECRET`, `SKILLTRAIL_BASE_URL` (your `https://<app>.onrender.com`)
   - `SKILLTRAIL_MAIL_USERNAME`, `SKILLTRAIL_MAIL_PASSWORD`, `SKILLTRAIL_AI_API_KEY` as needed
4. Load the schema once from your computer with the database's **External** URL:
   ```
   psql "<External Database URL>" -f database/schema.sql -f database/backend-api.sql -f database/email-verification.sql -f database/seed-courses.sql
   ```
   `render.yaml` in this folder is an optional Blueprint that does steps 1-3 for you (check the comments at its top first).

Note: files in `uploads/` live on the container's disk, which Render wipes on every deploy unless you attach a persistent disk.

## Optional demo data
`database/seed-reviews.sql` and `database/revenue-demo.sql` add demo reviews and demo purchases (safe to re-run). `database/free-courses.sql`, `course-images.sql`, `week5.sql`, `skills.sql` are one-off or optional scripts.
