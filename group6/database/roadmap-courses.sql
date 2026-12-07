-- Roadmap courses for PostgreSQL: makes sure every skill roadmap has a published course in each stage (Beginner, Intermediate, Advanced).
-- One PL/pgSQL DO block = one transaction (all or nothing). It only adds courses whose title does not exist yet, so it is safe to re-run.
-- The app runs this file itself at startup when a stage is empty (support/RoadmapCourseSchema.java); you can also run it by hand:
--   psql "<database url>" -f roadmap-courses.sql
-- Converted from SQL Server: variables are v_* PL/pgSQL variables, SCOPE_IDENTITY() became RETURNING ... INTO, PRINT became RAISE NOTICE.
-- Check afterwards (every cell should be 1 or more):
--   SELECT g.Name AS Skill,
--          SUM(CASE WHEN c.CourseLevel = 'Beginner' THEN 1 ELSE 0 END) AS Beginner,
--          SUM(CASE WHEN c.CourseLevel = 'Intermediate' THEN 1 ELSE 0 END) AS Intermediate,
--          SUM(CASE WHEN c.CourseLevel = 'Advanced' THEN 1 ELSE 0 END) AS Advanced
--   FROM Categories g LEFT JOIN Courses c ON c.CategoryId = g.CategoryId AND c.Status = 'PUBLISHED' AND c.IsPersonal = FALSE
--   GROUP BY g.Name ORDER BY g.Name;

DO $rc$
DECLARE
  v_c INT; v_s INT; v_q INT; v_qq INT; v_cat INT; v_ins INT; v_fallbackInstructor INT;
BEGIN
  v_fallbackInstructor := COALESCE((SELECT UserId FROM Users WHERE IsAuthor = TRUE ORDER BY UserId LIMIT 1), (SELECT UserId FROM Users ORDER BY UserId LIMIT 1));

  -- ---------------------------------------------------------------- Advanced Java: Microservices with Spring Cloud (Programming, Advanced)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Programming' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Programming): Advanced Java: Microservices with Spring Cloud';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Advanced Java: Microservices with Spring Cloud') THEN
    RAISE NOTICE '%', 'skipped (already exists): Advanced Java: Microservices with Spring Cloud';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'instructor@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Advanced Java: Microservices with Spring Cloud', 'Split a monolith into independent services, connect them safely and operate them in production with Spring Cloud.', v_cat, 'Advanced', 1790000, 'https://loremflickr.com/1200/700/server,network?lock=36', 'PUBLISHED', v_ins, '{"tagline":"Split a monolith into services that scale and survive failure.","learn":["Design services around business boundaries","Add service discovery and an API gateway","Make calls resilient with timeouts and circuit breakers","Trace and monitor a distributed system"],"requirements":["Solid Java and Spring Boot basics","Comfortable with REST APIs and Docker"],"skills":["Microservices","Spring Cloud","Resilience4j","Distributed tracing"],"instructorBio":"Backend architect who has moved three monoliths to microservices."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Service design', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Finding service boundaries', 'TEXT', NULL, '## Objectives

- Split a system by business capability
- Spot a bad boundary early

## Key notes

- A good service owns one business capability and its own data.
- Two services that always change together probably belong together.
- Start with a modular monolith and extract services when the pain is real.

## Practice

Draw the services for an online shop (orders, payments, catalogue) and list the data each one owns.', 20, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Communication: REST or messaging', 'TEXT', NULL, '## Objectives

- Choose synchronous or asynchronous calls
- Keep contracts stable as services evolve

## Key notes

- Use REST for queries that need an answer now.
- Use events for workflows where services can react later, such as order placed.
- Make handlers idempotent: a message may arrive twice.

## Example

```java
@PostMapping("/orders")
public ResponseEntity<OrderDto> place(@RequestBody OrderRequest r) {
    return ResponseEntity.status(201).body(service.place(r));
}
```

## Practice

