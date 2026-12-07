-- Sample catalogue for PostgreSQL: 15 instructors (Users 102-116, locked author profiles), 15 courses, sections, lessons, quizzes and options.
-- Run it after schema.sql, backend-api.sql and email-verification.sql. Run it ONCE on a fresh database (it inserts fixed ids).
-- Converted from SQL Server: N'..' prefixes removed, IDENTITY_INSERT dropped, 0/1 flags written as FALSE/TRUE, sequences reset at the end.

BEGIN;

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (102, 'Nguyen Van An', 'instructor@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (103, 'Le Thu Ha', 'le.thu.ha@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (104, 'Marcus Reyes', 'marcus.reyes@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (105, 'Dr. Linh Tran', 'dr.linh.tran@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (106, 'Priya Nair', 'priya.nair@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (107, 'Mai Anh', 'mai.anh@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (108, 'Khanh Vy', 'khanh.vy@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (109, 'Emma Walker', 'emma.walker@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (110, 'Samir Oduya', 'samir.oduya@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (111, 'Hoang Minh', 'hoang.minh@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (112, 'Nina Petrova', 'nina.petrova@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (113, 'Carlos Mendes', 'carlos.mendes@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (114, 'Olivia Grant', 'olivia.grant@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (115, 'Jacob Lee', 'jacob.lee@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Users (UserId, FullName, Email, PasswordHash, Role, IsAuthor, Locked) VALUES (116, 'Thanh Huong', 'thanh.huong@skilltrail.com', '!', 'STUDENT', TRUE, TRUE);

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (1, 'Java Full-Stack Bootcamp', 'Go from Java basics to a deployed full-stack app: Spring Boot REST APIs, SQL Server, JWT security and a responsive front-end.', 1, 'Intermediate', 1290000, 'https://loremflickr.com/1200/700/coding,programming?lock=21', 'PUBLISHED', 102, '{"tagline":"Build and ship a real full-stack application.","learn":["Design REST APIs with Spring Boot","Model data with JPA and SQL Server","Secure apps with JWT and roles","Build a responsive front-end with fetch"],"requirements":["Basic programming knowledge","A laptop with JDK 21 installed"],"skills":["Spring Boot","REST","JPA","SQL Server","JWT","Git"],"instructorBio":"Senior backend engineer with 10 years of experience building enterprise Java systems and mentoring junior developers."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (2, 'Intro to Web Development', 'Learn HTML, CSS and JavaScript from zero and publish your first responsive website.', 1, 'Beginner', 0, 'https://loremflickr.com/1200/700/laptop,webdesign?lock=22', 'PUBLISHED', 103, '{"tagline":"Your first website in a weekend. Free.","learn":["Structure pages with semantic HTML","Style layouts with CSS and Bootstrap","Add interactivity with JavaScript","Publish a site to the web"],"requirements":["No experience needed","Any computer and a browser"],"skills":["HTML","CSS","Bootstrap","JavaScript"],"instructorBio":"Front-end developer and teacher who has helped over 5,000 beginners write their first line of code."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (3, 'Docker & DevOps Essentials', 'Containerize applications, automate builds and deploy with confidence using Docker, CI/CD and cloud basics.', 1, 'Intermediate', 790000, 'https://loremflickr.com/1200/700/server,datacenter?lock=23', 'PUBLISHED', 104, '{"tagline":"Ship faster with containers and pipelines.","learn":["Write Dockerfiles and compose files","Automate tests with CI/CD","Deploy containers to the cloud","Monitor and troubleshoot services"],"requirements":["Comfort with the command line","One programming language"],"skills":["Docker","CI/CD","Linux","Cloud"],"instructorBio":"Cloud engineer who runs production platforms serving millions of requests per day."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (4, 'Machine Learning Foundations', 'Understand the core ideas behind machine learning and build, evaluate and deploy your first models in Python.', 2, 'Intermediate', 1490000, 'https://loremflickr.com/1200/700/artificialintelligence,technology?lock=24', 'PUBLISHED', 105, '{"tagline":"From data to models that actually work.","learn":["Prepare and explore real datasets","Train regression and classification models","Evaluate models and avoid overfitting","Serve a model behind a simple API"],"requirements":["Basic Python","High-school level maths"],"skills":["Python","scikit-learn","Pandas","Model evaluation"],"instructorBio":"Machine learning researcher turned industry practitioner, with a PhD in applied statistics."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (5, 'SQL & Data Analysis', 'Query, clean and summarise data with SQL, then turn results into clear dashboards and insights.', 2, 'Beginner', 0, 'https://loremflickr.com/1200/700/data,analytics?lock=25', 'PUBLISHED', 106, '{"tagline":"Ask better questions of your data. Free.","learn":["Write SELECT, JOIN and GROUP BY queries","Clean messy data","Design simple relational schemas","Present findings with charts"],"requirements":["No prior experience","SQL Server or any SQL database"],"skills":["SQL","T-SQL","Data cleaning","Dashboards"],"instructorBio":"Data analyst who has built reporting for retail and fintech teams."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (6, 'UI/UX Design Essentials', 'Learn the full design process: research, wireframes, visual design and prototyping, with a portfolio project.', 3, 'Beginner', 790000, 'https://loremflickr.com/1200/700/design,interface?lock=26', 'PUBLISHED', 107, '{"tagline":"Design products people love to use.","learn":["Run quick user research","Create wireframes and flows","Apply colour, type and layout","Prototype and test your design"],"requirements":["No experience needed","A free Figma account"],"skills":["Figma","Wireframing","Prototyping","Usability testing"],"instructorBio":"Product designer with 8 years of experience across fintech and e-commerce apps."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (7, 'Digital Marketing Masterclass', 'Plan and run campaigns across search, social and email, and measure what actually drives growth.', 6, 'Beginner', 650000, 'https://loremflickr.com/1200/700/marketing,socialmedia?lock=27', 'PUBLISHED', 108, '{"tagline":"Grow an audience and measure the results.","learn":["Build a simple marketing funnel","Run search and social campaigns","Write emails that convert","Read analytics and report ROI"],"requirements":["No experience needed"],"skills":["SEO","Social ads","Email marketing","Analytics"],"instructorBio":"Growth marketer who has scaled several local brands from zero to national reach."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (8, 'Business English for Professionals', 'Communicate clearly in meetings, emails and negotiations, with real workplace scenarios and feedback.', 5, 'Intermediate', 890000, 'https://loremflickr.com/1200/700/meeting,office?lock=28', 'PUBLISHED', 109, '{"tagline":"Speak and write with confidence at work.","learn":["Run and join meetings in English","Write clear professional emails","Handle calls and small talk","Negotiate and present ideas"],"requirements":["Intermediate English (B1 or above)"],"skills":["Speaking","Email writing","Presenting","Negotiation"],"instructorBio":"Certified English trainer with 12 years coaching teams at international companies."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (9, 'Public Speaking & Presentation Skills', 'Overcome nerves, structure a message and deliver talks and pitches that keep an audience engaged.', 4, 'Beginner', 0, 'https://loremflickr.com/1200/700/speaker,presentation?lock=29', 'PUBLISHED', 110, '{"tagline":"Say it clearly. Be remembered. Free.","learn":["Structure a talk with a clear message","Control nerves and body language","Design simple, effective slides","Handle questions with confidence"],"requirements":["No experience needed"],"skills":["Storytelling","Slide design","Confidence","Q&A handling"],"instructorBio":"Keynote speaker and coach who has trained thousands of professionals."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (10, 'React for Modern Web Apps', 'Build fast, component-based interfaces with React, hooks and routing, and connect them to a REST API.', 1, 'Intermediate', 990000, 'https://loremflickr.com/1200/700/code,screen?lock=30', 'PUBLISHED', 111, '{"tagline":"Build interactive UIs the modern way.","learn":["Build UIs from reusable components","Manage state with hooks","Add routing and forms","Fetch and display data from an API"],"requirements":["Solid HTML, CSS and JavaScript","Node.js installed"],"skills":["React","Hooks","React Router","REST APIs"],"instructorBio":"Front-end lead who has shipped React apps for startups and banks."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (11, 'Data Visualization with Power BI', 'Connect data sources, model them and build interactive dashboards that tell a clear story.', 2, 'Beginner', 520000, 'https://loremflickr.com/1200/700/dashboard,analytics?lock=31', 'PUBLISHED', 112, '{"tagline":"Turn spreadsheets into dashboards people use.","learn":["Import and clean data","Build relationships and measures","Design interactive dashboards","Publish and share reports"],"requirements":["Basic Excel skills"],"skills":["Power BI","DAX","Data modelling","Dashboards"],"instructorBio":"BI consultant who has built reporting for logistics and retail teams."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (12, 'Graphic Design with Photoshop & Illustrator', 'Learn the tools and design principles to create logos, posters and social media graphics.', 3, 'Beginner', 750000, 'https://loremflickr.com/1200/700/illustration,designer?lock=32', 'PUBLISHED', 113, '{"tagline":"Create visuals that stand out.","learn":["Master layers, masks and vector shapes","Apply colour, type and composition","Design logos and brand assets","Prepare files for print and web"],"requirements":["A computer that can run design software"],"skills":["Photoshop","Illustrator","Branding","Typography"],"instructorBio":"Brand designer with a decade of experience in agencies and freelance work."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (13, 'Project Management Fundamentals', 'Plan, run and deliver projects on time using proven methods, from scope and schedule to risks and reporting.', 4, 'Beginner', 590000, 'https://loremflickr.com/1200/700/teamwork,planning?lock=33', 'PUBLISHED', 114, '{"tagline":"Deliver projects on time and on budget.","learn":["Define scope, goals and deliverables","Build realistic schedules and budgets","Manage risks and stakeholders","Run projects with Agile and Kanban"],"requirements":["No experience needed"],"skills":["Planning","Agile","Risk management","Stakeholders"],"instructorBio":"PMP-certified project manager who has led cross-functional teams of up to 40 people."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (14, 'IELTS Preparation (Academic)', 'Targeted practice for all four IELTS Academic skills, with strategies, timed tasks and feedback.', 5, 'Intermediate', 1090000, 'https://loremflickr.com/1200/700/studying,exam?lock=34', 'PUBLISHED', 115, '{"tagline":"Aim for the band score you need.","learn":["Understand each IELTS section and task type","Improve reading and listening speed","Write clear Task 1 and Task 2 answers","Speak fluently in all three parts"],"requirements":["Intermediate English (B1 or above)"],"skills":["Reading","Listening","Academic writing","Speaking"],"instructorBio":"IELTS examiner trainer who has coached hundreds of students to their target score."}');

INSERT INTO Courses (CourseId, Title, Description, CategoryId, CourseLevel, Price, ImageUrl, Status, InstructorId, Details) VALUES (15, 'SEO & Content Marketing', 'Rank higher on search engines and build content that attracts and converts the right audience.', 6, 'Intermediate', 560000, 'https://loremflickr.com/1200/700/laptop,marketing?lock=35', 'PUBLISHED', 116, '{"tagline":"Get found, then get chosen.","learn":["Research keywords and search intent","Optimise pages for search engines","Plan and write content that converts","Track rankings and traffic"],"requirements":["Basic marketing knowledge"],"skills":["SEO","Keyword research","Content strategy","Analytics"],"instructorBio":"SEO specialist who has grown organic traffic for e-commerce and education sites."}');

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (1, 1, 'Java refresher', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (2, 1, 'Spring Boot REST', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (3, 1, 'Data and security', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (4, 1, 'Capstone', 4);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (5, 2, 'HTML basics', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (6, 2, 'CSS and Bootstrap', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (7, 2, 'JavaScript', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (8, 3, 'Containers', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (9, 3, 'Pipelines', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (10, 3, 'Deploy', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (11, 4, 'Foundations', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (12, 4, 'Core models', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (13, 4, 'In practice', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (14, 5, 'SQL basics', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (15, 5, 'Working with data', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (16, 5, 'Insights', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (17, 6, 'Research', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (18, 6, 'Design', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (19, 6, 'Deliver', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (20, 7, 'Strategy', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (21, 7, 'Channels', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (22, 7, 'Measure', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (23, 8, 'Everyday work', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (24, 8, 'Speaking up', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (25, 8, 'Advanced', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (26, 9, 'Foundations', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (27, 9, 'Delivery', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (28, 9, 'Pitching', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (29, 10, 'React basics', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (30, 10, 'Hooks and data', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (31, 10, 'Real apps', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (32, 11, 'Getting started', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (33, 11, 'Modelling', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (34, 11, 'Dashboards', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (35, 12, 'Design basics', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (36, 12, 'Photoshop', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (37, 12, 'Illustrator', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (38, 13, 'Foundations', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (39, 13, 'Planning', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (40, 13, 'Delivery', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (41, 14, 'Reading and listening', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (42, 14, 'Writing', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (43, 14, 'Speaking', 3);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (44, 15, 'SEO basics', 1);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (45, 15, 'On-page SEO', 2);

INSERT INTO Sections (SectionId, CourseId, Title, Position) VALUES (46, 15, 'Content', 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (1, 1, 'OOP essentials', 'VIDEO', 'https://example.com/videos/oop-essentials', '## Objectives

- Understand the key ideas behind oop essentials
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- OOP essentials is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "OOP essentials" and compare your result with the sample solution.', 18, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (2, 1, 'Collections and streams', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind collections and streams
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Collections and streams is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Collections and streams" and compare your result with the sample solution.', 22, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (3, 1, 'Exceptions and testing', 'VIDEO', 'https://example.com/videos/exceptions-and-testing', '## Objectives

- Understand the key ideas behind exceptions and testing
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Exceptions and testing is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Exceptions and testing" and compare your result with the sample solution.', 15, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (4, 2, 'Controllers and services', 'FILE', 'https://example.com/files/controllers-and-services.pdf', '## Objectives

- Understand the key ideas behind controllers and services
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Controllers and services is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Controllers and services" and compare your result with the sample solution.', 25, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (5, 2, 'Validation and error handling', 'VIDEO', 'https://example.com/videos/validation-and-error-handling', '## Objectives

- Understand the key ideas behind validation and error handling
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Validation and error handling is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Validation and error handling" and compare your result with the sample solution.', 20, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (6, 2, 'Swagger documentation', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind swagger documentation
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Swagger documentation is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Swagger documentation" and compare your result with the sample solution.', 12, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (7, 3, 'JPA with SQL Server', 'VIDEO', 'https://example.com/videos/jpa-with-sql-server', '## Objectives

- Understand the key ideas behind jpa with sql server
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- JPA with SQL Server is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "JPA with SQL Server" and compare your result with the sample solution.', 28, FALSE, 7);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (8, 3, 'Authentication with JWT', 'FILE', 'https://example.com/files/authentication-with-jwt.pdf', '## Objectives

- Understand the key ideas behind authentication with jwt
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Authentication with JWT is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Authentication with JWT" and compare your result with the sample solution.', 30, FALSE, 8);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (9, 3, 'Role-based access', 'VIDEO', 'https://example.com/videos/role-based-access', '## Objectives

- Understand the key ideas behind role-based access
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Role-based access is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Role-based access" and compare your result with the sample solution.', 18, FALSE, 9);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (10, 4, 'Connect the front-end', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind connect the front-end
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Connect the front-end is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Connect the front-end" and compare your result with the sample solution.', 24, FALSE, 10);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (11, 4, 'Deploy the app', 'VIDEO', 'https://example.com/videos/deploy-the-app', '## Objectives

- Understand the key ideas behind deploy the app
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Deploy the app is a core building block of Java Full-Stack Bootcamp.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Deploy the app" and compare your result with the sample solution.', 16, FALSE, 11);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (12, 5, 'Page structure', 'VIDEO', 'https://example.com/videos/page-structure', '## Objectives

- Understand the key ideas behind page structure
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Page structure is a core building block of Intro to Web Development.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Page structure" and compare your result with the sample solution.', 10, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (13, 5, 'Forms and tables', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind forms and tables
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Forms and tables is a core building block of Intro to Web Development.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Forms and tables" and compare your result with the sample solution.', 14, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (14, 6, 'Selectors and layout', 'VIDEO', 'https://example.com/videos/selectors-and-layout', '## Objectives

- Understand the key ideas behind selectors and layout
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Selectors and layout is a core building block of Intro to Web Development.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Selectors and layout" and compare your result with the sample solution.', 16, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (15, 6, 'Responsive design', 'FILE', 'https://example.com/files/responsive-design.pdf', '## Objectives

- Understand the key ideas behind responsive design
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Responsive design is a core building block of Intro to Web Development.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Responsive design" and compare your result with the sample solution.', 18, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (16, 7, 'DOM and events', 'VIDEO', 'https://example.com/videos/dom-and-events', '## Objectives

- Understand the key ideas behind dom and events
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- DOM and events is a core building block of Intro to Web Development.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "DOM and events" and compare your result with the sample solution.', 20, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (17, 7, 'Fetching data', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind fetching data
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Fetching data is a core building block of Intro to Web Development.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Fetching data" and compare your result with the sample solution.', 15, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (18, 8, 'Images and containers', 'VIDEO', 'https://example.com/videos/images-and-containers', '## Objectives

- Understand the key ideas behind images and containers
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Images and containers is a core building block of Docker & DevOps Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Images and containers" and compare your result with the sample solution.', 20, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (19, 8, 'Dockerfile deep dive', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind dockerfile deep dive
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Dockerfile deep dive is a core building block of Docker & DevOps Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Dockerfile deep dive" and compare your result with the sample solution.', 25, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (20, 8, 'Docker Compose', 'VIDEO', 'https://example.com/videos/docker-compose', '## Objectives

- Understand the key ideas behind docker compose
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Docker Compose is a core building block of Docker & DevOps Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Docker Compose" and compare your result with the sample solution.', 18, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (21, 9, 'Git workflows', 'FILE', 'https://example.com/files/git-workflows.pdf', '## Objectives

- Understand the key ideas behind git workflows
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Git workflows is a core building block of Docker & DevOps Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Git workflows" and compare your result with the sample solution.', 15, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (22, 9, 'Build and test automation', 'VIDEO', 'https://example.com/videos/build-and-test-automation', '## Objectives

- Understand the key ideas behind build and test automation
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Build and test automation is a core building block of Docker & DevOps Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Build and test automation" and compare your result with the sample solution.', 28, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (23, 10, 'Cloud deployment', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind cloud deployment
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Cloud deployment is a core building block of Docker & DevOps Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Cloud deployment" and compare your result with the sample solution.', 30, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (24, 10, 'Monitoring basics', 'VIDEO', 'https://example.com/videos/monitoring-basics', '## Objectives

- Understand the key ideas behind monitoring basics
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Monitoring basics is a core building block of Docker & DevOps Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Monitoring basics" and compare your result with the sample solution.', 16, FALSE, 7);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (25, 11, 'What is machine learning', 'VIDEO', 'https://example.com/videos/what-is-machine-learning', '## Objectives

- Understand the key ideas behind what is machine learning
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- What is machine learning is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "What is machine learning" and compare your result with the sample solution.', 12, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (26, 11, 'Data preparation', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind data preparation
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Data preparation is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Data preparation" and compare your result with the sample solution.', 26, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (27, 11, 'Exploratory analysis', 'VIDEO', 'https://example.com/videos/exploratory-analysis', '## Objectives

- Understand the key ideas behind exploratory analysis
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Exploratory analysis is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Exploratory analysis" and compare your result with the sample solution.', 24, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (28, 12, 'Linear regression', 'FILE', 'https://example.com/files/linear-regression.pdf', '## Objectives

- Understand the key ideas behind linear regression
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Linear regression is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Linear regression" and compare your result with the sample solution.', 28, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (29, 12, 'Classification', 'VIDEO', 'https://example.com/videos/classification', '## Objectives

- Understand the key ideas behind classification
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Classification is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Classification" and compare your result with the sample solution.', 30, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (30, 12, 'Trees and ensembles', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind trees and ensembles
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Trees and ensembles is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Trees and ensembles" and compare your result with the sample solution.', 32, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (31, 13, 'Evaluation and tuning', 'VIDEO', 'https://example.com/videos/evaluation-and-tuning', '## Objectives

- Understand the key ideas behind evaluation and tuning
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Evaluation and tuning is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Evaluation and tuning" and compare your result with the sample solution.', 26, FALSE, 7);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (32, 13, 'Deploying a model', 'FILE', 'https://example.com/files/deploying-a-model.pdf', '## Objectives

- Understand the key ideas behind deploying a model
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Deploying a model is a core building block of Machine Learning Foundations.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Deploying a model" and compare your result with the sample solution.', 22, FALSE, 8);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (33, 14, 'SELECT and filtering', 'VIDEO', 'https://example.com/videos/select-and-filtering', '## Objectives

- Understand the key ideas behind select and filtering
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- SELECT and filtering is a core building block of SQL & Data Analysis.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "SELECT and filtering" and compare your result with the sample solution.', 14, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (34, 14, 'Joins', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind joins
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Joins is a core building block of SQL & Data Analysis.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Joins" and compare your result with the sample solution.', 22, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (35, 14, 'Aggregations', 'VIDEO', 'https://example.com/videos/aggregations', '## Objectives

- Understand the key ideas behind aggregations
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Aggregations is a core building block of SQL & Data Analysis.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Aggregations" and compare your result with the sample solution.', 20, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (36, 15, 'Cleaning data', 'FILE', 'https://example.com/files/cleaning-data.pdf', '## Objectives

- Understand the key ideas behind cleaning data
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Cleaning data is a core building block of SQL & Data Analysis.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Cleaning data" and compare your result with the sample solution.', 18, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (37, 15, 'Subqueries and CTEs', 'VIDEO', 'https://example.com/videos/subqueries-and-ctes', '## Objectives

- Understand the key ideas behind subqueries and ctes
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Subqueries and CTEs is a core building block of SQL & Data Analysis.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Subqueries and CTEs" and compare your result with the sample solution.', 24, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (38, 16, 'Designing a schema', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind designing a schema
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Designing a schema is a core building block of SQL & Data Analysis.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Designing a schema" and compare your result with the sample solution.', 16, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (39, 16, 'Building a dashboard', 'VIDEO', 'https://example.com/videos/building-a-dashboard', '## Objectives

- Understand the key ideas behind building a dashboard
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Building a dashboard is a core building block of SQL & Data Analysis.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Building a dashboard" and compare your result with the sample solution.', 26, FALSE, 7);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (40, 17, 'Understanding users', 'VIDEO', 'https://example.com/videos/understanding-users', '## Objectives

- Understand the key ideas behind understanding users
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Understanding users is a core building block of UI/UX Design Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Understanding users" and compare your result with the sample solution.', 15, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (41, 17, 'Personas and journeys', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind personas and journeys
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Personas and journeys is a core building block of UI/UX Design Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Personas and journeys" and compare your result with the sample solution.', 18, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (42, 18, 'Wireframes', 'VIDEO', 'https://example.com/videos/wireframes', '## Objectives

- Understand the key ideas behind wireframes
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Wireframes is a core building block of UI/UX Design Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Wireframes" and compare your result with the sample solution.', 22, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (43, 18, 'Visual design basics', 'FILE', 'https://example.com/files/visual-design-basics.pdf', '## Objectives

- Understand the key ideas behind visual design basics
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Visual design basics is a core building block of UI/UX Design Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Visual design basics" and compare your result with the sample solution.', 26, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (44, 18, 'Design systems', 'VIDEO', 'https://example.com/videos/design-systems', '## Objectives

- Understand the key ideas behind design systems
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Design systems is a core building block of UI/UX Design Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Design systems" and compare your result with the sample solution.', 20, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (45, 19, 'Prototyping', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind prototyping
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Prototyping is a core building block of UI/UX Design Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Prototyping" and compare your result with the sample solution.', 24, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (46, 19, 'Usability testing', 'VIDEO', 'https://example.com/videos/usability-testing', '## Objectives

- Understand the key ideas behind usability testing
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Usability testing is a core building block of UI/UX Design Essentials.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Usability testing" and compare your result with the sample solution.', 18, FALSE, 7);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (47, 20, 'Funnels and goals', 'VIDEO', 'https://example.com/videos/funnels-and-goals', '## Objectives

- Understand the key ideas behind funnels and goals
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Funnels and goals is a core building block of Digital Marketing Masterclass.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Funnels and goals" and compare your result with the sample solution.', 14, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (48, 20, 'Audience research', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind audience research
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Audience research is a core building block of Digital Marketing Masterclass.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Audience research" and compare your result with the sample solution.', 16, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (49, 21, 'Search and SEO', 'VIDEO', 'https://example.com/videos/search-and-seo', '## Objectives

- Understand the key ideas behind search and seo
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Search and SEO is a core building block of Digital Marketing Masterclass.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Search and SEO" and compare your result with the sample solution.', 24, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (50, 21, 'Social media ads', 'FILE', 'https://example.com/files/social-media-ads.pdf', '## Objectives

- Understand the key ideas behind social media ads
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Social media ads is a core building block of Digital Marketing Masterclass.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Social media ads" and compare your result with the sample solution.', 26, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (51, 21, 'Email marketing', 'VIDEO', 'https://example.com/videos/email-marketing', '## Objectives

- Understand the key ideas behind email marketing
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Email marketing is a core building block of Digital Marketing Masterclass.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Email marketing" and compare your result with the sample solution.', 18, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (52, 22, 'Analytics and reporting', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind analytics and reporting
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Analytics and reporting is a core building block of Digital Marketing Masterclass.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Analytics and reporting" and compare your result with the sample solution.', 22, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (53, 23, 'Meetings and discussions', 'VIDEO', 'https://example.com/videos/meetings-and-discussions', '## Objectives

- Understand the key ideas behind meetings and discussions
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Meetings and discussions is a core building block of Business English for Professionals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Meetings and discussions" and compare your result with the sample solution.', 20, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (54, 23, 'Professional emails', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind professional emails
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Professional emails is a core building block of Business English for Professionals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Professional emails" and compare your result with the sample solution.', 18, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (55, 24, 'Phone and video calls', 'VIDEO', 'https://example.com/videos/phone-and-video-calls', '## Objectives

- Understand the key ideas behind phone and video calls
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Phone and video calls is a core building block of Business English for Professionals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Phone and video calls" and compare your result with the sample solution.', 22, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (56, 24, 'Small talk and networking', 'FILE', 'https://example.com/files/small-talk-and-networking.pdf', '## Objectives

- Understand the key ideas behind small talk and networking
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Small talk and networking is a core building block of Business English for Professionals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Small talk and networking" and compare your result with the sample solution.', 16, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (57, 25, 'Presentations', 'VIDEO', 'https://example.com/videos/presentations', '## Objectives

- Understand the key ideas behind presentations
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Presentations is a core building block of Business English for Professionals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Presentations" and compare your result with the sample solution.', 26, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (58, 25, 'Negotiation', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind negotiation
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Negotiation is a core building block of Business English for Professionals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Negotiation" and compare your result with the sample solution.', 24, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (59, 26, 'Know your audience', 'VIDEO', 'https://example.com/videos/know-your-audience', '## Objectives

- Understand the key ideas behind know your audience
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Know your audience is a core building block of Public Speaking & Presentation Skills.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Know your audience" and compare your result with the sample solution.', 12, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (60, 26, 'Structuring your message', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind structuring your message
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Structuring your message is a core building block of Public Speaking & Presentation Skills.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Structuring your message" and compare your result with the sample solution.', 16, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (61, 27, 'Voice and body language', 'VIDEO', 'https://example.com/videos/voice-and-body-language', '## Objectives

- Understand the key ideas behind voice and body language
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Voice and body language is a core building block of Public Speaking & Presentation Skills.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Voice and body language" and compare your result with the sample solution.', 18, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (62, 27, 'Managing nerves', 'FILE', 'https://example.com/files/managing-nerves.pdf', '## Objectives

- Understand the key ideas behind managing nerves
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Managing nerves is a core building block of Public Speaking & Presentation Skills.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Managing nerves" and compare your result with the sample solution.', 14, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (63, 28, 'Designing slides', 'VIDEO', 'https://example.com/videos/designing-slides', '## Objectives

- Understand the key ideas behind designing slides
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Designing slides is a core building block of Public Speaking & Presentation Skills.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Designing slides" and compare your result with the sample solution.', 20, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (64, 28, 'Handling Q&A', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind handling q&a
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Handling Q&A is a core building block of Public Speaking & Presentation Skills.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Handling Q&A" and compare your result with the sample solution.', 15, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (65, 29, 'JSX and components', 'VIDEO', 'https://example.com/videos/jsx-and-components', '## Objectives

- Understand the key ideas behind jsx and components
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- JSX and components is a core building block of React for Modern Web Apps.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "JSX and components" and compare your result with the sample solution.', 18, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (66, 29, 'Props and state', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind props and state
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Props and state is a core building block of React for Modern Web Apps.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Props and state" and compare your result with the sample solution.', 24, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (67, 29, 'Handling events', 'VIDEO', 'https://example.com/videos/handling-events', '## Objectives

- Understand the key ideas behind handling events
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Handling events is a core building block of React for Modern Web Apps.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Handling events" and compare your result with the sample solution.', 16, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (68, 30, 'useEffect and data fetching', 'FILE', 'https://example.com/files/useeffect-and-data-fetching.pdf', '## Objectives

- Understand the key ideas behind useeffect and data fetching
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- useEffect and data fetching is a core building block of React for Modern Web Apps.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "useEffect and data fetching" and compare your result with the sample solution.', 28, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (69, 30, 'Forms and validation', 'VIDEO', 'https://example.com/videos/forms-and-validation', '## Objectives

- Understand the key ideas behind forms and validation
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Forms and validation is a core building block of React for Modern Web Apps.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Forms and validation" and compare your result with the sample solution.', 22, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (70, 31, 'Routing', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind routing
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Routing is a core building block of React for Modern Web Apps.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Routing" and compare your result with the sample solution.', 20, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (71, 31, 'Build a mini dashboard', 'VIDEO', 'https://example.com/videos/build-a-mini-dashboard', '## Objectives

- Understand the key ideas behind build a mini dashboard
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Build a mini dashboard is a core building block of React for Modern Web Apps.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Build a mini dashboard" and compare your result with the sample solution.', 30, FALSE, 7);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (72, 32, 'Power BI overview', 'VIDEO', 'https://example.com/videos/power-bi-overview', '## Objectives

- Understand the key ideas behind power bi overview
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Power BI overview is a core building block of Data Visualization with Power BI.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Power BI overview" and compare your result with the sample solution.', 12, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (73, 32, 'Connecting to data', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind connecting to data
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Connecting to data is a core building block of Data Visualization with Power BI.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Connecting to data" and compare your result with the sample solution.', 18, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (74, 33, 'Relationships and tables', 'VIDEO', 'https://example.com/videos/relationships-and-tables', '## Objectives

- Understand the key ideas behind relationships and tables
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Relationships and tables is a core building block of Data Visualization with Power BI.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Relationships and tables" and compare your result with the sample solution.', 22, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (75, 33, 'Intro to DAX', 'FILE', 'https://example.com/files/intro-to-dax.pdf', '## Objectives

- Understand the key ideas behind intro to dax
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Intro to DAX is a core building block of Data Visualization with Power BI.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Intro to DAX" and compare your result with the sample solution.', 28, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (76, 34, 'Visual best practices', 'VIDEO', 'https://example.com/videos/visual-best-practices', '## Objectives

- Understand the key ideas behind visual best practices
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Visual best practices is a core building block of Data Visualization with Power BI.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Visual best practices" and compare your result with the sample solution.', 20, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (77, 34, 'Publishing reports', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind publishing reports
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Publishing reports is a core building block of Data Visualization with Power BI.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Publishing reports" and compare your result with the sample solution.', 16, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (78, 35, 'Colour and typography', 'VIDEO', 'https://example.com/videos/colour-and-typography', '## Objectives

- Understand the key ideas behind colour and typography
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Colour and typography is a core building block of Graphic Design with Photoshop & Illustrator.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Colour and typography" and compare your result with the sample solution.', 18, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (79, 35, 'Composition', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind composition
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Composition is a core building block of Graphic Design with Photoshop & Illustrator.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Composition" and compare your result with the sample solution.', 16, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (80, 36, 'Layers and masks', 'VIDEO', 'https://example.com/videos/layers-and-masks', '## Objectives

- Understand the key ideas behind layers and masks
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Layers and masks is a core building block of Graphic Design with Photoshop & Illustrator.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Layers and masks" and compare your result with the sample solution.', 26, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (81, 36, 'Photo retouching', 'FILE', 'https://example.com/files/photo-retouching.pdf', '## Objectives

- Understand the key ideas behind photo retouching
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Photo retouching is a core building block of Graphic Design with Photoshop & Illustrator.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Photo retouching" and compare your result with the sample solution.', 24, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (82, 37, 'Vector shapes', 'VIDEO', 'https://example.com/videos/vector-shapes', '## Objectives

- Understand the key ideas behind vector shapes
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Vector shapes is a core building block of Graphic Design with Photoshop & Illustrator.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Vector shapes" and compare your result with the sample solution.', 22, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (83, 37, 'Designing a logo', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind designing a logo
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Designing a logo is a core building block of Graphic Design with Photoshop & Illustrator.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Designing a logo" and compare your result with the sample solution.', 28, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (84, 38, 'What a project is', 'VIDEO', 'https://example.com/videos/what-a-project-is', '## Objectives

- Understand the key ideas behind what a project is
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- What a project is is a core building block of Project Management Fundamentals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "What a project is" and compare your result with the sample solution.', 12, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (85, 38, 'Defining scope', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind defining scope
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Defining scope is a core building block of Project Management Fundamentals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Defining scope" and compare your result with the sample solution.', 18, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (86, 39, 'Schedules and budgets', 'VIDEO', 'https://example.com/videos/schedules-and-budgets', '## Objectives

- Understand the key ideas behind schedules and budgets
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Schedules and budgets is a core building block of Project Management Fundamentals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Schedules and budgets" and compare your result with the sample solution.', 24, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (87, 39, 'Risks and stakeholders', 'FILE', 'https://example.com/files/risks-and-stakeholders.pdf', '## Objectives

- Understand the key ideas behind risks and stakeholders
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Risks and stakeholders is a core building block of Project Management Fundamentals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Risks and stakeholders" and compare your result with the sample solution.', 20, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (88, 40, 'Agile and Kanban', 'VIDEO', 'https://example.com/videos/agile-and-kanban', '## Objectives

- Understand the key ideas behind agile and kanban
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Agile and Kanban is a core building block of Project Management Fundamentals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Agile and Kanban" and compare your result with the sample solution.', 22, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (89, 40, 'Reporting progress', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind reporting progress
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Reporting progress is a core building block of Project Management Fundamentals.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Reporting progress" and compare your result with the sample solution.', 14, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (90, 41, 'Reading strategies', 'VIDEO', 'https://example.com/videos/reading-strategies', '## Objectives

- Understand the key ideas behind reading strategies
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Reading strategies is a core building block of IELTS Preparation (Academic).
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Reading strategies" and compare your result with the sample solution.', 28, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (91, 41, 'Listening practice', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind listening practice
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Listening practice is a core building block of IELTS Preparation (Academic).
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Listening practice" and compare your result with the sample solution.', 26, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (92, 42, 'Task 1 reports', 'VIDEO', 'https://example.com/videos/task-1-reports', '## Objectives

- Understand the key ideas behind task 1 reports
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Task 1 reports is a core building block of IELTS Preparation (Academic).
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Task 1 reports" and compare your result with the sample solution.', 30, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (93, 42, 'Task 2 essays', 'FILE', 'https://example.com/files/task-2-essays.pdf', '## Objectives

- Understand the key ideas behind task 2 essays
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Task 2 essays is a core building block of IELTS Preparation (Academic).
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Task 2 essays" and compare your result with the sample solution.', 32, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (94, 43, 'Parts 1 to 3', 'VIDEO', 'https://example.com/videos/parts-1-to-3', '## Objectives

- Understand the key ideas behind parts 1 to 3
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Parts 1 to 3 is a core building block of IELTS Preparation (Academic).
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Parts 1 to 3" and compare your result with the sample solution.', 28, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (95, 43, 'Mock test and feedback', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind mock test and feedback
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Mock test and feedback is a core building block of IELTS Preparation (Academic).
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Mock test and feedback" and compare your result with the sample solution.', 35, FALSE, 6);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (96, 44, 'How search works', 'VIDEO', 'https://example.com/videos/how-search-works', '## Objectives

- Understand the key ideas behind how search works
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- How search works is a core building block of SEO & Content Marketing.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "How search works" and compare your result with the sample solution.', 14, TRUE, 1);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (97, 44, 'Keyword research', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind keyword research
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Keyword research is a core building block of SEO & Content Marketing.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Keyword research" and compare your result with the sample solution.', 22, FALSE, 2);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (98, 45, 'Page optimisation', 'VIDEO', 'https://example.com/videos/page-optimisation', '## Objectives

- Understand the key ideas behind page optimisation
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Page optimisation is a core building block of SEO & Content Marketing.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Page optimisation" and compare your result with the sample solution.', 24, FALSE, 3);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (99, 45, 'Technical SEO basics', 'FILE', 'https://example.com/files/technical-seo-basics.pdf', '## Objectives

- Understand the key ideas behind technical seo basics
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Technical SEO basics is a core building block of SEO & Content Marketing.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Technical SEO basics" and compare your result with the sample solution.', 20, FALSE, 4);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (100, 46, 'Content planning', 'VIDEO', 'https://example.com/videos/content-planning', '## Objectives

- Understand the key ideas behind content planning
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Content planning is a core building block of SEO & Content Marketing.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Content planning" and compare your result with the sample solution.', 18, FALSE, 5);

INSERT INTO Lessons (LessonId, SectionId, Title, ContentType, ContentUrl, TextContent, Minutes, IsPreview, Position) VALUES (101, 46, 'Measuring results', 'TEXT', NULL, '## Objectives

- Understand the key ideas behind measuring results
- Apply them in a short hands-on exercise
- Recognise common mistakes and best practices

## Key notes

- Measuring results is a core building block of SEO & Content Marketing.
- Work through the examples step by step before moving on.

## Practice

Complete the short exercise for "Measuring results" and compare your result with the sample solution.', 16, FALSE, 6);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (1, 1, 'Java refresher quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (2, 5, 'HTML basics quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (3, 8, 'Containers quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (4, 11, 'Foundations quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (5, 14, 'SQL basics quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (6, 17, 'Research quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (7, 20, 'Strategy quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (8, 23, 'Everyday work quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (9, 26, 'Foundations quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (10, 29, 'React basics quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (11, 32, 'Getting started quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (12, 35, 'Design basics quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (13, 38, 'Foundations quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (14, 41, 'Reading and listening quiz', 70, 0);

INSERT INTO Quizzes (QuizId, SectionId, Title, PassScore, MaxAttempts) VALUES (15, 44, 'SEO basics quiz', 70, 0);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (1, 1, 'Which lesson is part of "Java refresher"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (2, 1, 'What is the best way to learn "Exceptions and testing"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (3, 1, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (4, 2, 'Which lesson is part of "HTML basics"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (5, 2, 'What is the best way to learn "Forms and tables"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (6, 2, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (7, 3, 'Which lesson is part of "Containers"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (8, 3, 'What is the best way to learn "Docker Compose"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (9, 3, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (10, 4, 'Which lesson is part of "Foundations"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (11, 4, 'What is the best way to learn "Exploratory analysis"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (12, 4, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (13, 5, 'Which lesson is part of "SQL basics"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (14, 5, 'What is the best way to learn "Aggregations"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (15, 5, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (16, 6, 'Which lesson is part of "Research"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (17, 6, 'What is the best way to learn "Personas and journeys"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (18, 6, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (19, 7, 'Which lesson is part of "Strategy"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (20, 7, 'What is the best way to learn "Audience research"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (21, 7, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (22, 8, 'Which lesson is part of "Everyday work"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (23, 8, 'What is the best way to learn "Professional emails"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (24, 8, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (25, 9, 'Which lesson is part of "Foundations"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (26, 9, 'What is the best way to learn "Structuring your message"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (27, 9, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (28, 10, 'Which lesson is part of "React basics"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (29, 10, 'What is the best way to learn "Handling events"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (30, 10, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (31, 11, 'Which lesson is part of "Getting started"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (32, 11, 'What is the best way to learn "Connecting to data"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (33, 11, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (34, 12, 'Which lesson is part of "Design basics"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (35, 12, 'What is the best way to learn "Composition"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (36, 12, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (37, 13, 'Which lesson is part of "Foundations"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (38, 13, 'What is the best way to learn "Defining scope"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (39, 13, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (40, 14, 'Which lesson is part of "Reading and listening"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (41, 14, 'What is the best way to learn "Listening practice"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (42, 14, 'How is your course progress calculated?', 3);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (43, 15, 'Which lesson is part of "SEO basics"?', 1);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (44, 15, 'What is the best way to learn "Keyword research"?', 2);

INSERT INTO Questions (QuestionId, QuizId, QuestionText, Position) VALUES (45, 15, 'How is your course progress calculated?', 3);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (1, 1, 'JPA with SQL Server', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (2, 1, 'Controllers and services', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (3, 1, 'OOP essentials', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (4, 1, 'Swagger documentation', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (5, 2, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (6, 2, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (7, 2, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (8, 2, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (9, 3, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (10, 3, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (11, 3, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (12, 3, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (13, 4, 'Deploy the app', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (14, 4, 'Page structure', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (15, 4, 'Fetching data', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (16, 4, 'JPA with SQL Server', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (17, 5, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (18, 5, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (19, 5, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (20, 5, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (21, 6, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (22, 6, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (23, 6, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (24, 6, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (25, 7, 'Validation and error handling', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (26, 7, 'Images and containers', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (27, 7, 'JPA with SQL Server', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (28, 7, 'Page structure', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (29, 8, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (30, 8, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (31, 8, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (32, 8, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (33, 9, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (34, 9, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (35, 9, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (36, 9, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (37, 10, 'Build and test automation', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (38, 10, 'OOP essentials', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (39, 10, 'What is machine learning', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (40, 10, 'JPA with SQL Server', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (41, 11, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (42, 11, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (43, 11, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (44, 11, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (45, 12, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (46, 12, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (47, 12, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (48, 12, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (49, 13, 'SELECT and filtering', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (50, 13, 'Trees and ensembles', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (51, 13, 'Collections and streams', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (52, 13, 'OOP essentials', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (53, 14, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (54, 14, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (55, 14, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (56, 14, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (57, 15, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (58, 15, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (59, 15, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (60, 15, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (61, 16, 'Understanding users', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (62, 16, 'Deploy the app', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (63, 16, 'JPA with SQL Server', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (64, 16, 'Controllers and services', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (65, 17, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (66, 17, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (67, 17, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (68, 17, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (69, 18, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (70, 18, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (71, 18, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (72, 18, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (73, 19, 'Funnels and goals', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (74, 19, 'Classification', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (75, 19, 'Data preparation', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (76, 19, 'Exploratory analysis', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (77, 20, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (78, 20, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (79, 20, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (80, 20, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (81, 21, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (82, 21, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (83, 21, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (84, 21, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (85, 22, 'Meetings and discussions', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (86, 22, 'Prototyping', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (87, 22, 'Social media ads', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (88, 22, 'Analytics and reporting', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (89, 23, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (90, 23, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (91, 23, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (92, 23, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (93, 24, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (94, 24, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (95, 24, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (96, 24, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (97, 25, 'Fetching data', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (98, 25, 'Authentication with JWT', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (99, 25, 'Know your audience', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (100, 25, 'Connect the front-end', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (101, 26, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (102, 26, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (103, 26, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (104, 26, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (105, 27, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (106, 27, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (107, 27, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (108, 27, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (109, 28, 'JPA with SQL Server', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (110, 28, 'Visual design basics', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (111, 28, 'JSX and components', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (112, 28, 'Design systems', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (113, 29, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (114, 29, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (115, 29, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (116, 29, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (117, 30, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (118, 30, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (119, 30, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (120, 30, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (121, 31, 'Aggregations', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (122, 31, 'Search and SEO', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (123, 31, 'Power BI overview', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (124, 31, 'Build a mini dashboard', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (125, 32, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (126, 32, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (127, 32, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (128, 32, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (129, 33, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (130, 33, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (131, 33, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (132, 33, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (133, 34, 'Colour and typography', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (134, 34, 'SELECT and filtering', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (135, 34, 'Usability testing', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (136, 34, 'Phone and video calls', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (137, 35, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (138, 35, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (139, 35, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (140, 35, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (141, 36, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (142, 36, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (143, 36, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (144, 36, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (145, 37, 'Handling Q&A', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (146, 37, 'Swagger documentation', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (147, 37, 'What a project is', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (148, 37, 'Phone and video calls', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (149, 38, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (150, 38, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (151, 38, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (152, 38, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (153, 39, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (154, 39, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (155, 39, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (156, 39, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (157, 40, 'Building a dashboard', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (158, 40, 'Reading strategies', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (159, 40, 'Parts 1 to 3', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (160, 40, 'DOM and events', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (161, 41, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (162, 41, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (163, 41, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (164, 41, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (165, 42, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (166, 42, 'By course price', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (167, 42, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (168, 42, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (169, 43, 'How search works', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (170, 43, 'Collections and streams', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (171, 43, 'Schedules and budgets', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (172, 43, 'Classification', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (173, 44, 'Skip the exercises', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (174, 44, 'Only read the title', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (175, 44, 'Memorise without trying', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (176, 44, 'Watch, then practise the example yourself', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (177, 45, 'Completed lessons divided by total lessons', TRUE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (178, 45, 'By number of logins', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (179, 45, 'By time spent on the site', FALSE);

INSERT INTO Options (OptionId, QuestionId, OptionText, IsCorrect) VALUES (180, 45, 'By course price', FALSE);



-- identity columns were given explicit values above, so move each sequence past the highest id
SELECT setval(pg_get_serial_sequence('users', 'userid'), (SELECT COALESCE(MAX(UserId), 0) + 1 FROM Users), false);
SELECT setval(pg_get_serial_sequence('courses', 'courseid'), (SELECT COALESCE(MAX(CourseId), 0) + 1 FROM Courses), false);
SELECT setval(pg_get_serial_sequence('sections', 'sectionid'), (SELECT COALESCE(MAX(SectionId), 0) + 1 FROM Sections), false);
SELECT setval(pg_get_serial_sequence('lessons', 'lessonid'), (SELECT COALESCE(MAX(LessonId), 0) + 1 FROM Lessons), false);
SELECT setval(pg_get_serial_sequence('quizzes', 'quizid'), (SELECT COALESCE(MAX(QuizId), 0) + 1 FROM Quizzes), false);
SELECT setval(pg_get_serial_sequence('questions', 'questionid'), (SELECT COALESCE(MAX(QuestionId), 0) + 1 FROM Questions), false);
SELECT setval(pg_get_serial_sequence('options', 'optionid'), (SELECT COALESCE(MAX(OptionId), 0) + 1 FROM Options), false);
COMMIT;
