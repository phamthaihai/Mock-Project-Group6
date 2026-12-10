-- Real videos for the 53 VIDEO lessons of the 15 seeded courses (replaces the https://example.com/videos/... placeholders).
-- HOW TO USE: paste a YouTube link (watch / youtu.be / embed; 60 minutes or less, on the lesson's topic) between the empty quotes of a row,
-- optionally change the minutes, then run:   psql "<External Database URL>" -f lesson-videos.sql
-- Rows whose link is still '' are skipped, so the file is safe to run at any time and as often as you like.
-- A row only updates when LessonId AND Title both match, so it can never touch the wrong lesson.
-- The player (static/js/common.js videoEmbed) turns YouTube / Vimeo / Google Drive links into an embedded player.
-- Free-preview lessons (the first video of each course) are marked [preview]; fill those first.

UPDATE Lessons l
SET ContentUrl = v.url,
    Minutes = COALESCE(v.mins, l.Minutes)
FROM (VALUES

  -- Course 1: Java Full-Stack Bootcamp
  (1, 'OOP essentials', 'https://www.youtube.com/watch?v=tm_wa8LzlKM', NULL::int),  -- TO CONFIRM: Object Oriented Programming in 30 minutes (generic OOP, not Java-only). Java alt: RINpEJtltUM
  (3, 'Exceptions and testing', 'https://www.youtube.com/watch?v=3tA6utuLmNE', NULL::int),  -- TO CONFIRM: Advanced Exception Handling in Java (length unconfirmed). Alt: E5KYgr8htEc
  (5, 'Validation and error handling', 'https://www.youtube.com/watch?v=UXaeTEql214', NULL::int),  -- TO CONFIRM: Spring Boot REST API Part 3: Validation & Error Handling (length unconfirmed). Alt: tNpVTYgKQkk
  (7, 'JPA with SQL Server', 'https://www.youtube.com/watch?v=MDyYiJ-KwLI', NULL::int),  -- TO CONFIRM: Spring Data Access: Spring Data JPA + JdbcTemplate, ~22 min (not SQL Server specific)
  (9, 'Role-based access', 'https://www.youtube.com/watch?v=1P5BM0ym9Nk', NULL::int),  -- TO CONFIRM: Secure Your Spring Boot App with Roles & Permissions (length unconfirmed). Alt: wd9GEDY5LDE
  (11, 'Deploy the app', 'https://www.youtube.com/watch?v=JZQfKwkltLE', NULL::int),  -- TO CONFIRM: How to Deploy a Spring Boot Java Application on Render (Dockerfile + Render), length unconfirmed. Alt: O84teVXU_QM

  -- Course 2: Intro to Web Development
  (12, 'Page structure', 'https://www.youtube.com/watch?v=HD13eq_Pmp8', NULL::int),  -- TO CONFIRM: Learn HTML in 1 hour (stated 1 hr, may slightly exceed). Alt: Cvs4os2tilQ
  (14, 'Selectors and layout', 'https://www.youtube.com/watch?v=3nLglJtUHjA', NULL::int),  -- TO CONFIRM: Learn Flexbox in 25 minutes (flexbox only, no selectors). Alt: De-dNtvJZL0 (13 min)
  (16, 'DOM and events', 'https://www.youtube.com/watch?v=5fb2aPlgoys', NULL::int),  -- TO CONFIRM: JavaScript DOM Manipulation beginner tutorial, length unconfirmed. Alt: NeIskb4KzGk (DOM events)

  -- Course 3: Docker & DevOps Essentials
  (18, 'Images and containers', 'https://www.youtube.com/watch?v=XQNv0SRB0OM', NULL::int),  -- TO CONFIRM: Docker Crash Course - For Absolute Beginners (images, containers, volumes, Compose), length unconfirmed. Alt: 1bGtCK2lyP4 (12 min)
  (20, 'Docker Compose', 'https://www.youtube.com/watch?v=s69slvfVp0I', NULL::int),  -- TO CONFIRM: Docker FULL Course: Containers, Databases, Compose & Beyond, length unconfirmed (probably a few hours). Alt: _YEUMen_khg (codebasics, ~2h20, Compose at 1:40:20)
  (22, 'Build and test automation', 'https://www.youtube.com/watch?v=0PbxpIao_EU', NULL::int),  -- TO CONFIRM: GitHub Actions Tutorial for Beginners (build, test, deploy), length unconfirmed. Alt: 56kP5a6w_Kk
  (24, 'Monitoring basics', 'https://www.youtube.com/watch?v=xM5Ys0rbtVQ', NULL::int),  -- TO CONFIRM: Prometheus Monitoring With Grafana Tutorial For Beginners, length unconfirmed. Alt: vf5MJLoXUG0

  -- Course 4: Machine Learning Foundations
  (25, 'What is machine learning', 'https://www.youtube.com/watch?v=b4AcaYM_Phg', NULL::int),  -- TO CONFIRM: What is ML? Machine Learning explained for beginners, length unconfirmed. Alt: WkvqchN8ldw (animated explainer)
  (27, 'Exploratory analysis', 'https://www.youtube.com/watch?v=xi0vhXFPegw', NULL::int),  -- TO CONFIRM: Exploratory Data Analysis with Pandas Python (Rob Mulla), length unconfirmed. Alt: mZsvcciT_GE
  (29, 'Classification', 'https://www.youtube.com/watch?v=aL21Y-u0SRs', NULL::int),  -- TO CONFIRM: Hands-On Machine Learning: Logistic Regression with Python/scikit-learn, length unconfirmed. Alt: OpRuQxAhv30 (decision tree classifier)
  (31, 'Evaluation and tuning', 'https://www.youtube.com/watch?v=wwfCZz3VKlY', NULL::int),  -- TO CONFIRM: Sklearn GridSearchCV - Cross-Validation in Scikit-learn, length unconfirmed. Alt: wWEi9Lb511U

  -- Course 5: SQL & Data Analysis
  (33, 'SELECT and filtering', 'https://www.youtube.com/watch?v=h0nxCDiD-zg', NULL::int),  -- TO CONFIRM: Kevin Stratvert: SQL Tutorial for Beginners (uses SQL Server, covers SELECT and WHERE), length unconfirmed. Alt: pOTRLwqKv5k
  (35, 'Aggregations', 'https://www.youtube.com/watch?v=d6BeXl2fc3g', NULL::int),  -- TO CONFIRM: SQL Server 2017 Tutorial 5 - GROUP BY, COUNT, MIN, MAX, SUM, AVG, HAVING, length unconfirmed. Alt: 098hXV0q9ps, KjngXvIykyw
  (37, 'Subqueries and CTEs', 'https://www.youtube.com/watch?v=l3l_5i2QVIM', NULL::int),  -- TO CONFIRM: Mastering Advanced SQL Techniques: Subqueries and CTEs, length unconfirmed. Alt: U11XTx08o9E (CTEs only)
  (39, 'Building a dashboard', 'https://www.youtube.com/watch?v=oUk8ovUJzlg', NULL::int),  -- TO CONFIRM: Power BI: Complete Realtime Dashboard Demo using SQL Server Database, length unconfirmed. Alt: 6iMeNiiekj0

  -- Course 6: UI/UX Design Essentials
  (40, 'Understanding users', 'https://www.youtube.com/watch?v=bHbdNNPYP7U', NULL::int),  -- TO CONFIRM: Crash Course In UX Research, 7 min. Alt: _29acP00-FU
  (42, 'Wireframes', 'https://www.youtube.com/watch?v=tvkxNVbfVFk', NULL::int),  -- TO CONFIRM: World's Easiest Wireframing Crash Course for UI/UX Designers (12 min). Alt: rD9lqHOEq-A (Figma wireframing)
  (44, 'Design systems', 'https://www.youtube.com/watch?v=LgrO5Z_2QWU', NULL::int),  -- TO CONFIRM: Building Design System in Figma (Variables) Part 1, length unconfirmed. Alt: iLTGLS-vw3k
  (46, 'Usability testing', 'https://www.youtube.com/watch?v=xuq4mTh50p4', NULL::int),  -- TO CONFIRM: How to Conduct Usability Testing (Step by Step), length unconfirmed. Alt: VTW1yYUqBm8 (Steve Krug DIY usability testing)

  -- Course 7: Digital Marketing Masterclass
  (47, 'Funnels and goals', 'https://www.youtube.com/watch?v=WUniTVTi_Jk', NULL::int),  -- TO CONFIRM: Digital Marketing 101 - A Complete Beginner's Guide (~9 min; covers strategy and the marketing funnel). Alt: PvpRYIl5oo0 (Digital Marketing Full Course, ~40 min)
  (49, 'Search and SEO', 'https://www.youtube.com/watch?v=RR2WCT9ZTDQ', NULL::int),  -- TO CONFIRM: SEO Tutorial: Optimize Websites To Rank #1 (For Beginners), length unconfirmed. Alt: Qs0_Qu22v4M
  (51, 'Email marketing', 'https://www.youtube.com/watch?v=J0CEiuOfON0', NULL::int),  -- TO CONFIRM: Email Marketing Tutorial for Beginners (2026), length unconfirmed. Alt: AL0M2El0k7U (15 min, Brevo)

  -- Course 8: Business English for Professionals
  (53, 'Meetings and discussions', 'https://www.youtube.com/watch?v=QOUOsneeB-w', NULL::int),  -- TO CONFIRM: Speak More Confidently in English Meetings: 36 phrases (~17-19 min per chapter list). Alt: yxw77hO0Gmc (28 advanced phrases, Derek Callan)
  (55, 'Phone and video calls', 'https://www.youtube.com/watch?v=DghUXF7PI14', NULL::int),  -- TO CONFIRM: Business English Phone Call Phrases, length unconfirmed (audio-call focus; no video-call content). Alt: vPgNhHkH_f4, 8az2C76BQ5Q
  (57, 'Presentations', 'https://www.youtube.com/watch?v=bgFNTuRYtKE', NULL::int),  -- TO CONFIRM: 40 Phrases For Presenting In English (Derek Callan), 8 min. Alt: A2TwNWiYIMI

  -- Course 9: Public Speaking & Presentation Skills
  (59, 'Know your audience', 'https://www.youtube.com/watch?v=82TU1epxJLU', NULL::int),  -- TO CONFIRM: English Public Speaking Skills (Confident English): tip 1 is knowing your audience, length unconfirmed. Alt: o6KHVAU2xyk
  (61, 'Voice and body language', 'https://www.youtube.com/watch?v=4wiJpm43pGs', NULL::int),  -- TO CONFIRM: Present With Confidence: Use Your Body Language & Voice To Make A Big Impact, length unconfirmed. Alt: sfgjC4Y2YLQ (body language)
  (63, 'Designing slides', 'https://www.youtube.com/watch?v=LQ9ycA3DSpM', NULL::int),  -- TO CONFIRM: Slide design in PowerPoint - Tips and Tricks (5 design principles), length unconfirmed. Alt: pt5Y3_bz76E

  -- Course 10: React for Modern Web Apps
  (65, 'JSX and components', 'https://www.youtube.com/watch?v=uHX3yh1ydxM', NULL::int),  -- TO CONFIRM: ReactJS Tutorial for Beginners 2025: JSX, Components, Props, useState, length unconfirmed. Alt: riSpMhOsRzc, QJZ-xgt4SJo
  (67, 'Handling events', 'https://www.youtube.com/watch?v=i6eaLbuBraM', NULL::int),  -- TO CONFIRM: How to Handle Events in React (onClick, onChange, onSubmit), length unconfirmed. Alt: Z0fD2WvuJ4Q
  (69, 'Forms and validation', 'https://www.youtube.com/watch?v=TpLRnamm6k8', NULL::int),  -- TO CONFIRM: React controlled inputs - simple form with validation (beginner), length unconfirmed. Alt: WlR1p8DCdNY (React Hook Form + Zod)
  (71, 'Build a mini dashboard', 'https://www.youtube.com/watch?v=wYpCWwD1oz0', NULL::int),  -- TO CONFIRM: Build a COMPLETE React Admin Dashboard App (EdRoh), about 4h03m. Alt: ozI23C1GMqs (repost)

  -- Course 11: Data Visualization with Power BI
  (72, 'Power BI overview', 'https://www.youtube.com/watch?v=c7LrqSxjJQQ', NULL::int),  -- TO CONFIRM: Power BI from ZERO to Your First Dashboard (20 min). Alt: VaOhNqNtGGE
  (74, 'Relationships and tables', 'https://www.youtube.com/watch?v=4ePNrdxWtY0', NULL::int),  -- TO CONFIRM: Learn Data Modelling & Star Schema for Power BI in 20 minutes. Alt: L1o3vxybBjs (relationships and cardinality)
  (76, 'Visual best practices', 'https://www.youtube.com/watch?v=PSqBgS-efiY', NULL::int),  -- TO CONFIRM: How to Design a Dashboard in Power BI in 6 Steps (Chris Dutton, visualization principles), length unconfirmed. Alt: HuZiJ44_71M

  -- Course 12: Graphic Design with Photoshop & Illustrator
  (78, 'Colour and typography', 'https://www.youtube.com/watch?v=GQS7wPujL2k', NULL::int),  -- TO CONFIRM: Graphic Design Basics, free course (Laura Keung): principles, colour theory, typography; length unconfirmed, may be over 1 hour. Alt: CIM2ojQH2HU
  (80, 'Layers and masks', 'https://www.youtube.com/watch?v=E1mOpjuDcos', NULL::int),  -- TO CONFIRM: Photoshop Layers and Masks for beginners, length unconfirmed. Alt: YNlyPveLLwA (masks, 10 min)
  (82, 'Vector shapes', 'https://www.youtube.com/watch?v=1t1AzXtILcQ', NULL::int),  -- TO CONFIRM: Adobe Illustrator for Beginners - Learn the Basics in 6 Minutes (vector, workspace, Pen tool). Alt: iJKise3gcdI (pen tool in depth)

  -- Course 13: Project Management Fundamentals
  (84, 'What a project is', 'https://www.youtube.com/watch?v=a8NGilEuO7M', NULL::int),  -- TO CONFIRM: What is Project Management? A 10 Minute Breakdown (starts with 'What is a project?'). Alt: -9lihT2NltE
  (86, 'Schedules and budgets', 'https://www.youtube.com/watch?v=ds4ZSTfyPwY', NULL::int),  -- TO CONFIRM: Project Planning, Budgeting and Scheduling Using Gantt Charts (university lecture), length unconfirmed. Alt: A8rAAYT5A5k (estimate project time and cost)
  (88, 'Agile and Kanban', 'https://www.youtube.com/watch?v=l-5_p_Jnjyg', NULL::int),  -- TO CONFIRM: Agile Explained Simply: How Scrum, Kanban & Sprints Really Work, length unconfirmed. Alt: Q_xC5XzOiOM

  -- Course 14: IELTS Preparation (Academic)
  (90, 'Reading strategies', 'https://www.youtube.com/watch?v=VYgI8OLJz88', NULL::int),  -- TO CONFIRM: IELTS Reading: Guaranteed Method to Find Any Answer Location FAST (Band 8 Strategy), length unconfirmed. Alt: aLLTq-l0IeY (True/False/Not Given)
  (92, 'Task 1 reports', 'https://www.youtube.com/watch?v=E-JxYgzcbyE', NULL::int),  -- TO CONFIRM: How to Write an IELTS Academic Task 1 (line graph, bar chart, table), length unconfirmed. Alt: l5KWPepIfoQ
  (94, 'Parts 1 to 3', 'https://www.youtube.com/watch?v=kIyDXBqdpzw', NULL::int),  -- TO CONFIRM: Complete Guide to IELTS Speaking (for Band 9), Parts 1, 2 and 3, length unconfirmed. Alt: AptSIWxPZu0

  -- Course 15: SEO & Content Marketing
  (96, 'How search works', 'https://www.youtube.com/watch?v=YzFIUpDPyAU', NULL::int),  -- TO CONFIRM: What Is SEO? How Google Search Works, length unconfirmed. Alt: sQmsJkdMBPw (crawling, indexing, ranking)
  (98, 'Page optimisation', 'https://www.youtube.com/watch?v=v_XN07D37jc', NULL::int),  -- TO CONFIRM: On-Page SEO Tutorial: It's THIS Easy, length unconfirmed. Alt: Asl09rWnnyQ
  (100, 'Content planning', 'https://www.youtube.com/watch?v=TcdbemNhlyI', NULL::int)  -- TO CONFIRM: How to Create a Content Marketing Strategy that Works (Beginners Guide, ~18 min). Alt: 8-shSAxeKO0 (7 min)
) AS v(id, title, url, mins)
WHERE l.LessonId = v.id AND l.Title = v.title AND l.ContentType = 'VIDEO' AND v.url <> '';

-- check: lessons that still point at a placeholder
SELECT LessonId, Title, ContentUrl FROM Lessons WHERE ContentType = 'VIDEO' AND ContentUrl LIKE '%example.com%' ORDER BY LessonId;