Pick REST or events for five interactions in your shop and justify each choice.', 22, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Service design quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What is a good guide for drawing a microservice boundary?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'One service per database table', FALSE), (v_qq, 'A business capability that one team can own end to end', TRUE), (v_qq, 'One service per Java class', FALSE), (v_qq, 'Whatever is easiest to split on a Friday', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Why should services avoid sharing one database?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Databases cannot serve two clients', FALSE), (v_qq, 'It always makes queries slower', FALSE), (v_qq, 'Shared tables couple services, so one change can break the others', TRUE), (v_qq, 'SQL does not allow it', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Which style suits a long-running workflow such as placing an order?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'One huge synchronous call chain', FALSE), (v_qq, 'Polling a shared file', FALSE), (v_qq, 'Emailing each team', FALSE), (v_qq, 'Asynchronous events or messages between services', TRUE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Resilience', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Timeouts, retries and circuit breakers', 'TEXT', NULL, '## Objectives

- Stop one slow service from taking down the rest
- Configure Resilience4j

## Key notes

- Every remote call needs a timeout.
- Retry only safe, idempotent calls, with backoff.
- A circuit breaker stops calling a failing service and returns a fallback.

## Example

```java
@CircuitBreaker(name = "payments", fallbackMethod = "queueForLater")
public Receipt charge(Order o) {
    return paymentClient.charge(o);
}
```

## Practice

Add a circuit breaker with a fallback to the payment call in your sample project.', 24, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'API gateway and service discovery', 'TEXT', NULL, '## Objectives

- Give clients one entry point
- Let services find each other by name

## Key notes

- A gateway handles routing, authentication and rate limiting in one place.
- Service discovery replaces hard-coded host names.
- Keep business logic out of the gateway.

## Practice

Route /orders and /catalog through a gateway and call a service by its registered name.', 20, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Operate', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Tracing and logging across services', 'TEXT', NULL, '## Objectives

- Follow one request through many services
- Make logs searchable

## Key notes

- Pass a correlation id on every call and log it.
- Use structured (JSON) logs so they can be filtered.
- Distributed tracing shows where the time is spent.

## Practice

Trace one order from the gateway to the payment service and find the slowest hop.', 20, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Deploying and scaling', 'TEXT', NULL, '## Objectives

- Roll out changes safely
- Scale only what needs it

## Key notes

- Health checks let the platform restart unhealthy instances.
- Rolling updates replace instances gradually with no downtime.
- Scale the busy service horizontally, not the whole system.

## Practice

Write a health endpoint and describe how a rolling update would release a new version.', 22, FALSE, 2);
    RAISE NOTICE '%', 'added: Advanced Java: Microservices with Spring Cloud';
  END IF;

  -- ---------------------------------------------------------------- Advanced Machine Learning & Model Deployment (Data, Advanced)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Data' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Data): Advanced Machine Learning & Model Deployment';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Advanced Machine Learning & Model Deployment') THEN
    RAISE NOTICE '%', 'skipped (already exists): Advanced Machine Learning & Model Deployment';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'dr.linh.tran@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Advanced Machine Learning & Model Deployment', 'Tune and validate models properly, then package, deploy and monitor them as reliable production services.', v_cat, 'Advanced', 1990000, 'https://loremflickr.com/1200/700/artificialintelligence,computer?lock=37', 'PUBLISHED', v_ins, '{"tagline":"Take a model from notebook to a monitored production service.","learn":["Tune models with cross-validation","Handle imbalanced data and avoid leakage","Package a model behind an API","Monitor drift and retrain safely"],"requirements":["Python and basic machine learning","Familiarity with pandas and scikit-learn"],"skills":["Hyperparameter tuning","Feature engineering","MLOps","Model monitoring"],"instructorBio":"Machine learning engineer shipping models used by millions of people."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Better models', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Cross-validation and tuning', 'TEXT', NULL, '## Objectives

- Estimate performance reliably
- Tune hyperparameters without cheating

## Key notes

- K-fold cross-validation averages the score over several train/validation splits.
- Random search often finds good settings faster than a full grid.
- Keep a final test set that is never touched during tuning.

## Example

```python
from sklearn.model_selection import RandomizedSearchCV
search = RandomizedSearchCV(model, params, n_iter=20, cv=5, scoring="f1")
search.fit(X_train, y_train)
```

## Practice

Run 5-fold cross-validation with a random search on a gradient boosting model.', 24, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Features and imbalanced data', 'TEXT', NULL, '## Objectives

- Prevent data leakage
- Evaluate rare-class problems fairly

## Key notes

- Leakage means information from the future or the label sneaks into the features.
- Class weights or resampling help when one class is rare.
- Use precision, recall, F1 or PR-AUC instead of plain accuracy.

## Practice

Take a fraud dataset, add class weights and compare accuracy with F1 before and after.', 22, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Better models quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Why keep a final test set that is never used during tuning?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'To make training faster', FALSE), (v_qq, 'To increase the training data size', FALSE), (v_qq, 'To get an honest estimate of performance on unseen data', TRUE), (v_qq, 'Because the library requires it', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'A fraud model scores 99% accuracy, but only 1% of cases are fraud. What is the best next step?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Celebrate, 99% is excellent', FALSE), (v_qq, 'Remove all fraud examples', FALSE), (v_qq, 'Train for more epochs only', FALSE), (v_qq, 'Check precision, recall and F1, because accuracy hides the rare class', TRUE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What is data leakage?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Information from outside the training data, such as future values, sneaks into the features', TRUE), (v_qq, 'Losing rows during a join', FALSE), (v_qq, 'Saving a model to the wrong folder', FALSE), (v_qq, 'Using too many CPU cores', FALSE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Deployment', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Packaging a model as an API', 'TEXT', NULL, '## Objectives

- Serve predictions over HTTP
- Keep preprocessing and model together

## Key notes

- Save the preprocessing steps and the model as one versioned artifact.
- Validate every request: types, ranges and missing fields.
- Return the model version with each prediction so results can be traced.

## Example

```python
@app.post("/predict")
def predict(req: Features):
    return {"score": float(model.predict_proba([req.values])[0][1]), "version": MODEL_VERSION}
```

## Practice

Wrap your trained model in a small FastAPI service with a /predict endpoint.', 22, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Batch or real-time serving', 'TEXT', NULL, '## Objectives

- Choose how predictions are delivered
- Balance cost against freshness

## Key notes

- Batch scoring is cheap and fine when predictions can be hours old.
- Real-time serving needs low latency and autoscaling.
- Cache repeated requests to save compute.

## Practice

Decide batch or real time for churn prediction, fraud checks and product recommendations.', 18, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Production', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Monitoring and data drift', 'TEXT', NULL, '## Objectives

- Notice when a model gets worse
- Set useful alerts

## Key notes

- Data drift is a change in the inputs. Concept drift is a change in the relationship to the target.
- Track input distributions, prediction distributions and, when labels arrive, accuracy.
- Alert on sustained change, not on one noisy day.

## Practice

List three metrics you would monitor for a churn model and the alert threshold for each.', 22, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Retraining and rollback', 'TEXT', NULL, '## Objectives

- Retrain on a schedule or a trigger
- Roll back a bad model fast

## Key notes

- Retrain when drift or performance crosses a threshold, or on a calendar.
- Compare a candidate model with the live model before replacing it.
- Keep the previous version ready so rollback takes minutes.

## Practice

Write the checklist you would follow before promoting a retrained model to production.', 20, FALSE, 2);
    RAISE NOTICE '%', 'added: Advanced Machine Learning & Model Deployment';
  END IF;

  -- ---------------------------------------------------------------- Interaction Design & Design Systems (Design, Intermediate)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Design' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Design): Interaction Design & Design Systems';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Interaction Design & Design Systems') THEN
    RAISE NOTICE '%', 'skipped (already exists): Interaction Design & Design Systems';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'mai.anh@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Interaction Design & Design Systems', 'Design clear interactions and build a reusable design system so teams ship consistent, accessible interfaces faster.', v_cat, 'Intermediate', 990000, 'https://loremflickr.com/1200/700/design,computer?lock=38', 'PUBLISHED', v_ins, '{"tagline":"Make interfaces consistent, usable and fast to build.","learn":["Design clear interaction flows and states","Build a reusable component library","Define colour, type and spacing tokens","Document a design system for developers"],"requirements":["Basic UI/UX knowledge","A free Figma account"],"skills":["Interaction design","Design systems","Figma components","Accessibility"],"instructorBio":"Product designer who built a design system used by 40 designers."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Interaction design', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Flows, states and feedback', 'TEXT', NULL, '## Objectives

- Map a task from start to finish
- Design every state, not just the ideal one

## Key notes

- Plan loading, empty, error and success states for each screen.
- Give feedback within 100 ms so people know their action registered.
- Error messages should say what happened and how to fix it.

## Practice

Pick a sign-up form and design its five states: default, loading, error, success and empty.', 20, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Microinteractions and motion', 'TEXT', NULL, '## Objectives

- Use motion with purpose
- Respect users who reduce motion

## Key notes

- Good motion explains change: where something came from or went.
- Keep most transitions between 150 and 300 ms.
- Offer a reduced-motion alternative.

## Practice

Prototype a button press and a toast with purposeful motion, then a reduced-motion version.', 18, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Interaction design quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Which screen states should a designer plan for besides the ideal one?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Only the ideal state', FALSE), (v_qq, 'Only error', FALSE), (v_qq, 'Dark mode only', FALSE), (v_qq, 'Loading, empty, error and success', TRUE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Why should an interface show feedback after a user taps Save?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'It confirms the action worked and prevents repeated taps', TRUE), (v_qq, 'It makes the page heavier on purpose', FALSE), (v_qq, 'Users never need confirmation', FALSE), (v_qq, 'It replaces validation', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'A good microinteraction animation is...', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'As long as possible so users notice it', FALSE), (v_qq, 'Short and purposeful, with a reduced-motion alternative', TRUE), (v_qq, 'Random for variety', FALSE), (v_qq, 'Always looping', FALSE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Design systems', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Tokens: colour, type and spacing', 'TEXT', NULL, '## Objectives

- Turn style decisions into named values
- Build a spacing and type scale

## Key notes

- Name tokens by purpose (color-primary), not by value (blue-500).
- Use a spacing scale such as 4, 8, 16, 24 and 32.
- Change a token once and every component updates.

## Practice

Define 8 colour, 4 type and 5 spacing tokens for a small app.', 22, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Components and variants', 'TEXT', NULL, '## Objectives

- Build components that scale
- Cover sizes and states with variants

## Key notes

- Start from the smallest elements (button, input) and compose bigger ones.
- A variant is the same component in another size, state or style.
- Use auto-layout so components resize without manual work.

## Practice

Build a button component with size, style and disabled variants.', 24, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Handoff', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Accessibility checks', 'TEXT', NULL, '## Objectives

- Check contrast and focus
- Write usable labels

## Key notes

- Normal text needs a 4.5:1 contrast ratio against its background.
- Every interactive element needs a visible focus style.
- Icons that act as buttons need text labels for screen readers.

## Practice

Audit one screen for contrast, focus order and labels and list five fixes.', 20, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Documenting and handing off', 'TEXT', NULL, '## Objectives

- Explain how components should be used
- Work well with developers

## Key notes

- Document purpose, anatomy, states and do/don''t examples for each component.
- Share tokens as code (JSON or CSS variables) to avoid drift.
- Version the system and announce changes.

## Practice

Write the documentation page for your button component.', 18, FALSE, 2);
    RAISE NOTICE '%', 'added: Interaction Design & Design Systems';
  END IF;

  -- ---------------------------------------------------------------- Advanced Product Design & UX Strategy (Design, Advanced)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Design' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Design): Advanced Product Design & UX Strategy';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Advanced Product Design & UX Strategy') THEN
    RAISE NOTICE '%', 'skipped (already exists): Advanced Product Design & UX Strategy';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'carlos.mendes@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Advanced Product Design & UX Strategy', 'Connect design decisions to product outcomes: set strategy, measure the experience and lead design critique with confidence.', v_cat, 'Advanced', 1490000, 'https://loremflickr.com/1200/700/strategy,office?lock=39', 'PUBLISHED', v_ins, '{"tagline":"Connect design decisions to product outcomes.","learn":["Define product and UX strategy","Measure experience with HEART and task metrics","Run experiments and read the results","Lead critique and align stakeholders"],"requirements":["Experience designing real products","Basic analytics knowledge"],"skills":["UX strategy","Experimentation","UX metrics","Stakeholder alignment"],"instructorBio":"Design lead who moved from shipping screens to owning product outcomes."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Strategy', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'From user needs to product bets', 'TEXT', NULL, '## Objectives

- Frame problems before solutions
- Turn opportunities into testable bets

## Key notes

- State the user problem and the outcome you want before sketching.
- A product bet is a hypothesis you test with a small experiment first.
- An opportunity map links user needs to ideas and metrics.

## Practice

Write a problem statement and three bets for improving onboarding in a banking app.', 22, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Prioritising with impact and effort', 'TEXT', NULL, '## Objectives

- Compare ideas fairly
- Say no with evidence

## Key notes

- Plot ideas on an impact versus effort matrix.
- Start with high-impact, low-effort items.
- Make the criteria visible so stakeholders can challenge them.

## Practice

Score ten ideas on impact and effort and present your top three.', 18, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Strategy quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Why define the user problem before choosing a solution?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'So the team solves a real need and can tell whether it worked', TRUE), (v_qq, 'Sketching is not allowed early', FALSE), (v_qq, 'It removes the need for meetings', FALSE), (v_qq, 'Solutions are always obvious', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'In an impact versus effort matrix, which items usually come first?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Low impact and high effort', FALSE), (v_qq, 'High impact and low effort', TRUE), (v_qq, 'High effort, whatever the impact', FALSE), (v_qq, 'Whatever the loudest stakeholder asks for', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What is a product bet?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'A promise made to the customer', FALSE), (v_qq, 'A gamble with the whole budget', FALSE), (v_qq, 'A hypothesis you test with a small experiment before investing fully', TRUE), (v_qq, 'A feature that has already launched', FALSE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Measuring UX', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'HEART and task success metrics', 'TEXT', NULL, '## Objectives

- Choose metrics that reflect experience
- Tie metrics to goals

## Key notes

- HEART: Happiness, Engagement, Adoption, Retention and Task success.
- Pair a behavioural metric with a satisfaction score.
- Pick one or two metrics per goal, not twenty.

## Practice

Choose HEART metrics for a food-delivery checkout and define how each is measured.', 22, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Running A/B tests with designers', 'TEXT', NULL, '## Objectives

- Write a strong hypothesis
- Read results without fooling yourself

## Key notes

- A hypothesis names the change and the result you expect.
- Change one thing at a time and decide the sample size in advance.
- Do not stop the test early because the numbers look good.

## Practice

Write a hypothesis, a success metric and a sample-size plan for a new pricing page.', 22, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Leading design', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Critique that improves the work', 'TEXT', NULL, '## Objectives

- Run a productive critique
- Give feedback about goals, not taste

## Key notes

- Start by restating the goal and the user.
- Comment on how well the design meets the goal, not on personal preference.
- End with clear next steps and an owner.

## Practice

Run a 20-minute critique for a colleague''s design using a goal-first format.', 18, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Presenting to stakeholders', 'TEXT', NULL, '## Objectives

- Tell the story behind a design
- Handle pushback calmly

## Key notes

- Lead with the problem and the result you expect, then show the design.
- Use evidence: research quotes, metrics and prototypes.
- Offer options with trade-offs instead of a single answer.

## Practice

Prepare a five-minute stakeholder presentation with a recommendation and two alternatives.', 18, FALSE, 2);
    RAISE NOTICE '%', 'added: Advanced Product Design & UX Strategy';
  END IF;

  -- ---------------------------------------------------------------- Leadership & Team Management (Business, Intermediate)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Business' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Business): Leadership & Team Management';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Leadership & Team Management') THEN
    RAISE NOTICE '%', 'skipped (already exists): Leadership & Team Management';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'olivia.grant@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Leadership & Team Management', 'Move from doing the work to leading the team: set goals, give feedback, run one-to-ones and build trust.', v_cat, 'Intermediate', 790000, 'https://loremflickr.com/1200/700/teamwork,meeting?lock=40', 'PUBLISHED', v_ins, '{"tagline":"Lead people, not just tasks.","learn":["Set clear expectations and goals with OKRs","Give feedback that changes behaviour","Run effective one-to-ones and meetings","Delegate and build team trust"],"requirements":["Some work experience","No management title needed"],"skills":["Delegation","Feedback","Coaching","Meeting facilitation"],"instructorBio":"Operations director who has led teams of 5 to 60 people."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Leading people', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'From doer to leader', 'TEXT', NULL, '## Objectives

- Understand how your role changes
- Plan time for people

## Key notes

- Your success now depends on the team''s results, not only your own output.
- Block time every week for one-to-ones and coaching.
- Let go of tasks others can do, even if you would do them faster.

## Practice

List five tasks you could delegate this month and who would do each.', 18, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Setting goals with OKRs', 'TEXT', NULL, '## Objectives

- Write an inspiring objective
- Choose measurable key results

## Key notes

- An objective is a short, motivating statement of what you want to achieve.
- Use about three to five key results that measure the outcome.
- Review progress weekly and score honestly at the end of the quarter.

## Practice

Write one objective with three key results for your team.', 22, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Leading people quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What is an OKR key result?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'A list of tasks', FALSE), (v_qq, 'A measurable outcome that shows the objective is being achieved', TRUE), (v_qq, 'The team''s daily schedule', FALSE), (v_qq, 'A personal opinion', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What changes most when someone becomes a team leader?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'They stop needing to communicate', FALSE), (v_qq, 'They should do all the hard tasks themselves', FALSE), (v_qq, 'Success depends on the team''s results, not only your own output', TRUE), (v_qq, 'Meetings become unnecessary', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'How many key results per objective are usually recommended?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Exactly one hundred', FALSE), (v_qq, 'None, objectives are enough', FALSE), (v_qq, 'As many as possible, at least twenty', FALSE), (v_qq, 'About three to five', TRUE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Communication', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Feedback that works', 'TEXT', NULL, '## Objectives

- Use the SBI model
- Give feedback at the right time

## Key notes

- SBI: describe the Situation, the Behaviour and its Impact.
- Give feedback soon after the event and in private.
- Praise specific behaviour, not just the person.

## Practice

Write SBI feedback for one thing a colleague did well and one thing to improve.', 20, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'One-to-ones and meetings', 'TEXT', NULL, '## Objectives

- Hold useful one-to-ones
- Run meetings that end on time

## Key notes

- Let the other person set most of the one-to-one agenda.
- Every meeting needs a purpose, an agenda and a named owner for each action.
- End by repeating decisions and next steps.

## Practice

Create a one-to-one agenda template and a 30-minute team meeting agenda.', 18, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Team health', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Delegation and trust', 'TEXT', NULL, '## Objectives

- Delegate with clarity
- Build trust through consistency

## Key notes

- Explain the goal, the limits and the deadline, then let the person choose how.
- Check in at agreed points instead of hovering.
- Trust grows when you do what you said you would do.

## Practice

Delegate one real task using a goal, limits, deadline and check-in plan.', 18, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Handling conflict', 'TEXT', NULL, '## Objectives

- Address conflict early
- Move from positions to interests

## Key notes

- Talk to people directly and early, before small issues grow.
- Ask what each person needs, not only what they demand.
- Agree on a concrete next step and follow up.

## Practice

Plan a conversation to resolve a disagreement between two team members.', 18, FALSE, 2);
    RAISE NOTICE '%', 'added: Leadership & Team Management';
  END IF;

  -- ---------------------------------------------------------------- Strategic Leadership & Change Management (Business, Advanced)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Business' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Business): Strategic Leadership & Change Management';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Strategic Leadership & Change Management') THEN
    RAISE NOTICE '%', 'skipped (already exists): Strategic Leadership & Change Management';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'samir.oduya@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Strategic Leadership & Change Management', 'Analyse the market, choose where to compete and lead people through change with proven frameworks.', v_cat, 'Advanced', 1390000, 'https://loremflickr.com/1200/700/business,strategy?lock=41', 'PUBLISHED', v_ins, '{"tagline":"Set direction and bring people through change.","learn":["Analyse strategy with SWOT and Porter''s Five Forces","Build a change plan with Kotter''s steps","Manage stakeholders and resistance","Measure progress with a balanced scorecard"],"requirements":["Experience leading a team or project","Basic business knowledge"],"skills":["Strategy","Change management","Stakeholder management","Balanced scorecard"],"instructorBio":"Executive coach who guided companies through mergers and digital transformation."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Strategy', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Analysing the market', 'TEXT', NULL, '## Objectives

- Run a SWOT analysis
- Use Porter''s Five Forces

## Key notes

- SWOT: strengths and weaknesses are internal, opportunities and threats are external.
- The Five Forces are rivalry, new entrants, substitutes, supplier power and buyer power.
- Turn the analysis into two or three strategic choices.

## Practice

Run a SWOT and Five Forces analysis for a company you know.', 22, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Choosing where to compete', 'TEXT', NULL, '## Objectives

- Pick a strategic position
- Say what you will not do

## Key notes

- Differentiation offers something unique that customers will pay more for.
- Cost leadership wins by being the lowest-cost producer.
- A focus strategy serves one segment better than anyone else.

## Practice

Choose a strategy for a new coffee brand and explain what you would not do.', 20, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Strategy quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Which of these is one of Porter''s Five Forces?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Employee engagement', FALSE), (v_qq, 'Quarterly revenue', FALSE), (v_qq, 'Threat of new entrants', TRUE), (v_qq, 'Brand colour', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'In a SWOT analysis, which items are internal to the organisation?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Opportunities and threats', FALSE), (v_qq, 'Only threats', FALSE), (v_qq, 'Only opportunities', FALSE), (v_qq, 'Strengths and weaknesses', TRUE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What does a differentiation strategy mean?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Offering something unique that customers value and will pay more for', TRUE), (v_qq, 'Always being the cheapest', FALSE), (v_qq, 'Copying competitors exactly', FALSE), (v_qq, 'Selling to everyone with no focus', FALSE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Change', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Kotter''s eight steps', 'TEXT', NULL, '## Objectives

- Plan change in stages
- Build a guiding coalition

## Key notes

- Start by creating urgency: people must see why change is needed.
- Form a coalition of respected leaders and communicate a clear vision.
- Win short-term gains and anchor the change in culture.

## Practice

Map your own change project onto Kotter''s eight steps.', 22, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Handling resistance', 'TEXT', NULL, '## Objectives

- Understand why people resist
- Turn resistance into input

## Key notes

- People resist loss of control, status or routine, not change itself.
- Listen first and involve people early.
- Make the first steps small and visible.

## Practice

List three sources of resistance in a change you know and a response to each.', 18, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Execution', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Balanced scorecard', 'TEXT', NULL, '## Objectives

- Measure more than finance
- Link measures to strategy

## Key notes

- Four views: financial, customer, internal process, learning and growth.
- Pick a few measures per view that match the strategy.
- Review the scorecard regularly and act on it.

## Practice

Draft a balanced scorecard with two measures per view for a small company.', 20, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Leading through uncertainty', 'TEXT', NULL, '## Objectives

- Decide with incomplete information
- Keep the team aligned

## Key notes

- Set a clear direction and be honest about what you do not know.
- Make reversible decisions quickly and take time on irreversible ones.
- Communicate more often when things are uncertain.

## Practice

Write a short message to your team explaining a decision made with incomplete information.', 18, FALSE, 2);
    RAISE NOTICE '%', 'added: Strategic Leadership & Change Management';
  END IF;

  -- ---------------------------------------------------------------- English for Beginners: Everyday Communication (Languages, Beginner)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Languages' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Languages): English for Beginners: Everyday Communication';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'English for Beginners: Everyday Communication') THEN
    RAISE NOTICE '%', 'skipped (already exists): English for Beginners: Everyday Communication';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'emma.walker@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('English for Beginners: Everyday Communication', 'Start from zero and learn the English you need for introductions, daily routines, shopping and short messages.', v_cat, 'Beginner', 390000, 'https://loremflickr.com/1200/700/learning,language?lock=42', 'PUBLISHED', v_ins, '{"tagline":"Start speaking English with confidence.","learn":["Introduce yourself and others","Use the present simple and present continuous","Order food, ask directions and shop","Write short messages and emails"],"requirements":["No English needed","A phone or computer with audio"],"skills":["Everyday vocabulary","Basic grammar","Listening","Short writing"],"instructorBio":"English teacher with ten years of experience teaching beginners."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'First conversations', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Greetings and introductions', 'TEXT', NULL, '## Objectives

