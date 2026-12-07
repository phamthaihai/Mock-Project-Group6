## Run (PowerShell):
- 1st time or after reopening VS Code:
  ```
  $env:JAVA_HOME = "D:\JDK21"
  $env:Path = "$env:JAVA_HOME\bin;$env:Path"
  $env:SKILLTRAIL_DB_USERNAME = "sa"
  $env:SKILLTRAIL_DB_PASSWORD = "your-db-password"
  $env:SKILLTRAIL_AI_PROVIDER = "gemini"
  $env:SKILLTRAIL_AI_API_KEY  = "google-ai-studio-key"
  .\mvnw.cmd clean spring-boot:run
  ```
- From the 2nd time in the same terminal: `.\mvnw.cmd spring-boot:run`

## Run (SQL)
- 1st time run token-version.sql on existing database (SkillTrail) 


## Admin Account:
- Email: admin@gmail.com
- Password: 123456