- Greet people politely
- Say who you are and where you are from

## Key notes

- Use Hello, Hi and Good morning, and reply with Nice to meet you too.
- Use the verb be: I am, you are, she is.
- Say My name is... and I am from...

## Practice

Write and say a four-sentence introduction about yourself.', 15, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Numbers, dates and time', 'TEXT', NULL, '## Objectives

- Say numbers and prices
- Tell the time

## Key notes

- 3:15 is a quarter past three. 3:30 is half past three.
- Dates use ordinal numbers: the first, the second, the third.
- Practise prices out loud: 5.50 is five fifty.

## Practice

Say today''s date, the time now and the price of three things you bought.', 15, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'First conversations quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Choose the correct sentence.', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'She from Vietnam.', FALSE), (v_qq, 'She are from Vietnam.', FALSE), (v_qq, 'She am from Vietnam.', FALSE), (v_qq, 'She is from Vietnam.', TRUE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What is a polite reply to Nice to meet you?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Nice to meet you too.', TRUE), (v_qq, 'No, thanks.', FALSE), (v_qq, 'I am fine, goodbye.', FALSE), (v_qq, 'Yes, I meet you.', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Which time is 3:15?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'A quarter to three', FALSE), (v_qq, 'A quarter past three', TRUE), (v_qq, 'Half past three', FALSE), (v_qq, 'Three o''clock', FALSE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Daily life', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Present simple routines', 'TEXT', NULL, '## Objectives

- Talk about habits and routines
- Use adverbs of frequency

## Key notes

- I work, you work, she works: add s for he, she and it.
- Adverbs go before the verb: I always eat breakfast.
- Use do and does for questions: Do you work here?

## Practice

Write six sentences about your usual day using always, usually and never.', 18, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Food, shopping and directions', 'TEXT', NULL, '## Objectives

- Order food politely
- Ask for and give directions

## Key notes

- Say Can I have... please? when you order.
- Ask Where is the bank? and listen for turn left, turn right and go straight.
- Say Excuse me to get attention.

## Practice

Role-play ordering a meal and asking for directions to the station.', 18, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Writing', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Short messages', 'TEXT', NULL, '## Objectives

- Write a clear text message
- Use common abbreviations carefully

## Key notes

- Start with a greeting and say your point in the first line.
- Use simple words and short sentences.
- Check names, times and places before you send.

## Practice

Write three short messages: arranging a meeting, cancelling and asking for help.', 15, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Simple emails', 'TEXT', NULL, '## Objectives

- Write a short email
- Use polite openings and endings

## Key notes

- Use Dear Mr/Ms and a clear subject line.
- One email, one main idea.
- End with Kind regards and your name.

## Practice

Write an email asking a school for information about a course.', 18, FALSE, 2);
    RAISE NOTICE '%', 'added: English for Beginners: Everyday Communication';
  END IF;

  -- ---------------------------------------------------------------- Advanced Business English: Negotiation & Presentations (Languages, Advanced)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Languages' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Languages): Advanced Business English: Negotiation & Presentations';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Advanced Business English: Negotiation & Presentations') THEN
    RAISE NOTICE '%', 'skipped (already exists): Advanced Business English: Negotiation & Presentations';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'jacob.lee@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Advanced Business English: Negotiation & Presentations', 'Present persuasively, negotiate diplomatically and write sharp executive communication in English.', v_cat, 'Advanced', 1190000, 'https://loremflickr.com/1200/700/meeting,conference?lock=43', 'PUBLISHED', v_ins, '{"tagline":"Persuade, negotiate and present like a seasoned professional.","learn":["Structure persuasive presentations","Negotiate with diplomatic language","Handle tough questions and objections","Write concise executive summaries"],"requirements":["Upper-intermediate English or higher (about B2)","Some experience in a workplace"],"skills":["Negotiation","Presenting","Diplomatic language","Executive writing"],"instructorBio":"Business English trainer who works with multinational teams."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Presenting', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Structuring a persuasive talk', 'TEXT', NULL, '## Objectives

- Open with impact
- Guide the audience with signposts

## Key notes

- Open with a hook: a question, a surprising fact or a short story.
- Signpost clearly: I will cover three points, first the problem, then our solution, then the next steps.
- Close with a clear call to action.

## Practice

Write the opening and the signposting for a five-minute pitch.', 22, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Handling Q&A and tough questions', 'TEXT', NULL, '## Objectives

- Stay calm under pressure
- Use bridging to return to your message

## Key notes

- Paraphrase the question to buy time and check you understood.
- If you do not know, say what you do know and offer to follow up.
- Bridging links a difficult question back to your key message.

## Practice

Practise answering three hostile questions about your project.', 20, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Presenting quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'Which phrase is the best signpost at the start of a talk?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'I will cover three points: the problem, our solution and the next steps.', TRUE), (v_qq, 'So, um, yeah...', FALSE), (v_qq, 'This is boring but necessary.', FALSE), (v_qq, 'Do not worry about the details.', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'How can you respond to a tough question you cannot answer yet?', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Ignore it and change the slide', FALSE), (v_qq, 'Acknowledge it, say what you know and offer to follow up', TRUE), (v_qq, 'Say it is a bad question', FALSE), (v_qq, 'Guess a number quickly', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What does bridging mean in a Q&A?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Ending the talk early', FALSE), (v_qq, 'Building a physical bridge', FALSE), (v_qq, 'Linking a difficult question back to your key message', TRUE), (v_qq, 'Repeating the question loudly', FALSE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Negotiation', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Diplomatic language', 'TEXT', NULL, '## Objectives

- Soften requests and refusals
- Disagree politely

## Key notes

- Use I wonder if we could... and Would it be possible to... for requests.
- Soften disagreement: I see your point, however...
- Avoid blunt words such as No or You are wrong.

## Practice

Rewrite five blunt sentences into diplomatic ones.', 20, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Making and trading concessions', 'TEXT', NULL, '## Objectives

- Trade rather than give away
- Use conditional language

## Key notes

- Use if... then...: If you can commit to a year, we can offer a discount.
- Never concede without getting something in return.
- Summarise agreements before you leave.

## Practice

Role-play a negotiation over a delivery date and price, trading at least two concessions.', 20, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Writing', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Executive summaries', 'TEXT', NULL, '## Objectives

- Summarise a long document
- Lead with the conclusion

## Key notes

- Put the conclusion and the request in the first two sentences.
- Use short paragraphs and numbers instead of vague words.
- Keep it to one page.

## Practice

Write a half-page executive summary of a report you know.', 18, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Persuasive emails', 'TEXT', NULL, '## Objectives

- Write emails that get answers
- Choose the right tone

## Key notes

- Make the subject line specific: Decision needed by Friday: budget for Q3.
- State the request clearly and give a deadline.
- Match your tone to the reader and the relationship.

## Practice

Write an email asking your manager to approve a new tool, with reasons and a deadline.', 18, FALSE, 2);
    RAISE NOTICE '%', 'added: Advanced Business English: Negotiation & Presentations';
  END IF;

  -- ---------------------------------------------------------------- Performance Marketing & Marketing Analytics (Marketing, Advanced)
  v_cat := (SELECT CategoryId FROM Categories WHERE Name = 'Marketing' LIMIT 1);
  IF v_cat IS NULL THEN
    RAISE NOTICE '%', 'skipped (no category Marketing): Performance Marketing & Marketing Analytics';
  ELSIF EXISTS (SELECT 1 FROM Courses WHERE Title = 'Performance Marketing & Marketing Analytics') THEN
    RAISE NOTICE '%', 'skipped (already exists): Performance Marketing & Marketing Analytics';
  ELSE
    v_ins := COALESCE((SELECT UserId FROM Users WHERE Email = 'thanh.huong@skilltrail.com' LIMIT 1), v_fallbackInstructor);
    INSERT INTO Courses (Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details)
      VALUES ('Performance Marketing & Marketing Analytics', 'Plan paid campaigns around unit economics, measure what really works and scale with confidence.', v_cat, 'Advanced', 1590000, 'https://loremflickr.com/1200/700/analytics,chart?lock=44', 'PUBLISHED', v_ins, '{"tagline":"Scale what works and cut what does not, with data.","learn":["Plan paid campaigns around CAC and LTV","Set up conversion tracking and attribution","Run structured experiments","Report ROAS and results to leadership"],"requirements":["Experience running basic campaigns","Comfort with spreadsheets and analytics tools"],"skills":["Paid media","Attribution","CAC and LTV","Experimentation"],"instructorBio":"Growth marketer who has managed seven-figure ad budgets."}') RETURNING CourseId INTO v_c;
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Unit economics', 1) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'CAC, LTV and payback', 'TEXT', NULL, '## Objectives

- Calculate acquisition cost and lifetime value
- Judge whether growth is profitable

## Key notes

- CAC = total acquisition spend divided by the number of new customers.
- A healthy LTV to CAC ratio is often about 3 to 1.
- Payback period is how long it takes to earn back the cost of a customer.

## Practice

Calculate CAC, LTV and payback for a subscription product from sample numbers.', 22, TRUE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Setting targets and budgets', 'TEXT', NULL, '## Objectives

- Work backwards from margin
- Set a target ROAS

## Key notes

- ROAS = revenue from ads divided by ad spend.
- Your break-even ROAS depends on gross margin: 1 divided by margin.
- Allocate budget by marginal return, not by habit.

## Practice

Set a target ROAS and a monthly budget for a product with a 40% gross margin.', 20, FALSE, 2);
    INSERT INTO Quizzes (SectionId, Title, PassScore, MaxAttempts) VALUES (v_s, 'Unit economics quiz', 70, 0) RETURNING QuizId INTO v_q;
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'How is customer acquisition cost (CAC) calculated?', 1) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'Revenue divided by clicks', FALSE), (v_qq, 'Total acquisition spend divided by the number of new customers', TRUE), (v_qq, 'Customers divided by spend', FALSE), (v_qq, 'Profit divided by impressions', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'A commonly cited healthy LTV to CAC ratio is about...', 2) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, '1 to 3', FALSE), (v_qq, '0.5 to 1', FALSE), (v_qq, '3 to 1', TRUE), (v_qq, '100 to 1', FALSE);
    INSERT INTO Questions (QuizId, QuestionText, Position) VALUES (v_q, 'What does the payback period tell you?', 3) RETURNING QuestionId INTO v_qq;
    INSERT INTO Options (QuestionId, OptionText, IsCorrect) VALUES (v_qq, 'How long a customer stays subscribed', FALSE), (v_qq, 'How fast the website loads', FALSE), (v_qq, 'When the campaign was approved', FALSE), (v_qq, 'How long it takes to earn back the cost of acquiring a customer', TRUE);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Measurement', 2) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Tracking and attribution models', 'TEXT', NULL, '## Objectives

- Track conversions reliably
- Compare attribution models

## Key notes

- Tag every campaign link with UTM parameters.
- Last-click gives all credit to the final touch. Data-driven models share it.
- No model is perfect: compare more than one.

## Practice

Build UTM links for three channels and compare last-click with first-click results.', 22, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Incrementality and experiments', 'TEXT', NULL, '## Objectives

- Measure what ads really add
- Design a holdout test

## Key notes

- Incrementality asks: would these sales have happened anyway?
- A holdout group that sees no ads shows the true lift.
- Run tests long enough to cover normal weekly cycles.

## Practice

Design a geo holdout test for a regional campaign and define the success metric.', 22, FALSE, 2);
    INSERT INTO Sections (CourseId, Title, Position) VALUES (v_c, 'Scaling', 3) RETURNING SectionId INTO v_s;
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Optimising campaigns', 'TEXT', NULL, '## Objectives

- Find what to scale and what to cut
- Test creative systematically

## Key notes

- Review performance at the ad, audience and channel level.
- Change one variable per test.
- Scale winners in steps of 20 to 30% and watch CAC.

## Practice

Create a weekly optimisation checklist for a paid social account.', 20, FALSE, 1);
    INSERT INTO Lessons (SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position)
      VALUES (v_s, 'Reporting to leadership', 'TEXT', NULL, '## Objectives

- Report results clearly
- Link marketing to revenue

## Key notes

- Lead with the business result, then explain the drivers.
- Show trends and targets, not only totals.
- Separate what you know from what you assume.

## Practice

Build a one-page monthly marketing report with five metrics and a recommendation.', 18, FALSE, 2);
    RAISE NOTICE '%', 'added: Performance Marketing & Marketing Analytics';
  END IF;
END
$rc$;
